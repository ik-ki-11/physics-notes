"""Learn a preparation law from correlated groups of spins.

The hidden parameter is theta in [-1,1]. Neither the basis nor the sign
is disclosed. Here v is the square of the two possible parameter values in a
lower-bound argument. All decision rules apply to the full parameter range.
"""

from fractions import Fraction as F
from math import comb, fsum, sqrt

from common import TABLES, table

ROOT_LEFT = F("0.4997637961954095273114132")
ROOT_RIGHT = F("0.4997637961954095273114134")
FIXED = F(7, 32)
DEMO = F(89, 90), F(13, 15), F(2199, 4400)


def strength(m):
    assert m >= 1
    return 1 - F(1, 2 ** (m - 1))


def one(m):
    """One draw, m identical emissions per draw."""
    return 1 / (4 * strength(m)) if m > 1 else F(1)


def pair_tally(n):
    """Optimal risk for n independent draws with two systems each."""
    return random_tally([comb(n, i) / 2**n for i in range(n + 1)])


def random_tally(probs):
    """Known sample count distribution independent of the parameter and of signs."""
    n = len(probs) - 1
    if probs[0] >= fsum(probs[k] / k for k in range(1, n + 1)):
        return 0.0, probs[0]
    lo, hi = 0.0, sqrt(n) + 1
    for _ in range(65):
        u = (lo + hi) / 2
        if fsum(p * (u * u - k) / (k + u) ** 2 for k, p in enumerate(probs)) > 0:
            hi = u
        else:
            lo = u
    risk = fsum(p * k / (k + u) ** 2 for k, p in enumerate(probs))
    return u, risk


