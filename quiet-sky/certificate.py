"""Exact audit for the 9-site, positive-turn free and driven experiments.

Each OBS block is 2*101**t times the physical observation operator at
tick t. This is an invertible row scaling common to all matchings.
Integer RREFs and primitive relations classify exact column spaces.
No floating-point rank or random equality tests enter this audit.
"""
from collections import Counter
from itertools import permutations
from math import gcd
from flint import fmpz_mat
import numpy as np
from store import emit


def all_p():
    for a, b, c, d, e, f in permutations((1, 2, 4, 5, 7, 8)):
        yield (0, a, b, 3, c, d, 6, e, f)


def lab(p):
    return "".join(map(str, p))


def evolution(p):
    """In first-track coordinates build the unnormalised integer update."""
    a = [[0] * 36 for _ in range(36)]
    for x in range(9):
        for sign, off in [(1, 0), (-1, 18)]:
            y = (x + sign) % 9
            z = p.index((p[x] + sign) % 9)
            a[off + y][off + x], a[off + y][off + x + 9] = 99, -20
            a[off + z + 9][off + x], a[off + z + 9][off + x + 9] = 20, 99
    return fmpz_mat(a)


def sensor():
    return fmpz_mat([[int(i % 9 == 3 * j) for i in range(36)] for j in range(3)])


def trajectory(U, CT, n):
    step = CT
    rows = []
    for _ in range(n):
        rows.extend(step.tolist())
        step = step * U
    return fmpz_mat(rows)


