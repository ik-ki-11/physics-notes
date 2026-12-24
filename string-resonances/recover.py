"""A divided-difference inverse. The only model input is a callable G(b,q).

No gamma functions, slope, list of nodes in transfer, or level-mass
relation are supplied to this module. All numbers are in a fixed unit of
mass squared. This is a noiseless-model algorithm with explicit diagnostics,
not an estimator guaranteed to work on noisy cross sections.
"""
from dataclasses import dataclass
from mpmath import mp


class InversionError(ValueError):
    """The scan does not exhibit the required sign pattern."""


def lobatto(count, low, high):
    """Chebyshev extrema including both endpoints, in increasing order."""
    lo, hi = mp.mpf(low), mp.mpf(high)
    if count < 2 or not 0 < lo < hi:
        raise ValueError("Require at least two distinct positive points")
    return tuple(lo + (hi-lo)*mp.sin(mp.pi*j/(2*(count-1)))**2
                 for j in range(count))


def probe_set(r, low="0.25", high="24"):
    """r-1 common anchors and three ordered probes."""
    pts = lobatto(r+2, low, high)
    take = (0, (r+1)//2, r+1)
    anchors = tuple(x for i, x in enumerate(pts) if i not in take)
    return anchors, tuple(pts[i] for i in take)


def barycentric(nodes):
    if len(set(nodes)) != len(nodes):
        raise ValueError("Repeated probe")
    return tuple(1/mp.fprod(x-y for j, y in enumerate(nodes) if i != j)
                 for i, x in enumerate(nodes))


def effective(a, b, la, lb):
    if la == lb:
        raise InversionError("A pair is constant")
    return (b*lb-a*la)/(la-lb)


@dataclass
class Reading:
    left: object
    right: object
    sample: tuple

    @property
    def gap(self):
        return self.right-self.left

    def admissible(self):
        a, b, c = self.sample
        return a > b > c > 0 and self.left > 0 and self.right > 0


class Step:
    """Remove previous poles and compare two adjacent estimates."""
    def __init__(self, previous, probe=None):
        self.previous = tuple(map(mp.mpf, previous))
        self.r = len(self.previous)+1
        self.anchors, self.probes = probe or probe_set(self.r)
        if len(self.anchors) != self.r-1 or len(self.probes) != 3:
            raise ValueError("Wrong number of probes")
        if sorted(self.probes) != list(self.probes):
            raise ValueError("Unordered probes")
        self.points = tuple(self.anchors)+tuple(self.probes)
        if len(set(self.points)) != len(self.points):
            raise ValueError("Repeated sample")
        self.weights = []
        for b in self.probes:
            nodes = tuple(self.anchors)+(b,)
            self.weights.append(tuple(
                (-1)**(self.r-1)*v*mp.fprod(x+mu for mu in self.previous)
                for v, x in zip(barycentric(nodes), nodes)))

    def read(self, values):
        vals = tuple(values)
        if len(vals) != self.r+2:
            raise ValueError("Wrong number of samples")
        common = vals[:self.r-1]
        ell = tuple(mp.fdot(w, common+(f,))
                    for w, f in zip(self.weights, vals[self.r-1:]))
        a, b, c = self.probes
        return Reading(effective(a,b,ell[0],ell[1]),
                       effective(b,c,ell[1],ell[2]), ell)

    def query(self, oracle, q):
        return self.read(oracle(b,q) for b in self.points)

    def strength(self, sample, mu):
        # Magnitude of the coefficient of 1/(b+mu) in the original G.
        return sample[0]*(self.probes[0]+mu)*mp.fprod(
            (mu+x)/(mu-old) for x,old in zip(self.anchors,self.previous))


@dataclass
class Result:
    q: object
    mu: object
    residue: object
    mismatch: object
    evaluations: int
    lo: object
    hi: object


def scan(oracle, previous=(), digits=42, *, last_zero=None, offset="0.039", stride="0.14"):
    """Search by sign, then bisect a small interval.

    The mesh is an explicit numerical choice. It is not a proof of the
    absence of earlier crossings for an arbitrary unknown function.
    """
    step = Step(previous)
    scale = mp.mpf(previous[0]) if len(previous) else mp.one
    last = mp.mpf(last_zero) if last_zero is not None else mp.zero
    start = last+scale*mp.mpf(offset)
    delta = mp.mpf(stride)*scale
    count = 0

    def take(q):
        nonlocal count
        count += 1
        item = step.query(oracle,q)
        if not item.admissible():
            raise InversionError("Loss of positivity or monotonicity")
        return item

    lower, first = start, take(start)
    if first.gap <= 0:
        raise InversionError("No positive initial gap")
    for _ in range(120):
        upper = lower+delta
        now = take(upper)
        if now.gap <= 0:
            break
        lower = upper
    else:
        raise InversionError("No sign change on the stated mesh")
    orig = lower, upper
    tol = mp.power(10,-digits)*scale
    for _ in range(5*digits+64):
        if upper-lower <= tol:
            break
        q = (lower+upper)/2
        if take(q).gap > 0:
            lower = q
        else:
            upper = q
    else:
        raise InversionError("Bisection stalled")
    q = (lower+upper)/2
    reading = take(q)
    mu = (reading.left+reading.right)/2
    return Result(q,mu,step.strength(reading.sample,mu),abs(reading.gap),count,*orig)


def ladder(oracle, levels, digits=42, **mesh):
    out = []
    for _ in range(levels):
        out.append(scan(oracle, [row.mu for row in out], digits=digits,
                        last_zero=out[-1].q if out else None, **mesh))
    return out


def condition(nodes, mu):
    """Sharp first-order relative amplification for the pole ratio and
    for its divided-difference denominator, with previous poles and q fixed.
    """
    v = barycentric(nodes)
    factor = mp.fprod(x+mu for x in nodes)
    kden = factor*mp.fsum(abs(w)/(mu+x) for w,x in zip(v,nodes))
    kmass = factor*mp.fsum(map(abs,v))/mu
    return kmass,kden
