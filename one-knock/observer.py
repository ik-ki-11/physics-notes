"""Decode two readings using only the public protocol and tables. No truth input."""

import argparse
from math import hypot, isfinite, sqrt

from apparatus import read


def ladder(code):
    if not code.is_integer() or not 0 <= code <= 32767:
        raise ValueError("ADC level outside 0..32767")
    return (code + 0.5) / 16 - 1024


def predict(x, y, mode="integer"):
    """Measurements in original units except for mode adc (unsigned integers)."""
    if not all(map(isfinite, (x, y))):
        raise ValueError("expected finite readings")
    if mode == "adc":
        # Exact midpoint comparisons, ties to the lexicographically smaller code.
        ladder(float(x))
        ladder(float(y))
        h = 4 * 100**6 * 101**7
        a, b = ((2 * int(t) - 32767) * h for t in (x, y))
        return min(
            read("integer"),
            key=lambda r: (32 * int(r["num5"]) - a) ** 2 + (32 * int(r["num6"]) - b) ** 2,
        )["pairing"]
    if mode == "integer":
        return min(
            read("integer"), key=lambda r: (float(r["five"]) - x) ** 2 + (float(r["six"]) - y) ** 2
        )["pairing"]
    if mode == "white":
        x, y = x / sqrt(1.0064), y / sqrt(1.0064)
        return min(
            read("decoder"),
            key=lambda r: (
                (float(r["x_sigma"]) - x) ** 2
                + (float(r["y_sigma"]) - y) ** 2
                - 2 * float(r["offset"])
            ),
        )["pairing"]
    if mode in ("heads", "tails"):
        # Thresholds refer to the virtual P0 coordinates on each branch.
        x, y = x / sqrt(1.0064), y / sqrt(1.0064)
        table = read("coin")
        cuts = {
            (r["first"], r["second"]): int(r["threshold_x10000"]) / 10000 for r in read("coin_cuts")
        }
        means = {r["pairing"]: (float(r["x_sigma"]), float(r["y_sigma"])) for r in table}
        undo = {r["rotated"]: r["pairing"] for r in table}

        def compare(i, j):
            if (j, i) in cuts:
                i, j = j, i
            a, b = means[i]
            c, d = means[j]
            length = hypot(a - c, b - d)
            return (
                i
                if (x - a) * (c - a) + (y - b) * (d - b) <= length * cuts.get((i, j), length / 2)
                else j
            )

        name = tournament(list(means), compare)
        return undo[name] if mode == "tails" else name

    if mode != "unknown":
        raise ValueError(mode)
    # For the 15-million protocol far duels are ordinary nearest-centre tests.
    # Use the published integer 5,6 rows through the shared forward model.
    from apparatus import NAMES, design, dot, points

    u = (-49868621, 10**8, -77516011)
    bank, den = design()
    s = sqrt(15_000_000 / dot(u, u)) / den
    y0 = {name: (q * s, r * s) for name, (q, r) in zip(NAMES, points(bank, u))}
    duels = {(row["i"], row["j"]): row for row in read("duels")}

    def winner(i, j):
        i, j = sorted((i, j))
        a, b = y0[i]
        c, d = y0[j]
        r = duels.get((i, j))
        if r is None:
            return i if hypot(a - x, b - y) < hypot(c - x, d - y) else j
        k = int(r["tilt10"])
        si, sj = float(r["sd_i"]), float(r["sd_j"])
        v, w = 10 * (a - c) + k * (b - d), 10 * (b - d) - k * (a - c)
        t = (v * (x - c) + w * (y - d)) * (si + sj)
        return i if t > sj * (v * (a - c) + w * (b - d)) else j

    return tournament(NAMES, winner)


def tournament(labels, winner):
    # Any undefeated label survives a sequential knockout.
    candidate = labels[0]
    for label in labels[1:]:
        candidate = winner(candidate, label)
    if all(i == candidate or winner(i, candidate) == candidate for i in labels):
        return candidate
    return labels[0]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("integer", "adc", "white", "heads", "tails", "unknown"))
    parser.add_argument("five", type=float)
    parser.add_argument("six", type=float)
    a = parser.parse_args()
    print(predict(a.five, a.six, a.mode))