def operator_relations(O):
    a, d, r = O.transpose().rref()
    n = O.nrows()
    A = [[int(x) for x in row] for row in a.tolist()[:r]]
    pivot = tuple(next(i for i, u in enumerate(row) if u) for row in A)
    assert all(A[i][k] == d for i, k in enumerate(pivot))
    # For each nonpivot observation y_j the relation is
    # e*y_j = sum(v_i*y_{p_i}), with all p_i<j.
    relations = []
    for j in range(n):
        if j in pivot:
            continue
        w = [row[j] for row in A]
        g = gcd(*w, int(d))
        g = g if d > 0 else -g
        relations.append((j, int(d) // g, tuple(x // g for x in w)))
    return pivot, tuple(relations)


def fails(rules, seq):
    pivot, rel = rules
    # A pivot later than the current column has zero multiplier.
    for j, e, row in rel:
        if e * seq[j] != sum(v * seq[i] for i, v in zip(pivot, row)):
            return j // 3 + 1
    return None


def exact_observation(U, q, v):
    x = fmpz_mat(36, 1, list(map(int, v)))
    O = trajectory(U, q, 21)
    y = list(map(int, (O * x).entries()))
    # Integer equations for the nine unknown palindromic coefficients.
    # Multiply each row by the highest power of 101 appearing there.
    A = []
    for t in range(3):
        for j in range(3):
            a = [y[(t + k) * 3 + j] * 101 ** (18 - k) for k in range(19)]
            A.append([a[k] + a[18 - k] for k in range(1, 9)] + [a[9]])
    assert fmpz_mat(A).det() != 0
    return y


def witness_noninclusion(cases):
    """Only unequal-dimensional pairs need testing. A nonzero dot
    product even after reduction modulo an integer proves non-inclusion.
    A zero alone never proves inclusion. Raise if a witness is missing.
    """
    m = 1000003
    # Cast only small residues to int64. The maximum intermediate
    # dot product is < 51*m*m, well below the signed integer limit.
    n = 51
    weights = np.arange(1, 37, dtype=np.int64) ** 3
    vectors = []
    tests = []
    ranks = []
    for O, rules in cases:
        p, relations = rules
        ranks.append(len(p))
        B = np.array([[int(x) % m for x in row] for row in O.tolist()], dtype=np.int64)
        vectors.append((B @ weights) % m)
        L = np.zeros(n, dtype=np.int64)
        for j, e, row in relations:
            u = (j + 7) ** 2
            L[j] = u * (e % m) % m
            L[list(p)] -= u * np.array([k % m for k in row], dtype=np.int64)
        tests.append(L % m)
    z = np.array(vectors) @ np.array(tests).T % m
    assert not np.diag(z).any()
    r = np.array(ranks)
    pending = np.argwhere((r[:, None] < r[None, :]) & (z == 0))
    for i, j in pending:
        O, _ = cases[i]
        p, relations = cases[j][1]
        assert any(
            fails((p, relations), list(map(int, row))) for row in O.transpose().tolist()
        )
    return int((r[:, None] < r[None, :]).sum()), len(pending)


def certify(out):
    import source

    P = list(all_p())
    actual, v = source.case()
    q = sensor()
    y = exact_observation(evolution(tuple(actual)), q, v)
    Z = fmpz_mat(36, 36)
    spectra = {}
    images = {}
    echoes = {}
    all_cases = []
    records = []
    pairs = {}
    for p in P:
        U = evolution(p)
        assert U * U.transpose() == 101**2 * fmpz_mat(
            [[int(i == j) for i in range(36)] for j in range(36)]
        )
        cp = tuple(
            map(int, fmpz_mat([r[:18] for r in U.tolist()[:18]]).charpoly().coeffs())
        )
        neg = tuple(
            map(int, fmpz_mat([r[18:] for r in U.tolist()[18:]]).charpoly().coeffs())
        )
        assert cp == neg
        spectra.setdefault(cp, []).append(lab(p))
        O = trajectory(U, q, 17)
        rules = operator_relations(O)
        pivots = rules[0]
        assert max(pivots) < 48  # rank at 16 frames already equals rank at 17
        images.setdefault(rules, []).append(lab(p))
        all_cases.append((O, rules))
        failed = fails(rules, y)
        e = tuple(map(int, (O * q.transpose()).entries()))
        echoes.setdefault(e, []).append(lab(p))
        if len(echoes[e]) > 1:
            # In each colliding pair the same first 18 terms and
            # characteristic recurrence certify equality for all lags.
            v0, cp0 = pairs[e]
            assert cp0 == cp and v0 == q * U**17 * q.transpose()
        else:
            pairs[e] = (q * U**17 * q.transpose(), cp)
        records.append((lab(p), cp, rules, e, failed))
    count, extra = witness_noninclusion(all_cases)
    print("Strict containment excluded:", count, "comparisons,", extra, "full rechecks")
    assert len(spectra) == 96 and len(echoes) == 702 and len(images) == 645
    assert Counter(len(g) for g in images.values()) == {1: 613, 2: 19, 3: 5, 6: 7, 12: 1}
    assert Counter(len(g) for g in echoes.values()) == {1: 684, 2: 18}
    assert [name for name, _, _, _, f in records if f is None] == [lab(actual)]
    rows = []
    for name, cp, r, e, f in records:
        rows.append(
            [
                name,
                len(r[0]),
                max(r[0]) // 3 + 1,
                spectra[cp][0],
                len(spectra[cp]),
                images[r][0],
                len(images[r]),
                echoes[e][0],
                len(echoes[e]),
                f or "never",
            ]
        )
    emit(
        out,
        "families",
        "pairing rank closure spectrum multiplicity free_class free_size "
        "bath_class bath_size first_disagreement",
        rows,
    )
    emit(
        out,
        "prefix",
        "frames scalars compatible full_row_rank",
        [
            [
                n,
                3 * n,
                sum(f is None or f > n for *_, f in records),
                sum(sum(i < 3 * n for i in r[0]) == 3 * n for _, _, r, _, _ in records),
            ]
            for n in range(1, 18)
        ],
    )
    emit(
        out,
        "class_sizes",
        "observable size groups matchings",
        [
            [label, n, k, n * k]
            for label, d in [("spectrum", spectra), ("free", images), ("bath", echoes)]
            for n, k in sorted(Counter(map(len, d.values())).items())
        ],
    )
    print("Exact classes:", len(spectra), len(images), len(echoes))


if __name__ == "__main__":
    from store import TAB

    certify(TAB)
