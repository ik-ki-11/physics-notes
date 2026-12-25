"""Can a weak, spatially uniform rotation identify a hidden matching?

A complete, finite nine-site experiment. Every coefficient and equality
used for the all-time result is integer-valued. No symbolic package needed.
"""
from itertools import combinations, permutations
from math import sin, cos, pi, factorial
from fractions import Fraction as F
import numpy as np


def universe():
    p = np.arange(9)
    h = np.flatnonzero(p % 3)
    P = np.tile(p, (factorial(len(h)), 1))
    P[:, h] = list(permutations(h))
    return P


def start(P):
    # Scale out a factor 1/2 at launch, 1/2 at readout.
    a = np.zeros((len(P), 2, 9, 3, 1), dtype=np.int64)
    a[:, :, ::3, :, 0] = np.eye(3, dtype=int)
    return a, a.copy()


def advance(a, b, P, Q, mix=True):
    # Coefficients in ascending powers of x. Rotate by [[1,-x],[x,1]]
    # up to a common cosine factor. Shift both lanes in their own coordinates.
    # For a skipped turn the matrix is just the identity.
    left, right = a, b
    for _ in range(int(mix)):
        a, b = left, right
        shape = (*a.shape[:-1], a.shape[-1] + 1)
        left = np.zeros(shape, a.dtype)
        right = np.zeros(shape, a.dtype)
        left[..., :-1] = a
        right[..., :-1] = b
        left[..., 1:] -= np.take_along_axis(b, P[:, None, :, None, None], axis=2)
        right[..., 1:] += np.take_along_axis(a, Q[:, None, :, None, None], axis=2)

    def move(v):
        return np.stack([np.roll(v[:, 0], 1, axis=1), np.roll(v[:, 1], -1, axis=1)], axis=1)

    return move(left), move(right)


def observe(a, b):
    return (a + b)[:, :, ::3].sum(axis=1)


def polynomials(P, schedule):
    Q = P.argsort(axis=1)
    a, b = start(P)
    for t, mix in enumerate(schedule, 1):
        # A single output is a signed sum over at most 4*2^t paths.
        if t == 57:
            a, b = a.astype(object), b.astype(object)
        a, b = advance(a, b, P, Q, mix)
        yield observe(a, b)


def bracket():
    # 5 degrees is the small positive angle with tan(9 theta)=1.
    # The alternating polynomial below is Im(1+i x)^9 - Re(1+i x)^9.
    # The bracket lies in (0,.1), where 9 atan(x)<pi/2.
    x = F(874886635259, 10**13)
    r = F(1, 10**13)

    def f(v):
        a, b = 1, 0
        for _ in range(9):
            a, b = a - b * v, b + a * v
        return b - a

    assert 0 < x - r < x + r < F(1, 10)
    assert f(x - r) < 0 < f(x + r)
    return x, r


def certify(block, x, r):
    """Separate all distinct scalar polynomials at the true 5 degree turn."""
    t = block.shape[-1] - 1
    coeff = np.unique(block.reshape(-1, t + 1), axis=0)
    assert np.max(np.abs(coeff).sum(axis=1)) <= 4 * 2**t
    bound = t * 4 * 2**t
    values = sorted(sum(int(v) * x**i for i, v in enumerate(row)) for row in coeff)
    if len(values) == 1:
        return 1, None
    sep = min(v - u for u, v in zip(values, values[1:])) - 2 * r * bound
    assert sep > 0
    # For x in (0,.1) the cosine exceeds .99.
    return len(values), sep * F(99, 100) ** t / 4


def labels(p):
    return "".join(map(str, p))


