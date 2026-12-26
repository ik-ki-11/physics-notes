"""Exhaust the continuum of 3-port directions by finite, exact square covers.

Replay needs only the standard library. To find certificates, NumPy suggests
one obstruction at a time. NO floating-point calculation can certify a leaf.
"""

import gzip
from itertools import product

from apparatus import TABLES, VAR, design, save
from settings import (
    BELOW,
    FIXED_LABEL,
    FLIP_LOW,
    FLIP_NORMAL,
    FLIP_SPECIAL,
    PAIR,
    SIDES,
    TRI,
    UNIT,
)

MASKS = list(product((2, 3, 5, 6), (0, 1)))
# Each node is three bytes, big endian. 0 = split, 1 = triangle.
# Otherwise subtract 2 and take quotient and remainder modulo 720.
TRIPLES = list(zip(TRI, TRI[1:] + TRI[:1], SIDES))
FILE = "squares.bin.gz"
FLIP_FILE = "coin.bin.gz"


def child(x, y, h):
    # Dyadic square with centre (x/h, y/h) and half-width 1/h.
    for a in (-1, 1):
        for b in (-1, 1):
            yield 2 * x + a, 2 * y + b, 2 * h


def inspector(bank, scale, axis, coin=False):
    """Return an exact integer test for one leaf on the given cube face."""
    i, j = (axis + 1) % 3, (axis + 2) % 3
    left = (FLIP_LOW if coin else BELOW) * VAR[1] * UNIT**2
    right = scale**2 * VAR[0]

    def leaf(code, x, y, h):
        assert code > 0
        if code == 1:
            assert not coin
            checks = TRIPLES
        else:
            a, b = divmod(code - 2, 720)
            assert 0 <= a < b < 720
            threshold = FLIP_SPECIAL if FIXED_LABEL in (a, b) else FLIP_NORMAL
            checks = [(a, b, threshold if coin else PAIR)]
        norm2 = h * h + max(0, abs(x) - 1) ** 2 + max(0, abs(y) - 1) ** 2
        for a, b, threshold in checks:
            p, q = bank[a]
            r, s = bank[b]
            u, v = p[i] - r[i], p[j] - r[j]
            w, z = q[i] - s[i], q[j] - s[j]
            X = (p[axis] - r[axis]) * h + u * x + v * y
            Y = (q[axis] - s[axis]) * h + w * x + z * y
            # Convexity bounds the numerator on the whole closed square
            # by its largest vertex. Opposite vertices are paired here.
            limit = right * threshold**2 * norm2
            for sign in (-1, 1):
                c, d = u + sign * v, w + sign * z
                top = X * X + Y * Y + c * c + d * d + 2 * abs(X * c + Y * d)
                if left * top > limit:
                    return False
        return True

    return leaf


def replay(raw, builder=design, coin=False):
    """Validate every certificate, including tree boundaries and full coverage."""
    pos = 0
    result = []
    for switch, other in MASKS:
        bank, scale = builder(switch, other)
        for axis in range(3):
            verify = inspector(bank, scale, axis, coin)
            stack = [(0, 0, 1)]
            n, tri, depth = 0, 0, 0
            while stack:
                x, y, h = stack.pop()
                assert pos + 3 <= len(raw)
                code = int.from_bytes(raw[pos : pos + 3], "big")
                pos += 3
                if code == 0:
                    assert h < 2**45
                    stack.extend(reversed(list(child(x, y, h))))
                    continue
                if not verify(code, x, y, h):
                    raise ValueError((switch, other, axis, code, x, y, h))
                n += 1
                tri += int(code == 1)
                depth = max(depth, h.bit_length() - 1)
            result.append([switch, other, axis, n - tri, tri, depth])
    assert pos == len(raw)
    return result


