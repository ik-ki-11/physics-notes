"""Generate constrained synthetic amplitude data. See DATA.md for conventions."""
from functools import lru_cache
from mpmath import mp

# Values are dimensionless numbers in one arbitrary squared-energy unit U.
# Deliberately different from 1. The inverse does not import this file.
GAP = "1.73"
NORMALIZATION = "0.37"


def make_oracle(spacing=GAP, normalization=NORMALIZATION, warp="1", eps="0",
                phase="0", contact="0"):
    """Positive spacelike open-superstring disk form factor times a scale.

    warp, eps and contact model artificial controls, not extra string vacua.
    The cache is local to one precision and one build.
    """
    a, scale = 1/mp.mpf(spacing), mp.mpf(normalization)
    warp, eps, phase, contact = map(mp.mpf,(warp,eps,phase,contact))

    @lru_cache(4096)
    def gamma(x):
        return mp.gamma(1+x)

    def evaluate(b,q):
        b,q = mp.mpf(b),mp.mpf(q)
        x,y = a*b,a*q/warp
        v = scale*gamma(x)*gamma(y)/gamma(x+y)
        if contact:
            v += scale*contact*x*y
        if eps:
            v *= 1+eps*mp.cos(2*b+3*q+phase)*mp.sin(3*b-q+phase/2)
        return v
    return evaluate