def classify(P, out):
    x, r = bracket()
    ids = np.zeros(len(P), int)
    summary = []
    for t, V in enumerate(polynomials(P, [True] * 6), 1):
        unique, margin = certify(V, x, r)
        rows = np.column_stack((ids, V.reshape(len(P), -1)))
        _, ids, count = np.unique(rows, axis=0, return_inverse=True, return_counts=True)
        summary.append(
            [
                t,
                len(count),
                max(count),
                np.sum(count == 1),
                unique,
                "" if margin is None else float(margin),
            ]
        )
    assert len(count) == 702 and max(count) == 2
    assert np.sum(count == 2) == 18
    out(
        "constant_classes",
        "tick classes largest_class singletons scalar_polynomials " "lower_scalar_gap_5deg",
        summary,
    )
    pairs = np.array(
        sorted([tuple(np.flatnonzero(ids == i)) for i, n in enumerate(count) if n > 1])
    )
    P2 = P[pairs.ravel()]
    # Compare the complete 3 x 3 matrix at times 1..71. Time 0 is identity.
    # For two 36-state machines the direct sum has dimension 72.
    check = []
    for t, V in enumerate(polynomials(P2, [True] * 71), 1):
        equal = np.all(V[::2] == V[1::2], axis=(1, 2, 3))
        assert equal.all(), t
        check.append([t, len(equal), int(equal.sum()), V[::2].size])
    out("constant_check", "tick pairs equal coefficient_comparisons", check)
    return P2


def revisit(P, out):
    """Remove the *second* of the first three turns and read one number."""
    v = list(polynomials(P, [True, False, True]))[-1]
    diff = v[::2] - v[1::2]
    c, s = cos(pi / 36), sin(pi / 36)
    assert not np.any(diff[..., 0])
    values = v @ np.array([c * c, c * s, s * s]) / 4
    rows = []
    coeff = set()
    for k, (p, q) in enumerate(zip(P[::2], P[1::2])):
        for i in range(3):
            for j in range(3):
                a, b = map(int, diff[k, j, i, 1:])
                gap = abs(values[2 * k, j, i] - values[2 * k + 1, j, i])
                if i != j:
                    if a < 0 or (a == 0 and b < 0):
                        a, b = -a, -b
                    coeff.add((a, b))
                    assert gap >= s * s / 2 - 1.0e-14
                rows.append(
                    [
                        k + 1,
                        labels(p),
                        labels(q),
                        i,
                        j,
                        *diff[k, j, i, 1:],
                        values[2 * k, j, i],
                        values[2 * k + 1, j, i],
                        gap,
                    ]
                )
    print("Absolute gap coefficients:", sorted(coeff))
    assert coeff == {(0, 2), (1, -1), (1, 1)}
    out("changed_tick", "pair first second source receiver a b value1 value2 gap", rows)
    tests = []
    for i in range(3):
        for j in range(3):
            gaps = abs(values[::2, j, i] - values[1::2, j, i])
            tests.append([i, j, np.sum(gaps > 1.0e-12), gaps.min(), gaps.max()])
    out("changed_ports", "source receiver resolved min_gap max_gap", tests)


def produce(out):
    P = universe()
    pairs = classify(P, out)
    revisit(pairs, out)
    oracle(P, out)
    four_numbers(P, out)
    adaptive(P, out)


