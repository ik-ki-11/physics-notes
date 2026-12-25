"""Finish the twelve-frame certificate, including singular candidate angles.

A root of a maximal minor can be a loss of rank in the chosen columns.
Test the entire augmented matrix at every candidate irreducible factor.
No root finding or tolerances are needed.
"""
from math import comb
from flint import fmpz_poly as Poly
from joint12 import numerator, augmented, interpolate, input_series, all_p, lab
from store import RAW, TAB, read, emit


def possible(a):
    """Sign filter for 0<u<=1/5. Substitute u=1/(5+v), v>=0."""
    n = len(a) - 1
    c = [
        sum(k * 5 ** (n - i - j) * comb(n - i, j) for i, k in enumerate(a[: n - j + 1]))
        for j in range(n + 1)
    ]
    return min(c) < 0 < max(c) or c[0] == 0


def exact_matrix(p, y):
    # Entries have degree <= 12. Include two independent evaluations.
    rows = [augmented(numerator(p, u), 1 + u * u, y) for u in range(-6, 7)]
    M = [[interpolate([A[i][j] for A in rows], -6) for j in range(37)] for i in range(36)]
    for t in (11, -15):
        v = augmented(numerator(p, t), 1 + t * t, y)
        assert [[q(t) for q in row] for row in M] == v
    return M


def ranks(A, f):
    # f is irreducible over the rationals. A polynomial is zero at a
    # root of f exactly when it is a multiple of f. Use fraction-free
    # elimination with pivots which do not vanish at that root.
    assert len(f.factor()[1]) == 1 and f.factor()[1][0][1] == 1

    def alive(a):
        return bool(a) and (a.degree() < f.degree() or a.gcd(f).degree() == 0)

    M = [row.copy() for row in A]
    r = 0
    last = Poly([1])
    for k in range(36):
        viable = [i for i in range(r, 36) if alive(M[i][k])]
        if not viable:
            continue
        h = min(viable, key=lambda i: M[i][k].degree())
        M[r], M[h] = M[h], M[r]
        pivot = M[r][k]
        for i in range(r + 1, 36):
            fac = M[i][k]
            for j in range(k + 1, 37):
                v = pivot * M[i][j] - fac * M[r][j]
                if not v:
                    M[i][j] = v
                else:
                    u = v // last
                    assert u * last == v
                    M[i][j] = u
        last = pivot
        r += 1
    return r, r + int(any(alive(row[-1]) for row in M[r:]))


def audit(folder=RAW, out=TAB):
    y = input_series(folder)
    fs = {
        int(a["id"]): list(map(int, a["coefficients"].split()))
        for a in read(out, "minor_factors")
    }
    options = {j: Poly(p) for j, p in fs.items() if possible(p)}
    rows = []
    accepted = []
    for p, a in zip(all_p(), read(out, "minors"), strict=True):
        assert lab(p) == a["pairing"]
        coeffs = [tuple(map(int, v.split("^"))) for v in a["factors"].split()]
        assert sum((len(fs[j]) - 1) * mult for j, mult in coeffs) == int(a["degree"])
        A = None
        for j, k in coeffs:
            if j not in options:
                continue
            if A is None:
                A = exact_matrix(p, y)
            r, s = ranks(A, options[j])
            if r == s:
                accepted.append((lab(p), fs[j]))
            rows.append([lab(p), j, k, r, s, int(r == s)])
    emit(out, "exceptional", "pairing factor exponent rank augmented compatible", rows)
    print("Potential factors", len(options), "rank tests", len(rows), "survivors", accepted)
    return accepted


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Do not disable assertions.")
    audit()
