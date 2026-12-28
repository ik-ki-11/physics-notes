"""Small outward enclosures, using integer square roots and rational arithmetic."""

from fractions import Fraction as Q
from math import isqrt

from common import TABLES, table
from source import ROOT_LEFT, ROOT_RIGHT, parameters

SCALE = 10**52


class Enclosure:
    def __init__(self, a, b=None):
        self.low = Q(a)
        self.high = self.low if b is None else Q(b)
        assert self.low <= self.high

    def __add__(self, other):
        b = as_interval(other)
        return Enclosure(self.low + b.low, self.high + b.high)

    __radd__ = __add__

    def __neg__(self):
        return Enclosure(-self.high, -self.low)

    def __sub__(self, other):
        return self + -as_interval(other)

    def __rsub__(self, other):
        return other + -self

    def __mul__(self, other):
        b = as_interval(other)
        values = [i * j for i in (self.low, self.high) for j in (b.low, b.high)]
        return Enclosure(min(values), max(values))

    __rmul__ = __mul__

    def reciprocal(self):
        assert self.low * self.high > 0
        return Enclosure(1 / self.high, 1 / self.low)

    def __truediv__(self, other):
        return self * as_interval(other).reciprocal()

    def __rtruediv__(self, other):
        return self.reciprocal() * other

    def __pow__(self, n):
        assert isinstance(n, int) and n >= 0
        p = Enclosure(1)
        for _ in range(n):
            p = p * self
        return p


def as_interval(x):
    if isinstance(x, Enclosure):
        return x
    assert isinstance(x, (int, Q))
    return Enclosure(x)


def root(x):
    def floor(q):
        assert q >= 0
        return Q(isqrt(q.numerator * SCALE**2 // q.denominator), SCALE)

    return Enclosure(floor(x.low), floor(x.high) + Q(1, SCALE))


def expand(x, digits=31):
    """Two terminating decimal strings enclosing x, also for negative endpoints."""
    scale = 10**digits

    def fmt(n):
        return (
            ("-" if n < 0 else "") + str(abs(n) // scale) + "." + str(abs(n) % scale).zfill(digits)
        )

    lo = fmt(x.low * scale // 1)
    hi = fmt(-(-x.high * scale // 1))
    assert Q(lo) <= x.low <= x.high <= Q(hi)
    return lo, hi


def certify():
    # A zero exists by continuity. Uniqueness is not needed.
    lo, hi = [parameters(Enclosure(x), root)["tilt"] for x in (ROOT_LEFT, ROOT_RIGHT)]
    assert lo.low > 0 and hi.high < 0
    b = parameters(Enclosure(ROOT_LEFT, ROOT_RIGHT), root)
    assert b["tilt"].low <= 0 <= b["tilt"].high
    for key in ("hit_slack", "cross_slack", "split_slack", "K", "H", "lam"):
        assert b[key].low > 0
    assert b["cheap"].high < b["border"].low
    assert b["border"].high < b["expensive"].low
    assert 0 < b["r"].low < b["r"].high < Q(1, 2)
    for key in ("p", "q"):
        assert Q(1, 2) < b[key].low < b[key].high < 1
    for key in ("lower", "upper_at_v"):
        assert Q("0.21874561808330774107") < b[key].low < b[key].high < Q("0.21874561808330774108")
    assert (b["lower"] - b["upper_at_v"]).low <= 0 <= (b["lower"] - b["upper_at_v"]).high
    return dict(tilt_left=lo, tilt_right=hi, **b)


def run(folder=TABLES):
    results = certify()
    table(
        folder,
        "enclosures",
        "quantity left right",
        ((key, *expand(x)) for key, x in results.items()),
    )


if __name__ == "__main__":
    run()
