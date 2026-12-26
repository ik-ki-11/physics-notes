"""Number of symbols, sharp timing barriers, collisions of Gaussian laws."""

from collections import defaultdict
from itertools import combinations, combinations_with_replacement, pairwise, product
from math import sqrt

from apparatus import MAPS, NAMES, SIMPLE, TABLES, design, dot, points, rows, save


def groups(seq):
    classes = defaultdict(list)
    for i, y in enumerate(seq):
        classes[y].append(i)
    return list(classes.values())


def multiple(seq):
    return sorted(tuple(group) for group in groups(seq) if len(group) > 1)


def families():
    plus = tuple(i for i, p in enumerate(MAPS) if all((v - x) % 3 == 0 for x, v in enumerate(p)))
    triples = []
    for total in range(3):
        group = []
        for a in range(3):
            b = (total - a) % 3
            p = tuple((x + (0, 1 + 3 * a, -1 + 3 * b)[x % 3]) % 9 for x in range(9))
            group.append(MAPS.index(p))
        triples.append(tuple(sorted(group)))
    assert len(plus) == 36 and len(set(plus).union(*triples)) == 45
    return [plus], sorted(triples)


def symbols(folder):
    plus, triples = families()
    outputs = {}
    data = []
    for k in range(1, 13):
        bank, denom = rows(k, 2)
        y = [dot(r, SIMPLE) for r in bank]
        outputs[k] = y, denom
        classes = groups(y)
        values = sorted(set(y))
        delta = min((v - u for u, v in pairwise(values)), default=0)
        data.append(
            [
                k,
                len(set(bank)),
                len(classes),
                max(map(len, classes)),
                denom,
                delta,
                "%.13g" % (delta / (denom * sqrt(6))),
            ]
        )
    assert multiple(outputs[8][0]) == plus
    assert multiple(outputs[12][0]) == triples
    assert {outputs[8][0][i] for i in plus[0]} == {0}
    save(folder, "alphabet", "tick rows symbols largest denominator min_nonzero gap_unit", data)
    save(
        folder,
        "ties",
        "tick class pairing",
        (
            [k, i + 1, NAMES[w]]
            for k, ties in ((8, plus), (12, triples))
            for i, group in enumerate(ties)
            for w in group
        ),
    )
    m, den = design()
    pts = points(m, SIMPLE)
    assert len(set(pts)) == 720
    # Two stored scalars, one stored sum, or a second physical pulse just after tick 1.
    extra, h = rows(5, 1)
    assert den % h == 0
    pairs = [(a, b, a + b, b + dot(r, SIMPLE) * (den // h)) for (a, b), r in zip(pts, extra)]
    save(
        folder,
        "code",
        "pairing five six stored_sum two_pulses eight twelve",
        ([s, *pairs[i], outputs[8][0][i], outputs[12][0][i]] for i, s in enumerate(NAMES)),
    )
    result = []
    for mode, cols, factor in (("two", (0, 1), 6), ("sum", (2,), 6), ("two_pulses", (3,), 12)):

        def gap(i, j, cols=cols):
            return sum((pairs[i][col] - pairs[j][col]) ** 2 for col in cols)

        d2, i, j = min((gap(i, j), i, j) for i, j in combinations(range(720), 2))
        assert d2 > 0
        result.append(
            [mode, den, factor, d2, NAMES[i], NAMES[j], "%.13g" % (sqrt(d2 / factor) / den)]
        )
    save(folder, "compression", "mode denominator norm2 gap2_num first second unit_gap", result)
    return data, result


def words(p, k, j):
    """All path coefficients independently of the unknown sequence of global angles."""
    out = []
    for pattern in product((0, 1), repeat=k):
        coeff = [0, 0, 0]
        for port, sign, lane in product(range(3), (1, -1), (0, 1)):
            x, w = port * 3, 1
            for turn in pattern:
                if turn:
                    if lane:
                        w *= -1
                    lane = 1 - lane
                x = p.index((p[x] + sign) % 9) if lane else (x + sign) % 9
            if x == 3 * j:
                coeff[port] += w
        out.extend(coeff)
    return tuple(out)


def prefix(folder):
    # Give the observer all coefficients for a chosen (tick, port), even for future
    # angles not yet set. Find a class in which every second question still fails.
    bank = {(k, j): [words(p, k, j) for p in MAPS] for k in range(2, 6) for j in range(3)}
    records = []
    for k in range(2, 6):
        first = bank[k, 0]
        for group in sorted(groups(first), key=len, reverse=True):
            found = []
            for (t, j), other in bank.items():
                pairs = ((a, b) for a, b in combinations(group, 2) if other[a] == other[b])
                pair = next(pairs, None)
                if pair is None:
                    break
                found.append([k, NAMES[group[0]], len(group), t, j, *(NAMES[i] for i in pair)])
            if len(found) == len(bank):
                records.extend(found)
                break
        else:
            raise AssertionError(k)
    save(folder, "prefix", "first_tick representative size second_tick port a b", records)


def masks(folder):
    # Fix the first port to 0 by a three-site translation, fold 2 into 1 by reflection.
    # A repeated read of precisely the same sensor and frame is not a new sample.
    found = []
    open_cases = set()
    for switch in range(7):
        for k, t in combinations_with_replacement(range(1, 7), 2):
            for j in (0, 1):
                if k == t and j == 0:
                    continue
                a, _ = rows(k, switch)
                b, _ = rows(t, switch, j)
                # At equal times the two sensors have zero covariance. Otherwise the
                # segment starts just after k and only turns inside the segment count.
                cross = [v[0] for v in rows(t - k, max(0, switch - k), j)[0]]
                means = list(zip(a, b))
                laws = list(zip(a, b, cross))
                g = multiple(laws)
                h = multiple(means)
                if g:
                    reason = "law"
                    x, y = g[0][:2]
                elif h:
                    reason = "affinity"
                    assert (k, t) == (1, 6)
                    x, y = h[0][:2]
                    # The particular witness needs the tighter bound for the fair-bit proof.
                    scale = rows(t - k, max(0, switch - k), j)[1]
                    assert 100 * max(abs(cross[a]) for a in (x, y)) < 16 * scale
                else:
                    assert (k, t) == (5, 6)
                    reason = "cover"
                    open_cases.add((switch, j))
                    x = y = None
                found.append(
                    [
                        switch,
                        k,
                        t,
                        j,
                        len(set(means)),
                        len(set(laws)),
                        reason,
                        NAMES[x] if x is not None else "",
                        NAMES[y] if y is not None else "",
                    ]
                )
    assert len(found) == 252
    assert open_cases == set(product((2, 3, 5, 6), (0, 1)))
    assert 0.97**5 / 1.0064 < 0.854
    save(folder, "masks", "switch k t other mean_rows laws reason first second", found)
    return sorted(open_cases)


def run(folder=TABLES):
    data, gaps = symbols(folder)
    print("Distinct symbols", [a[2] for a in data], "gaps", [a[-1] for a in gaps])
    prefix(folder)
    return masks(folder)


if __name__ == "__main__":
    run()
