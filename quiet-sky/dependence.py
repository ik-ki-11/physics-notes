"""Same-time dependence can mask geometry even with fresh inputs.

One certificate counterfeits the law of a 13-edge graph on a 16-edge
graph with Gaussian innovations. A different example preserves the
identity covariance, every one-dimensional input law and nonzero skew,
yet deletes the map from all third moments. See the two proofs in the note.
"""
from flint import fmpz_mat, fmpq_mat
from fractions import Fraction as F
from collections import Counter
from certificate import trajectory, sensor, evolution, operator_relations
from joint12 import numerator
from lab import A, B, geometry
from store import TAB, emit

a, b = tuple(map(int, A)), tuple(map(int, B))


def signs():
    """Symmetric H in the order + upper, + lower, - upper, - lower."""
    h = [[0] * 36 for _ in range(36)]
    for x in range(9):
        for y in range(9):
            k = int((x + b[y]) % 3 == 0) - 2 * int((x + b[y]) % 9 == 0)
            h[x][27 + y] = h[27 + y][x] = k
            h[9 + x][18 + y] = h[18 + y][9 + x] = -k
    return fmpz_mat(h)


def one_direction(T):
    return fmpz_mat([row[:18] for row in T.tolist()[:18]])


def gaussian(H):
    """Check polynomial identities without numerically selecting an angle."""
    assert (len(geometry(A)), len(geometry(B))) == (13, 16)
    assert H == H.transpose() and all(H[i, i] == 0 for i in range(36))
    assert Counter(int(q) for q in H.entries()) == {0: 1188, 1: 54, -1: 54}
    I = H**0
    # Real symmetric, hence diagonalizable. Its eigenvalues have |x|<=2.
    assert (H * H - I) * (H * H - 4 * I) == 0 * I
    C = sensor()
    # T=(1+u^2)U. Match the two characteristic polynomials (degree <=36)
    # and all kernels through lag 17 (degree <=2*17+4). This proves the
    # polynomial identities. Cayley-Hamilton extends them to every lag.
    for u in range(-19, 20):
        TA, TB = numerator(a, u), numerator(b, u)
        d = (1 + u * u) ** 2
        J = d * I + (2 * u * (1 - u * u)) * H
        assert TB * H == H * TB
        assert one_direction(TA).charpoly() == one_direction(TB).charpoly()
        left = trajectory(TA, C, 18) * C.transpose()
        right = trajectory(TB, C, 18) * J * C.transpose()
        assert d * left == right
    print("39-point polynomial identity for spatially correlated Gaussian inputs")


def optimal(H):
    """A lower bound for commuting covariances at the chosen turn only.

    P projects onto the observable subspace of B. Any covariance M
    preserving the A output law and commuting with U_B has P(M-I)P =
    sin(theta)cos(theta) P H P. This identity also follows for any source
    matching all pairs of single-kick responses.
    """
    C = sensor()
    F0, F1 = [trajectory(evolution(p), C, 18) for p in (a, b)]
    rows = operator_relations(F1)[0]
    assert len(rows) == 30
    X = fmpq_mat([F1.tolist()[j] for j in rows])
    P = X.transpose() * (X * X.transpose()).inv() * X
    h = fmpq_mat(H)
    D = P * h * P
    assert D == D.transpose() and D == P * D * P
    assert all(D[j, j] == 0 for j in range(36))
    assert sum(abs(x) for x in D.entries()) == sum(x * x for x in D.entries()) == 96
    # Exact two-time single-kick covariance equality in scaled coordinates.
    assert (
        10201 * (F0 * F0.transpose()) == F1 * (10201 * (H**0) + 1980 * H) * F1.transpose()
    )
    return D


def skew_ratio():
    """Exact trigonometric sums using pairs of rationals in place of complex floats."""

    def times(z, w):
        return z[0] * w[0] - z[1] * w[1], z[0] * w[1] + z[1] * w[0]

    def root(n):
        w = (F(99, 101), F(20 if n >= 0 else -20, 101))
        a = (F(1), F(0))
        for _ in range(abs(n)):
            a = times(a, w)
        return a

    r = F(97, 100)

    def series(k, l):
        q = F(0)
        for s in (-1, 1):
            for t in (-1, 1):
                x, y = root(s * k + t * l)
                c, d = root(1 + s + t)
                m, n = 1 - r**3 * c, -(r**3) * d
                q += (x * m + y * n) / (m * m + n * n)
        return r ** (k + l) * q / 4

    first, second, den = series(0, 1), series(3, 3), series(0, 0)
    ratio = (first - second) / den
    assert den > 0 and F(744599, 10**6) < ratio < F(744600, 10**6)
    return first, second, den, ratio


def produce(out=TAB):
    H = signs()
    gaussian(H)
    D = optimal(H)
    # Upper triangle only. The diagonal of both H and D is zero.
    emit(
        out,
        "couplings",
        "i j H D_num D_den",
        [
            [i, j, int(H[i, j]), int(D[i, j].numerator), int(D[i, j].denominator)]
            for i in range(36)
            for j in range(i + 1, 36)
            if H[i, j] or D[i, j]
        ],
    )
    r = skew_ratio()
    emit(
        out,
        "common_mode",
        "quantity numerator denominator decimal",
        [
            [key, x.numerator, x.denominator, float(x)]
            for key, x in zip(("first", "second", "denominator", "ratio"), r)
        ],
    )
    print("Peak input correlation", 1980 / 10201, "shared-mode ratio", float(r[-1]))


if __name__ == "__main__":
    produce()
