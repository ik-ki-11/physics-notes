"""Read two controlled experiments. This module does not know the wiring.

The extra assumption is a spatially uniform, synchronised operation which
can either exchange the lanes or rotate them by a positive quarter turn.
Each experiment starts from rest. See the paper before interpreting this as
information obtained passively, or as an inverse for arbitrary graphs.
"""
from math import gcd
import json
from pathlib import Path
import numpy as np


def recover(exchange, turn, spacing, stride=1):
    """Indices use the same oriented station order in both lanes.

    For every delay t=1,...,floor(b/2), source, wait and receiver, the two
    arrays contain a signed scalar response. A single tap has norm one.
    Rounding is exact for entrywise errors strictly below one eighth.
    """
    raw = 2 * (np.asarray(exchange) + np.asarray(turn))
    c = np.rint(raw).astype(int)
    b = spacing
    m = c.shape[-1]
    n = b * m
    if c.shape != (b // 2, m, 2 * b - 1, m) or m < 3:
        raise ValueError("need at least three aligned ports, and the full probe record")
    if gcd(b, stride) != 1 or stride < 1 or (2 * stride) % m == 0:
        raise ValueError("this decoder needs coprime spacing and distinct neighbours")
    mapping = np.full(n, -1, int)
    mapping[::b] = np.arange(0, n, b)

    def add(i, j):
        if mapping[i] not in (-1, j):
            raise ValueError("conflicting constraints")
        mapping[i] = j

    for t in range(1, b // 2 + 1):
        for i in range(m):
            frame = c[t - 1, i]
            if np.any(frame < 0) or np.any(frame > 2) or frame[b - 1].any():
                raise ValueError("impossible count")
            hits = {}
            for u in range(1, b):
                seen = frame[u - 1]
                later = frame[u - 1 + b]
                total = int(seen.sum())
                if not total:
                    if later.any():
                        raise ValueError("inconsistent later count")
                    continue
                a = np.repeat(np.arange(m), seen)
                if total > 2 or later.sum() != total:
                    raise ValueError("impossible multiplicity")
                # Candidate assignments of signs. Two hits at the same
                # receiver already determine both direction labels.
                if total == 1:
                    options = [{1: a[0]}, {-1: a[0]}]
                elif a[0] == a[1]:
                    options = [{1: a[0], -1: a[0]}]
                else:
                    options = [{1: a[0], -1: a[1]}, {1: a[1], -1: a[0]}]
                valid = []
                for signs in options:
                    shifted = np.zeros(m, int)
                    for s, j in signs.items():
                        shifted[(j + s * stride) % m] += 1
                    if np.array_equal(shifted, later):
                        valid.append(signs)
                if len(valid) != 1:
                    raise ValueError("could not assign directions")
                for s, j in valid[0].items():
                    if s in hits:
                        raise ValueError("two visits by one packet")
                    hits[s] = j
                    add((b * i + s * t * stride) % n, (b * j - s * u * stride) % n)
            if len(hits) != 2:
                raise ValueError("lost packet")
    if not np.array_equal(np.sort(mapping), np.arange(n)):
        raise ValueError("result is not a bijection")
    return mapping


def load(path):
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    return recover(data["exchange"], data["turn"], data["spacing"])


if __name__ == "__main__":
    import sys

    p = (
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else Path(__file__).parent / "inputs" / "switch.json"
    )
    print("A slots in order. Co-located B slots:")
    print(*load(p))
