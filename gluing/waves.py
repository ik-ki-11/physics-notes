"""Gluing three linear records with an arbitrary real initial wave.

No continuing drive. Every station listens from tick zero. All ranks,
annihilators and interval comparisons are exact. A displayed decimal is
never used for a decision.
"""

from collections import Counter
from fractions import Fraction
from itertools import combinations
from math import gcd

from flint import fmpz_mat as Mat

from model import MAPS, NAMES, TABLES, matrix, ports, save

# Row j*12 + k means port j at tick k. The physical reading multiplies
# the integer row by (97/10100)^k / 2. Undo this factor on the left kernel.
SLOTS = range(36)
SCALE = [10100**k * 97 ** (11 - k) for k in range(12)] * 3
DROP, LIT = 3, 4


def observables(p):
    """Rows 2 C_j (101 U)^k, by port. Both directions have the same spectrum."""
    step = Mat(matrix(p))
    powers = [[], [], []]
    out = Mat(ports())
    for _ in range(18):
        for records, row in zip(powers, out.tolist(), strict=True):
            records.append(row)
        out = out * step
    # The two 18-by-18 blocks have a common characteristic polynomial.
    # Cayley-Hamilton then fixes every row span from length 18 onwards.
    m = step.tolist()
    assert not any(any(r[18:]) for r in m[:18])
    assert not any(any(r[:18]) for r in m[18:])
    assert Mat([r[:18] for r in m[:18]]).charpoly() == Mat([r[18:] for r in m[18:]]).charpoly()
    return powers