def greedy_count(budget):
    """Classical apparatus. Each copy reveals one of two randomly chosen coordinates."""
    # State tracks how many complete draws we hold and whether we know one current bit.
    state = {(0, False): 1}
    for _ in range(budget):
        new = {}
        for (k, half), weight in state.items():
            if half:
                new[(k + 1, False)] = new.get((k + 1, False), 0) + weight
            new[(k, True)] = new.get((k, True), 0) + (1 if half else 2) * weight
        state = new
    return [sum(n for (i, _), n in state.items() if i == k) for k in range(budget // 2 + 1)]


def poly(a, b, v):
    """Return Bayes risk and slope in theta squared for a rule calibrated at v."""
    r = v - a * v * v + 2 * b * v**3 / (1 + v)
    slope = 1 - 2 * v * a + 2 * b * v * v * (3 + 2 * v) / (1 + v) ** 2
    return r, slope


def fixed_pair(m, n, v):
    a, b = strength(m), strength(n)
    return poly(a + b, a * b, v)


def strategy(p, q, v):
    """p, q are unconditional continuation probabilities on their two branches."""
    r = (2 * p - 1) / (2 * p)
    s = 1 - r * r
    # Probability p: two triples, first with overlap r, second with overlap 1/2.
    # Otherwise the first pair was uninformative. The remaining four give
    # either a filtered quartet or a known sign followed by an ordinary pair.
    a = p * (s + F(3, 4)) + (1 - p) * (q - 1 / (8 * q) + (1 - q) * F(3, 2))
    b = p * s * F(3, 4) + (1 - p) * (1 - q) / 2
    return poly(a, b, v)


def endpoints(p, q, v):
    value, slope = strategy(p, q, v)
    return value - v * slope, value + (1 - v) * slope


def posterior(v, mu):
    """Residual variance, reduction from a perfect sign and posterior after each sign."""
    var = v - mu * mu
    gain = var**2 / (1 - mu * mu)
    return (
        var,
        gain,
        [(1 + x * mu) / 2 for x in (1, -1)],
        [(mu + x * v) / (1 + x * mu) for x in (1, -1)],
    )


def four_after_hit(v):
    """Value after one hit. The posterior mean can be chosen +v by symmetry."""
    V, I, pr, post = posterior(v, v)
    vs, gs = zip(*(posterior(v, m)[:2] for m in post), strict=True)
    base = (V - I / 2 + sum(p * (a - b / 2) for p, a, b in zip(pr, vs, gs, strict=True))) / 2
    # For v inside the certified interval, the cheaper class is kept in full.
    x = pr[0]
    return base + x * (gs[0] - I / (1 + x)) / 4, gs[0], gs[1], I / (1 + x) ** 2


def parameters(v, root=sqrt):
    """Closed functions at any v in the certified interval. 'root' can enclose radicals."""
    C = v - v * v
    H = v * v / (1 + v)
    B = C - H * (1 - v) / 2
    D = v - 7 * v * v / 4 + 3 * v**3 / (2 * (1 + v))
    K = H * (1 - v / 2)
    lam = root((C - B) * v * v / 2)
    erasure = B + lam
    hit, low, high, border = four_after_hit(v)
    r = 1 - root(1 - (erasure - D) / K)
    p = 1 / (2 * (1 - r))
    q = root((1 + v) / (1 - v)) / 2
    base = D - K * r * r
    slope = 2 * K * r
    value, tilt = strategy(p, q, v)
    return {
        "v": v,
        "C": C,
        "H": H,
        "B": B,
        "D": D,
        "K": K,
        "lam": lam,
        "erasure": erasure,
        "hit": hit,
        "cheap": low,
        "expensive": high,
        "border": border,
        "r": r,
        "p": p,
        "q": q,
        "L": base,
        "M": slope,
        "hit_slack": hit - base,
        "cross_slack": slope - lam,
        "split_slack": 2 * (slope - lam) - slope * slope / H,
        "lower": (erasure + base) / 2,
        "upper_at_v": value,
        "tilt": tilt,
    }


def sign_risk(v, k):
    """Bayes error after k perfect latent signs. Only k<=3 is needed."""
    return (v, v * (1 - v), v * (1 - v) / (1 + v), v * (1 - v) ** 2 * (1 + 2 * v) / (1 + 3 * v))[k]


def block_routes():
    """Decision tree when lengths can depend on past groups, never on a prefix inside one."""
    v = F(1, 2)
    r = [sign_risk(v, i) for i in range(4)]
    p33, slope = fixed_pair(3, 3, v)
    assert slope == 0 and p33 == FIXED
    pair2 = (r[0] + 2 * r[1] + r[2]) / 4
    after_hit = (r[1] + 2 * r[2] + r[3]) / 4
    four_one = v - v * v * strength(4)
    four_hit = fixed_pair(4, 2, v)[0] * 2 - four_one
    return {
        "six": v - v * v * strength(6),
        "four_two": fixed_pair(4, 2, v)[0],
        "three_three": p33,
        "two_four_or_two_two": (min(four_one, pair2) + min(four_hit, after_hit)) / 2,
        "erasure_four": four_one,
        "erasure_two_two": pair2,
        "hit_four": four_hit,
        "hit_two_two": after_hit,
        "two_two_two": (pair2 + after_hit) / 2,
    }


def run(folder=TABLES):
    v = float(ROOT_LEFT)
    params = parameters(v)
    table(
        folder,
        "six",
        "arrangement lower_or_exact value",
        [(k, str(q), float(q)) for k, q in block_routes().items()],
    )
    table(
        folder,
        "source",
        "budget all_fresh all_locked pair_draws shrink paired_risk lower_pair_or_larger simple_bound",
        (
            (2 * n, 1.0, float(one(2 * n)), n, *pair_tally(n), 1 / (1 + sqrt(n / 2)) ** 2, 2 / n)
            for n in (*range(1, 51), 75, 100, 125, 200, 250, 400, 500)
        ),
    )
    table(
        folder,
        "strength",
        "copies strength per_spin risk_single_draw",
        ((m, str(strength(m)), float(strength(m) / m), float(one(m))) for m in range(1, 25)),
    )
    table(folder, "filters", "symbol value", params.items())
    table(
        folder,
        "certificate",
        "case p q v risk_zero risk_one max_numeric",
        [
            (name, str(p), str(q), str(r), str(z), str(o), float(max(z, o)))
            for name, (p, q, r) in [("rational", DEMO), ("no_taps", (F(1), F(1), F(1, 2)))]
            for z, o in [endpoints(p, q, r)]
        ],
    )
    table(
        folder,
        "classical_feedback",
        "budget mean_hits shrink risk",
        (
            (b, sum(i * w for i, w in enumerate(probs)), *random_tally(probs))
            for b in [*range(1, 41), 60, 100, 200]
            for probs in [[x / 2**b for x in greedy_count(b)]]
        ),
    )
    table(
        folder,
        "trade",
        "p q v risk_zero risk_one",
        (
            (p, params["q"], v, *endpoints(p, params["q"], v))
            for i in range(51)
            for p in [0.95 + i / 1000]
        ),
    )


if __name__ == "__main__":
    run()