def oracle(P, out):
    """All words over the two terms of a rotation, before weighting.

    One bit of the word chooses identity or signed exchange. At any tick a
    real rotation is their linear combination. Equal signatures imply equal
    readings for every choice of angles and every initial superposition.
    """
    Q = P.argsort(axis=1)
    a, b = start(P)
    states = [(a[..., 0], b[..., 0])]

    def move(v):
        return np.stack([np.roll(v[:, 0], 1, axis=1), np.roll(v[:, 1], -1, axis=1)], axis=1)

    def word_step(a, b):
        return [
            (move(a), move(b)),
            (
                move(-np.take_along_axis(b, P[:, None, :, None], 2)),
                move(np.take_along_axis(a, Q[:, None, :, None], 2)),
            ),
        ]

    total = np.zeros(len(P), int)
    summary = []
    point = []
    for t in range(1, 6):
        states = [y for A, B in states for y in word_step(A, B)]
        v = np.stack([observe(A, B) for A, B in states], axis=1)
        block = np.column_stack((total, v.reshape(len(P), -1)))
        _, total, n = np.unique(block, axis=0, return_inverse=True, return_counts=True)
        summary.append([t, len(states), len(n), max(n), np.sum(n == 1)])
        if t > 1:  # tick 0 and tick 1 are independent of the matching
            for j in range(3):
                z = v[:, :, j, :].reshape(len(P), -1)
                point.append(np.unique(z, axis=0, return_inverse=True)[1])
    assert [r[2] for r in summary] == [1, 229, 696, 717, 720]
    out("oracle_time", "tick words classes largest_class singletons", summary)
    signature = np.stack(point, axis=1)
    rows = []
    limits = []
    for k in range(1, 5):
        counts = []
        for mask in combinations(range(12), k):
            X = signature[:, mask]
            _, ids, n = np.unique(X, axis=0, return_inverse=True, return_counts=True)
            counts.append(len(n))
            p = q = ""
            if len(n) != len(P):
                i, j = np.flatnonzero(ids == np.argmax(n))[:2]
                p, q = labels(P[i]), labels(P[j])
            codes = " ".join(str(j // 3 + 2) + str(j % 3) for j in mask)
            rows.append([k, codes, len(n), p, q])
        limits.append([k, len(counts), max(counts), counts.count(len(P))])
    assert [v[2] for v in limits] == [679, 717, 719, 720]
    out("oracle_masks", "samples tick_port classes witness_p witness_q", rows)
    out("oracle_limit", "samples plans best_classes full", limits)
    two_query_obstructions(P, signature, out)


def scale_values(poly, denominator=1):
    """Round exact polynomials evaluated at rational centres to 10^-12.

    The argument and cosine errors are each < 10^-13. Each partial derivative
    before division by 4 is bounded by 6*512 on [0,1]^2. The total absolute
    error per sample, including this rounding, is < 2*10^-10.
    """
    x, r = bracket()
    c = F(99619469809175, 10**14)
    assert (c + r) ** 2 * (1 + (x - r) ** 2) > 1 and (c - r) ** 2 * (1 + (x + r) ** 2) < 1
    d = poly.shape[-1] - 1
    assert denominator >= 1 and d <= 6
    assert np.max(abs(poly).sum(axis=-1)) <= 512 * denominator
    rows, idx = np.unique(poly.reshape(-1, d + 1), axis=0, return_inverse=True)
    coeff = [c**d * x**j * 10**12 / (4 * denominator) for j in range(d + 1)]
    result = [round(sum(int(k) * u for k, u in zip(v, coeff))) for v in rows]
    return np.asarray(result, dtype=np.int64)[idx].reshape(poly.shape[:-1])


def four_numbers(P, out):
    """One launch, (+1, -1, 0), and one local turn doubled on tick 2."""
    full = []
    for raw in polynomials(P, [1, 2, 1, 1, 1]):
        poly = raw[:, :, 0] - raw[:, :, 1]
        values = scale_values(poly)
        # Equal integer centres imply equal polynomials here, and separated
        # centres have more than the full two-sided enclosure between them.
        for j in range(3):
            v = np.unique(values[:, j])
            assert len(v) == len(np.unique(poly[:, j], axis=0))
            assert len(v) == 1 or np.min(np.diff(v)) > 400
        full.append(values)
    # t=3 ports 0 and 1, t=4 and t=5 port 0
    A = np.column_stack([full[2][:, 0], full[2][:, 1], full[3][:, 0], full[4][:, 0]])
    assert np.unique(A, axis=0).shape[0] == 720
    pair_count = 0
    low = 10**15
    scores = []
    for i in range(len(P)):
        gap = abs(A[i] - A).max(axis=1)
        gap[i] = 10**15
        j = int(np.argmin(gap))
        if gap[j] < low:
            low = int(gap[j])
            pair = i, j
        scores.append([labels(P[i]), *(A[i] / 1.0e12), labels(P[j]), gap[j] / 1.0e12])
        pair_count += i
    assert pair_count == 258840 and low - 400 > 974259000
    out("four_samples", "pairing t3_P0 t3_P1 t4_P0 t5_P0 nearest gap", scores)
    i, j = pair
    bins = []
    for mask in range(16):
        chosen = [k for k in range(4) if mask >> k & 1]
        n = np.unique(A[:, chosen], axis=0).shape[0] if chosen else 1
        bins.append([format(mask, "04b")[::-1], len(chosen), n])
    assert [x[2] for x in bins if x[0] in ("1000", "1100", "1110", "1111")] == [
        205,
        369,
        689,
        720,
    ]
    out("readout_sets", "mask size numeric_classes", bins)
    conflicts = []
    dist = abs(A[:, None, :] - A[None, :, :]).max(axis=2)
    for level in (0, 1, 10, 100, 480, 487, 488, 490, 1000, 2000, 3000, 5000, 10000):
        limit = 2 * level * 10**6
        eligible = dist <= limit
        uncertain = (abs(dist - limit) <= 400) & (dist != 0)
        assert not uncertain.any()
        conflicts.append(
            [
                level,
                int((eligible.sum() - 720) // 2),
                int((eligible.sum(axis=1) == 1).sum()),
                int(uncertain.sum() // 2),
            ]
        )
    out(
        "readout_noise",
        "epsilon_millionths overlapping_pairs isolated uncertain",
        conflicts,
    )
    out(
        "sample_limit",
        "records comparisons example_u example_v gap_centre gap_lower "
        "gap_upper safe_epsilon",
        [
            [
                len(P),
                pair_count,
                labels(P[i]),
                labels(P[j]),
                low / 1.0e12,
                (low - 400) / 1.0e12,
                (low + 400) / 1.0e12,
                (low - 400) / 2.0e12,
            ]
        ],
    )


def two_query_obstructions(P, code, out):
    """Even adaptive two-readout plans fail. A column contains the full
    word information at that tick and port, for all sources and angles.
    Pick a single class for each first query before testing all seconds.
    """
    ids = {labels(p): i for i, p in enumerate(P)}
    seed = P[ids["021354687"]]
    layer = np.flatnonzero(np.all((P - np.arange(9)) % 3 == 0, axis=1))
    assert len(layer) == 36
    # The identity and a reflected pair of transpositions. For each queried
    # port at tick 3 the other two orientations follow by conjugation.
    r = P[ids["015372648"]]

    def shift(q, j):
        return (np.roll(q, 3 * j) + 3 * j) % 9

    for j in range(3):
        z = ids[labels(shift(r, j))]
        keep = [c for c in range(12) if c // 3 != 1 or c == 3 + j]
        assert np.array_equal(code[0, keep], code[z, keep])
        assert np.count_nonzero(code[0] != code[z]) == 2

    def where(c):
        return f"{c//3+2}{c%3}"

    records = []
    for a in range(12):
        if a // 3 == 1:
            key = code[ids[labels(shift(seed, a % 3))], a]
            subset = np.flatnonzero(code[:, a] == key)
            assert len(subset) == 40
        else:
            subset = layer
        assert len(np.unique(code[subset, a])) == 1
        for b in range(12):
            seen = {}
            pair = None
            for i in subset:
                sym = code[i, b]
                if sym in seen and pair is None:
                    pair = seen[sym], i
                seen[sym] = i
            assert pair and len(seen) < len(subset)
            i, k = pair
            assert np.array_equal(code[i, [a, b]], code[k, [a, b]])
            records.append(
                [
                    where(a),
                    where(b),
                    labels(P[subset[0]]),
                    len(subset),
                    len(seen),
                    labels(P[i]),
                    labels(P[k]),
                ]
            )
    assert [v[4] for v in records if v[0] == "30"] == [
        14,
        18,
        18,
        1,
        2,
        2,
        36,
        37,
        37,
        39,
        39,
        39,
    ]
    out(
        "two_queries",
        "first second common_example subset second_classes witness_p witness_q",
        records,
    )


def adaptive(P, out):
    """Pause after reading port 0 at tick 3. Either sample port 1 now,
    or wait for port 0 at tick 4. In both cases sample port 0 at tick 5.
    Weighted launch (-1,1,4)/3 has the same energy and absolute sum as
    (1,-1,0), so the error estimate of scale_values is unchanged.
    """
    full = []
    for t, raw in enumerate(polynomials(P, [1, 2, 1, 1, 1]), 1):
        if t < 3:
            continue
        poly = -raw[:, :, 0] + raw[:, :, 1] + 4 * raw[:, :, 2]
        values = scale_values(poly, 3)
        for j in range(3):
            v = np.unique(values[:, j])
            assert len(v) == len(np.unique(poly[:, j], axis=0))
            assert len(v) == 1 or np.min(np.diff(v)) > 400
        full.append(values)
    A = np.column_stack([full[0][:, 0], full[0][:, 1], full[1][:, 0], full[2][:, 0]])
    limit = 813900000000
    after = A[:, 0] > limit
    assert after.sum() == 303
    assert len(np.unique(A[:, [0, 1, 3]], axis=0)) == 719
    assert len(np.unique(A[:, [0, 2, 3]], axis=0)) == 716

    # Reproduce both interactive cases, including the unchosen route.
    def trail(index, middle):
        return tuple(
            int(np.all(A[:, cols] == A[index, cols], axis=1).sum())
            for cols in ([0], [0, middle], [0, middle, 3])
        )

    assert trail(719, 1) == (40, 36, 2) and trail(719, 2) == (40, 2, 1)
    assert trail(0, 1) == (3, 1, 1) and trail(0, 2) == (3, 3, 2)
    # Units below are trillionths. Rounding of the rational centres is
    # included in the radius of 200 per reading, 400 per difference.
    margin = np.min(abs(A[:, 0] - limit))
    assert margin - 200 > 368000000
    branches = [
        ("now", ~after, [0, 1, 3]),
        ("wait", after, [0, 2, 3]),
    ]
    summary = []
    samples = []
    for name, mask, cols in branches:
        available = np.flatnonzero(mask)
        X = A[mask][:, cols]
        ds = abs(X[:, None, :] - X[None, :, :]).max(axis=2)
        np.fill_diagonal(ds, 10**15)
        gaps = ds.min(axis=1)
        assert np.min(gaps) - 400 > 734000000
        lower = np.min(abs(X[:, 0] - limit)) - 200
        k = int(np.argmin(gaps))
        s = int(np.argmin(ds[k]))
        hits = int((ds <= 736000000).sum() // 2)
        assert not (abs(ds - 736000000) <= 400).any()
        summary.append(
            [
                name,
                len(X),
                X[:, 0].min(),
                X[:, 0].max(),
                lower,
                len(np.unique(X[:, 0])),
                len(np.unique(X[:, :2], axis=0)),
                labels(P[available[k]]),
                labels(P[available[s]]),
                int(gaps[k]) - 400,
                int(gaps[k]) + 400,
                hits,
            ]
        )
        for j, i in enumerate(available):
            samples.append(
                [labels(P[i]), *A[i], name, labels(P[available[ds[j].argmin()]]), gaps[j]]
            )
    assert [s[-1] for s in summary] == [0, 1]
    assert [(s[5], s[6]) for s in summary] == [(245, 273), (160, 298)]
    assert min(s[4] for s in summary) > 377660000
    assert summary[0][9] > 785130000 and summary[1][9] > 734830000
    assert np.min(A[after, 0]) - np.max(A[~after, 0]) - 400 > 736000000
    out(
        "adaptive_samples",
        "pairing t3_P0 t3_P1 t4_P0 t5_P0 choice nearest gap",
        sorted(samples),
    )
    out(
        "adaptive_limits",
        "choice matchings first_min first_max branch_margin_lower "
        "groups_1 groups_2 first_pair second_pair gap_lower gap_upper collisions_368",
        summary,
    )