def left_kernel(powers):
    """All 36 observations at length 12, in physical units."""
    obs = Mat([row for block in powers for row in block[:12]])
    basis, d = obs.transpose().nullspace()
    n = Mat(basis.transpose().tolist()[:d])
    assert n.rank() == d == 36 - obs.rank()
    assert (n * obs).is_zero()
    weights = []
    for row in n.tolist():
        w = [int(x) * scale for x, scale in zip(row, SCALE, strict=True)]
        div = gcd(*w)
        weights.append([x // div for x in w])
    # Every single deletion preserves rank iff no column of the left
    # kernel vanishes. Two deletions preserve it iff the columns are independent.
    assert all(any(column) for column in zip(*weights))
    return weights


def first_parts(a, b):
    """Return u for a basis of relations u A + v B = 0, retaining zero rows."""
    vectors, d = Mat(a + b).transpose().nullspace()
    return [[vectors[j, i] for j in range(len(a))] for i in range(d)]


def profile(powers, kernel):
    """Return individual, pair and joint ranks and the dimension of H^1."""
    d = len(kernel)
    for a, b in combinations(powers, 2):
        assert Mat(a[:12] + b[:12]).rank() == 24
    # A single Krylov chain cannot resume growing after a dependent row.
    limit = [Mat(v).rank() for v in powers]
    for length in range(1, 19):
        if length <= 12:
            single, pair = [length] * 3, [2 * length] * 3
            block = 3 * length  # the row spaces are pairwise disjoint
            # Relations on a prefix must have zero coefficients on its complement.
            tail = [i for i in SLOTS if i % 12 >= length]
            extension = Mat([[w[t] for t in tail] for w in kernel]).rank() if tail else 0
            rank = 3 * length - d + extension
        else:
            a, b, c = groups = [r[:length] for r in powers]
            single = [min(length, r) for r in limit]
            relations = [first_parts(u, v) for u, v in combinations(groups, 2)]
            pair = [2 * length - len(n) for n in relations]
            rank = Mat(a + b + c).rank()
            # The left kernel of [[A,A],[B,0],[0,C]] consists of pairs of
            # relations on (A,B) and (A,C) whose A coefficients coincide.
            # Eliminate this small matching condition instead of all 72 columns.
            match = relations[0] + relations[1]
            block = 3 * length - len(match) + (Mat(match).rank() if match else 0)
        h1 = sum(pair) - rank - block
        assert h1 >= 0
        yield [length, *single, *pair, rank, block, h1]


def check_five(powers, reverse):
    # Applied to S_k / r^k, the polynomial is
    # (T^2 - 2 c T + 1)(T^2 + c T + 1). Clear the powers of 101.
    recurrence = [101**4, -99 * 101**2, 800, -99, 1]
    first = Mat([row for group in powers for row in group[:5]])
    assert (Mat([recurrence * 3]) * first).is_zero() == reverse


def deleting(kernel, i):
    """Basis of annihilators after dropping slot i, padded by zero there."""
    a = next(row for row in kernel if row[i])
    for b in kernel:
        if b is not a:
            yield [a[i] * y - b[i] * x for x, y in zip(a, b, strict=True)]


def exact_bounds(all_kernels):
    """Tight distance to the union for every deletion i and unit observation j.

    A hyperplane with normal w is exactly |w[j]| / ||w||_1 away from e_j
    in sup norm. Higher codimensions use the same expression as a lower
    bound. Their only extra upper bounds needed here are exact zeros.
    """
    bounds = [[None] * 36 for _ in SLOTS]
    for name, kernel in all_kernels.items():
        if len(kernel) != 2:
            continue
        for i in SLOTS:
            (w,) = deleting(kernel, i)
            mass = sum(map(abs, w))
            assert mass
            for j, val in enumerate(w):
                if i == j:
                    continue
                x = abs(val)
                old = bounds[i][j]
                if old is None or x * old[1] < old[0] * mass:
                    bounds[i][j] = (x, mass, name)

    # On the identity map the total over stations satisfies recurrences.
    # An unreported slot can cancel a unit at another port at the same tick.
    identity = "012345678"
    for i in SLOTS:
        relations = list(deleting(all_kernels[identity], i))
        for j in SLOTS:
            if j != i and j % 12 == i % 12:
                assert all(w[j] == 0 for w in relations)
                bounds[i][j] = (0, 1, identity)
    return bounds


def certify_higher(kernel, i, bounds):
    """Test each positive candidate distance using a relation on this map."""
    pending = {j for j in SLOTS if i != j and bounds[i][j][0]}
    for row in deleting(kernel, i):
        mass = sum(map(abs, row))
        assert mass
        pending = {j for j in pending if abs(row[j]) * bounds[i][j][1] < mass * bounds[i][j][0]}
        if not pending:
            return
    # A basis may be poorly aligned. Project e_j orthogonally onto the
    # annihilator. Cauchy-Schwarz gives d_infinity >= sqrt(P[j,j] / 35).
    b = Mat(list(deleting(kernel, i)))
    p = b.transpose() * (b * b.transpose()).inv() * b
    for j in pending:
        x, m, _ = bounds[i][j]
        assert p[j, j] * m**2 >= 35 * x**2


def check_repair(name, w, radius):
    """Construct an exact initial wave giving the limiting 35 corrected readings."""
    powers = observables(MAPS[NAMES.index(name)])
    rows = [row for group in powers for row in group[:12]]
    num, den = radius.numerator, radius.denominator
    augmented = []
    for i, (row, weight) in enumerate(zip(rows, w, strict=True)):
        if i != DROP:
            direction = (weight < 0) - (weight > 0)
            rhs = 2 * SCALE[i] * (den * int(i == LIT) + num * direction)
            augmented.append(row + [rhs])
    reduced, factor, rank = Mat(augmented).rref()
    assert rank == 34
    initial = [0] * 36
    for row in reduced.tolist()[:rank]:
        pivot = next(i for i, x in enumerate(row) if x)
        assert pivot < 36
        initial[pivot] = row[-1]
    # Divide initial by factor * den * 97^11 to get the physical wave.
    assert (Mat(augmented) * Mat(37, 1, initial + [-factor])).is_zero()


def analyze_pulses(kernels, folder):
    bounds = exact_bounds(kernels)
    for kernel in kernels.values():
        if len(kernel) > 2:
            for i in SLOTS:
                certify_higher(kernel, i, bounds)

    records, best = [], []
    for i in SLOTS:
        for j in SLOTS:
            if i == j:
                continue
            x, mass, name = bounds[i][j]
            gap = Fraction(x, mass)
            assert (gap == 0) == (i % 12 == j % 12)
            records.append(
                [
                    *divmod(i, 12),
                    *divmod(j, 12),
                    name,
                    f"{float(gap):.15g}",
                    gap.numerator,
                    gap.denominator,
                ]
            )
            best.append((gap, i, j))
    maximum = max(best)[0]
    winners = {(i, j) for r, i, j in best if r == maximum}
    assert winners == {(p * 12 + DROP, p * 12 + LIT) for p in range(3)}
    assert Fraction(1476684, 10**9) < maximum < Fraction(1476685, 10**9)
    save(
        folder,
        "wave_pulses",
        "drop_port drop_tick lit_port lit_tick nearest radius num den",
        records,
    )

    # The omitted coordinate carries zero dual weight. Move the retained
    # coordinates by precisely the critical radius, opposite to sign(w).
    name = bounds[DROP][LIT][2]
    (w,) = deleting(kernels[name], DROP)
    divisor = gcd(*w) * (1 if w[LIT] > 0 else -1)
    w = [x // divisor for x in w]
    assert w[DROP] == 0 and w[LIT] == maximum * sum(map(abs, w))
    check_repair(name, w, maximum)
    save(
        folder,
        "wave_witness",
        "pairing port tick used report weight correction_sign",
        [
            [name, *divmod(k, 12), int(k != DROP), int(k == LIT), x, (x < 0) - (x > 0)]
            for k, x in enumerate(w)
        ],
    )
    print("Optimal deletion and unit observation", DROP, LIT, name, float(maximum))
    return maximum


def run(folder=TABLES):
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    atlas, ranks, kernels = [], [], {}
    for p, name in zip(MAPS, NAMES, strict=True):
        powers = observables(p)
        kernel = kernels[name] = left_kernel(powers)
        table = list(profile(powers, kernel))
        ranks.extend([[name, *row] for row in table])
        reverse = all((x + y) % 3 == 0 for x, y in enumerate(p))
        check_five(powers, reverse)
        first = next(r[0] for r in table if r[-1])
        assert first >= 5 and (first == 5) == reverse
        assert table[4][-1] == int(reverse)
        # A deletion at i still leaves a relation testing e_j precisely
        # when some annihilator after deletion is nonzero at j.
        parallel = 0
        for i in SLOTS:
            relations = list(deleting(kernel, i))
            parallel += sum(not any(w[j] for w in relations) for j in range(i + 1, 36))
        lower = max(Fraction(abs(w[LIT]), sum(map(abs, w))) for w in deleting(kernel, DROP))
        atlas.append(
            [
                name,
                int(reverse),
                first,
                table[11][-3],
                table[11][-1],
                table[17][-3],
                table[17][-1],
                parallel,
                f"{float(lower):.15g}",
            ]
        )
    assert len(kernels) == 720
    assert Counter(len(v) for v in kernels.values()) == {2: 528, 6: 156, 8: 36}
    # For rank 34, rank preserved under any two deletions makes every set of
    # 34 coordinates independent. Smaller reports are therefore always feasible.
    assert sum(v[3] == 34 and not v[7] for v in atlas) == 522
    witness = atlas[NAMES.index("012347685")]
    assert witness[3] == 34 and witness[7] == 0
    save(
        folder,
        "wave_maps",
        "pairing reverse first_h1 rank12 h1_12 rank18 h1_18 parallel lower",
        atlas,
    )
    save(
        folder,
        "wave_ranks",
        "pairing length rank0 rank1 rank2 rank01 rank02 rank12 rank_all block_rank h1",
        ranks,
    )
    print("First nonzero H^1", sorted(Counter(v[2] for v in atlas).items()))
    print("Stable H^1", sorted(Counter(v[6] for v in atlas).items()))
    return analyze_pulses(kernels, folder)


if __name__ == "__main__":
    run()