def generate(bank, scale, coin=False):
    """Floating filters accelerate search. A false rejection can only slow it down."""
    import numpy as np

    y = np.asarray(bank, dtype=float) / float(scale)
    ii, jj = np.triu_indices(720, 1)
    V = y[ii] - y[jj]
    order = np.argsort(np.sum(V * V, axis=(1, 2)), kind="stable")
    ids = 2 + ii[order] * 720 + jj[order]
    V = V[order] * ((FLIP_LOW if coin else BELOW) * VAR[1] / VAR[0]) ** 0.5
    out = bytearray()
    special = (ii[order] == FIXED_LABEL) | (jj[order] == FIXED_LABEL)
    targets = (
        np.where(special, FLIP_SPECIAL, FLIP_NORMAL) / UNIT
        if coin
        else np.full(len(ids), PAIR / UNIT)
    )
    for axis in range(3):
        verify = inspector(bank, scale, axis, coin)
        i, j = (axis + 1) % 3, (axis + 2) % 3
        # columns: value at centre per coordinate, two slopes, radius bound
        a, b, c = (V[:, :, k] for k in (axis, i, j))
        cols = np.concatenate((a, b, c, abs(b) + abs(c)), axis=1)
        stack = [(0, 0, 1, np.arange(len(V)))]
        while stack:
            x, y0, h, subset = stack.pop()
            # A necessary condition for a pair to violate separation
            # somewhere below this node. Reject far pairs in batches.
            data = cols[subset]
            width = targets[subset] * (h * h + (abs(x) + 1) ** 2 + (abs(y0) + 1) ** 2) ** 0.5
            ax = data[:, 0] * h + data[:, 2] * x + data[:, 4] * y0
            ay = data[:, 1] * h + data[:, 3] * x + data[:, 5] * y0
            keep = (abs(ax) <= data[:, 6] + width + 0.0001) & (
                abs(ay) <= data[:, 7] + width + 0.0001
            )
            subset, ax, ay, data = subset[keep], ax[keep], ay[keep], data[keep]
            lim = targets[subset] ** 2 * (
                h * h + max(0, abs(x) - 1) ** 2 + max(0, abs(y0) - 1) ** 2
            )
            passed = np.ones(len(ax), dtype=bool)
            sq = ax * ax + ay * ay
            for sign in (-1, 1):
                u = data[:, 2] + sign * data[:, 4]
                v = data[:, 3] + sign * data[:, 5]
                passed &= sq + u * u + v * v + 2 * abs(ax * u + ay * v) <= lim * (1 + 1e-12)
            code = 0
            for candidate in ids[subset[passed]]:
                if verify(int(candidate), x, y0, h):
                    code = int(candidate)
                    break
            if not coin and not code and h >= 64 and verify(1, x, y0, h):
                code = 1
            if not code:
                if h > 2**40:
                    raise ArithmeticError("no covering witness found")
                stack.extend((*q, subset) for q in reversed(list(child(x, y0, h))))
            out.extend(code.to_bytes(3, "big"))
    return out


def run(folder=TABLES, renew=False, coin=False):
    file = FLIP_FILE if coin else FILE
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    if renew:
        stream = bytearray()
        for switch, other in MASKS:
            stream.extend(generate(*design(switch, other), coin=coin))
            print("Covered", switch, other, len(stream) // 3, "nodes so far", flush=True)
    else:
        stream = gzip.decompress((TABLES / file).read_bytes())
    report = replay(stream, coin=coin)
    if renew:
        (folder / file).write_bytes(gzip.compress(stream, compresslevel=9, mtime=0))
    save(
        folder,
        "coin_cover" if coin else "cover",
        "switch other axis pair_leaves triangle_leaves depth",
        report,
    )
    print(
        "Verified",
        sum(r[3] for r in report),
        "pair boxes and",
        sum(r[4] for r in report),
        "triangle boxes, max depth",
        max(r[5] for r in report),
    )


if __name__ == "__main__":
    import argparse

    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--renew", action="store_true", help="search again and replace certificate")
    p.add_argument("--coin", action="store_true", help="check the fair-bit lower bound")
    args = p.parse_args()
    run(renew=args.renew, coin=args.coin)
