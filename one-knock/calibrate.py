"""Map two estimated population covariances and a short calibration reply to a label.

Use decimal or rational strings. All intervals are exact. The calibrator can
use encode() without seeing the covariances for "low" or "ordered" replies.
"""

import argparse
import sys
from bisect import bisect_right
from fractions import Fraction as Q

from apparatus import TABLES, read
from gain import BASE, HIGH, LOW

D = 4 * 100**6 * 101**7
E = Q(1, 10**6)


def starts(base):
    a = LOW
    result = []
    while a <= HIGH:
        result.append(a)
        a *= base
    return tuple(result)


LOG = starts(BASE)
ORDERED = starts(Q(10001627, 10000000))


def encode(estimate, mode="low"):
    g = max(LOW, min(HIGH, Q(estimate)))
    if mode == "low":
        return format((bisect_right(LOG, g) - 1) % 8, "03b")
    if mode == "ordered":
        return format(bisect_right(ORDERED, g) - 1, "07b")
    raise ValueError(mode)


def possible(z, row):
    # Intersect true gain constraints, then expand for the calibration error.
    a, b = LOW, HIGH
    for obs, col in zip(z, ("five", "six"), strict=True):
        x = int(row[col])
        if x == 0:
            if abs(obs) > E:
                return None
            continue
        p, q = (obs - E) * D / x, (obs + E) * D / x
        a, b = max(a, min(p, q)), min(b, max(p, q))
        if a > b:
            return None
    return max(LOW, a - E), min(HIGH, b + E)


def labels(x, y, folder=TABLES):
    z = Q(x), Q(y)
    matches = []
    for row in read("code", folder):
        interval = possible(z, row)
        if interval:
            matches.append((*interval, row["pairing"]))
    matches.sort()
    assert len(matches) <= 4
    out = []
    for i, (a, b, name) in enumerate(matches):
        assert i == 0 or matches[i - 1][1] < a
        codes = {"rank": {format(i, "02b")}}
        for mode, grid, width in (("low", LOG, 3), ("ordered", ORDERED, 7)):
            lo = bisect_right(grid, a) - 1
            hi = bisect_right(grid, b) - 1
            choices = {format(k % (2**width), f"0{width}b") for k in range(lo, hi + 1)}
            assert all(not choices.intersection(old[3][mode]) for old in out)
            codes[mode] = choices
        out.append((name, a, b, codes))
    return out


def check(folder=TABLES):
    assert len(LOG) == 140 and len(ORDERED) == 123
    for x, y, count in [("0", "-0.716", 4), ("0", "-0.896940", 2)]:
        found = labels(x, y, folder)
        assert len(found) == count
        for name, a, b, codes in found:
            for val in (a, (a + b) / 2, b):
                for mode in ("low", "ordered"):
                    assert encode(val, mode) in codes[mode]
    got = labels("0.000001", "-0.715999", folder)
    assert len(got) == 4 and got[-1][0] == "045372618" and "011" in got[-1][3]["low"]
    assert labels("0.000001001", "-0.716", folder) == []


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Keep assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("five", help="covariance at tick 5")
    parser.add_argument("six", help="covariance at tick 6")
    group = parser.add_mutually_exclusive_group()
    for mode, bits in (("low", 3), ("ordered", 7), ("rank", 2)):
        group.add_argument("--" + mode, help=f"reply of {bits} binary digits, with leading zeros")
    args = parser.parse_args()
    try:
        answers = labels(args.five, args.six)
    except (ValueError, ZeroDivisionError):
        parser.error("Use decimal or rational covariance inputs")
    for key, bits in (("low", 3), ("ordered", 7), ("rank", 2)):
        msg = getattr(args, key)
        if msg is not None:
            if len(msg) != bits or set(msg) - set("01"):
                parser.error(f"Expected {bits} binary digits")
            answers = [a for a in answers if msg in a[3][key]]
    if not answers:
        sys.exit("No compatible label within the stated error bounds")
    for name, a, b, codes in answers:
        print(name, " ".join(k + "=" + ",".join(sorted(v)) for k, v in codes.items()))
