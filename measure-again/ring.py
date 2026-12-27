"""Two-tick relays from the original experiment, and a scalable ring of relays."""

from collections import Counter
from fractions import Fraction as Q
from itertools import product
from math import comb, prod

from model import IDENTITY, MAPS, SWAP, TABLES, R, ceildiv, name, save

SCHEDULES = {
    "old": ((99, 20, 101), (9401, 3960, 10201)),
    "square": ((0, 1, 1), (0, 1, 1)),
}


def relay(flip):
    p = list(range(9))
    for i, j in enumerate((0, 2, 1) if flip else (0, 1, 2)):
        for d in (-1, 1):
            p[(3 * i + d) % 9] = (3 * j - d) % 9
    return tuple(p)


def tick(p, x, c, s, h):
    # Channels + upper, + lower, - upper, - lower. Signed real fields.
    out = [Q(0)] * 36
    for base, d in ((0, 1), (18, -1)):
        for i in range(9):
            u, v = x[base + i], x[base + 9 + i]
            out[base + (i + d) % 9] = R * (c * u - s * v) / h
            out[base + 9 + p.index((p[i] + d) % 9)] = R * (s * u + c * v) / h
    return out


def check_relays():
    for flip in (False, True):
        p = relay(flip)
        assert p in MAPS and name(p) == (SWAP if flip else IDENTITY)
        for mode, settings in SCHEDULES.items():
            a = R**2 * prod(Q(s, h) for c, s, h in settings)
            for j in range(3):
                x = [Q(int(i % 9 == 3 * j), 2) for i in range(36)]
                for step, (c, s, h) in enumerate(settings, 1):
                    x = tick(p, x, c, s, h)
                    assert sum(v * v for v in x) == R ** (2 * step)
                y = [sum(x[9 * l + 3 * i] for l in range(4)) / 2 for i in range(3)]
                dest = (0, 2, 1)[j] if flip else j
                assert y == [-a * int(i == dest) for i in range(3)]
                assert sum(v * v for v in x) == R**4
                if mode == "square":
                    assert x == [Q(-a * int(i % 9 == 3 * dest), 2) for i in range(36)]
                yield name(p), mode, j, dest, *y, a, a * a, float(a * a)


def cost(m, t, a):
    b = ceildiv(m, 2 * t)
    return b, 2 * b / a ** (2 * t)


def energies():
    for label, a in (
        ("one_step", R),
        ("relay", R**2),
        ("old_filtered", R**2 * Q(20, 101) * Q(3960, 10201)),
    ):
        for t in range(1, 33):
            b, threshold = cost(64, t, a)
            # The optimal decoder has b+1 ordered bins, requiring b.bit_length() bits.
            yield label, 65, 1, t, a, b, b + 1, b.bit_length(), threshold, float(threshold)


def audit_nine():
    counts = Counter()
    for x in product([1, -1], repeat=9):
        # One four-sign group per beam splitter. Each arm goes through two signs.
        a, b, c, d = [x[i] * x[i + 1] for i in range(0, 8, 2)]
        j = ((a - b) ** 2 + (c - d) ** 2) // 4
        q = prod(x)
        assert q == (-1) ** j * x[-1]
        counts[j, q] += 1
        yield "".join("+" if u == 1 else "-" for u in x), a, b, c, d, j, x[-1], q
    assert all(counts[j, q] == 64 * comb(2, j) for j in range(3) for q in [-1, 1])


def run(folder=TABLES):
    save(
        folder,
        "relays",
        "map schedule input destination port0 port1 port2 amplitude efficiency approx_efficiency",
        check_relays(),
    )
    save(folder, "nine", "archive arm1 arm2 arm3 arm4 bright last target", audit_nine())
    rows = list(energies())
    save(folder, "energy", "model n k T amplitude b bins bits E_over_error approx", rows)
    optimum = {}
    for label in ("one_step", "relay", "old_filtered"):
        choices = [v for v in rows if v[0] == label]
        best = min(choices, key=lambda v: v[-2])
        optimum[label] = best[3]
    assert optimum == {"one_step": 16, "relay": 8, "old_filtered": 1}
    save(
        folder,
        "depth",
        "model n k T b E_over_error approx",
        [
            (tag, 65, k, t, 1, 2 / R ** (4 * t), float(2 / R ** (4 * t)))
            for tag, k, t in (("warm", 1, 32), ("cold", 0, 65))
        ],
    )
    # Choose the best integer depth for each price of the transmitted symbol.
    choices = []
    for n in (9, 17, 33, 65, 129, 257, 513, 1025, 2049):
        m = n - 1
        candidates = [(cost(m, t, R**2), t) for t in range(1, ceildiv(m, 2) + 1)]
        for bits in range(1, ceildiv(m, 2).bit_length() + 1):
            value, t, b = min((v, t, b) for (b, v), t in candidates if b < (1 << bits))
            choices.append((n, 1, bits, t, b, float(value)))
    save(folder, "scaling", "n k bits T b E_over_error_approx", choices)
    print("Two relay maps verified. Best T for 65 contacts", optimum)


if __name__ == "__main__":
    run()
