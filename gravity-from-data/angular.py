"""A single-speed, finite angular test for an arbitrary energy lookup table.

All curvatures are synthetic, expressed in a chosen unit.  No BAO data enter.
Linear programming suggests primal and dual certificates.  Rational arithmetic
then proves every quoted bound without any tolerance on feasibility or rank.
"""
from fractions import Fraction
from itertools import combinations, combinations_with_replacement, product
from math import comb

import numpy as np
from scipy.optimize import linprog
import sympy as sp

from observations import save


GRID = list(combinations_with_replacement(range(4), 3))
NAMES = ["f%d%d%d" % p for p in GRID]
HALF = sp.Rational(1, 2)
PLANES = ((1, 2), (1, 3), (2, 3), (0, 1), (0, 2), (0, 3))


def geometries():
    """Diagonal Riemann entries in PLANES order, with all other pairs zero."""
    for b, c in combinations_with_replacement(range(4), 2):
        for x in (0, 1):
            yield "line", (c, c, c, HALF*(x-3*c), HALF*(x+2-3*c), HALF*(b-3*c))
    for j in (0, 2):
        for x, y in [(0, 2), (2, 0), (1, 3), (3, 1)]:
            tag = "tie" if (j, x, y) in [(0, 2, 0), (2, 3, 1)] else "extra"
            yield tag, (0, j+1, j, HALF*x, HALF*y, -3*HALF*j)


def planes(v, w):
    return sp.Matrix([v[i]*w[j]-v[j]*w[i] for i, j in PLANES])


def tilted(p, sx, sy):
    """Observer at speed sqrt(2/3), its orthonormal rest triad and bivectors."""
    n1, n2 = sx*sp.sqrt(p), sy*sp.sqrt(1-p)
    n, m = sp.Matrix([0, n1, n2, 0]), sp.Matrix([0, -n2, n1, 0])
    e0, e3 = sp.eye(4)[:, 0], sp.eye(4)[:, 3]
    u = sp.sqrt(3)*e0+sp.sqrt(2)*n
    h = sp.sqrt(2)*e0+sp.sqrt(3)*n
    frame = sp.Matrix.hstack(u, h, m, e3)
    g = sp.diag(-1, 1, 1, 1)
    assert frame.T*g*frame == g
    bivectors = sp.Matrix.hstack(*(planes(v, w) for v, w in combinations((h, m, e3), 2)))
    return u, bivectors


def angular_table():
    # The outer-product average verifies the statement for every symmetric T.
    packs = []
    for p in (sp.S.Zero, HALF, sp.S.One):
        group = [tilted(p, *signs) for signs in product((-1, 1), repeat=2)]
        avg = sum((u*u.T for u, _ in group), sp.zeros(4))/4
        assert avg == sp.diag(3, 2*p, 2*(1-p), 0)
        packs.append(group)
    rows, matrix, chosen = [], [], []
    for i, (tag, entries) in enumerate(geometries()):
        riem = sp.diag(*entries)
        idx = []
        for group in packs:
            spectra = set()
            for _, W in group:
                block = W.T*riem*W
                coeffs = block.charpoly().all_coeffs()
                eigs = tuple(sorted(v for v, k in block.eigenvals().items() for _ in range(k)))
                assert eigs in GRID and all(v.is_Integer for v in eigs)
                a, b, c = eigs
                assert coeffs == [1, -a-b-c, a*b+a*c+b*c, -a*b*c]
                spectra.add(GRID.index(eigs))
            assert len(spectra) == 1
            idx.append(spectra.pop())
        row = [0]*len(GRID)
        for index, factor in zip(idx, (1, -2, 1)):
            row[index] += factor
        rows.append((i+1, tag, *entries, *(NAMES[k] for k in idx), *row))
        matrix.append(row)
        if tag != "extra":
            chosen.append(i)
    save("angular.csv", "row kind A B C D E F axis_2 diagonal axis_1 "+" ".join(NAMES), rows)
    M = sp.Matrix(matrix)
    assert M[:20, :].rank() == 16 and M[chosen, :].rank() == M.rank() == 18
    assert M*sp.Matrix([[1, sum(p)] for p in GRID]) == sp.zeros(28, 2)
    return M, chosen


def rational_vector(a):
    return sp.Matrix([sp.Rational(str(Fraction(float(x)).limit_denominator(10**6))) for x in a])


def certificates(M, chosen):
    """Anchor 000 and 333. For each coordinate attain and bound both signs."""
    results = []
    for active, expected in [(chosen, 29*HALF), (list(range(M.rows)), 13*HALF)]:
        A = M[active, 1:-1]
        B = np.array(A, dtype=float)
        H = np.vstack((B, -B))
        constants = []
        for i, e in enumerate(np.eye(A.cols)):
            lp = linprog(-e, A_ub=H, b_ub=np.ones(len(H)), bounds=(None, None), method="highs")
            if not lp.success:
                raise RuntimeError(lp.message)
            x = rational_vector(lp.x)
            prices = -lp.ineqlin.marginals
            lam = rational_vector(prices[:A.rows]-prices[A.rows:])
            assert max(map(abs, A*x)) == 1
            assert A.T*lam == sp.eye(A.cols)[:, i]
            assert x[i] == sum(map(abs, lam))
            full = [0]*M.rows
            for j, value in zip(active, lam):
                full[j] = value
            results.append((len(active), NAMES[i+1], x[i], 0, *x, 0, *full))
            constants.append(x[i])
        assert max(constants) == expected
        print(len(active), "tests, sharp factor", expected)
    names = NAMES+[f"L{i:02d}" for i in range(1, M.rows+1)]
    save("stability.csv", "tests target factor "+" ".join(names), results)


def refinements():
    """Each new row has a fresh pivot. Endpoints have one fewer fractional entry."""
    rows = []
    for m in (1, 2, 3, 4, 8, 16):
        states = combinations_with_replacement(range(3*m+1), 3)
        reached = {tuple(k*m for k in point): 0 for point in GRID}
        for q in sorted(states, key=lambda a: sum(k % m != 0 for k in a)):
            if q in reached:
                continue
            i = next(j for j, k in enumerate(q) if k % m)
            a = q[i]//m*m
            lo = tuple(sorted((*q[:i], a, *q[i+1:])))
            hi = tuple(sorted((*q[:i], a+m, *q[i+1:])))
            r = Fraction(q[i]-a, m)
            assert q[i] == (1-r)*a+r*(a+m)
            assert sum(q) == (1-r)*sum(lo)+r*sum(hi)
            assert reached[lo] == reached[hi]
            reached[q] = 1+reached[lo]
        n, depth = len(reached), max(reached.values())
        assert n == comb(3*m+3, 3) and depth == (0 if m == 1 else 3)
        rows.append([m, 3*m+1, n, n+8, n-2, depth, (13+depth)*HALF])
    save("refinement.csv", "m levels states tests rank depth factor_upper", rows)


if __name__ == "__main__":
    matrix, active = angular_table()
    certificates(matrix, active)
    refinements()
