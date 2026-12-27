"""Alternating Gaussian mixtures for equally spaced optimal-contrast readings.

s denotes the full intensity range in electronic noise standard deviations.
All tabulated probabilities are numerical. The proofs of the exponents and
the cell-count lower bound do not use any numerical quadrature.
"""

import itertools
from math import comb

import mpmath as mp

from model import TABLES, save


def thresholds(b, s):
    """Return all sign changes of the signed density, in units of sigma."""
    d = s / b
    mid = s / 2
    if b == 1:
        return [mid]
    if b == 2:
        z = [mp.exp(d * d / 2)]
    elif b == 3:
        z = [(3 * mp.exp(d * d) - 1) / 2]
    elif b == 4:
        p, q = mp.exp(-2 * d * d), mp.exp(-d * d / 2)
        w = mp.sqrt(4 * q * q - 6 * p + 2 * p * p)
        z = [(3 - p) / (2 * q + w), (2 * q + w) / (2 * p)]
    else:
        raise ValueError("Closed forms are tabulated only for b from 1 to 4")
    roots = [mp.acosh(v) / d for v in z]
    return [mid - u for u in reversed(roots)] + ([mid] if b % 2 else []) + [mid + u for u in roots]


def density(b, s, y):
    return sum(
        (-1) ** j * comb(b, j) * mp.exp(-((y - s * j / b) ** 2) / 2) for j in range(b + 1)
    ) / (2**b * mp.sqrt(2 * mp.pi))


def risk(b, s, cuts):
    """Exact CDF formula before finite precision evaluation."""
    total = mp.mpf(0)
    bounds = [-mp.inf, *cuts, mp.inf]
    for j in range(b + 1):
        for i, (low, high) in enumerate(itertools.pairwise(bounds)):
            if (i - j) % 2:
                weight = mp.ncdf(high - s * j / b) - mp.ncdf(low - s * j / b)
                total += comb(b, j) * weight
    return total / (2**b)


def calculate(b, s):
    cuts = thresholds(b, s)
    assert len(cuts) == b and cuts == sorted(cuts)
    assert max(abs(density(b, s, z)) for z in cuts) < mp.mpf("1e-48")
    best = risk(b, s, cuts)
    halfway = risk(b, s, [s * (2 * j + 1) / (2 * b) for j in range(b)])
    assert 0 < best < mp.mpf(".5") and best <= halfway + mp.mpf("1e-54")
    return best, halfway, cuts


def run(folder=TABLES):
    values = []
    with mp.workdps(70):
        for b in range(1, 5):
            for j in (1, 2, 4, 8, 12, 16, 24, 32, 48, 64, 96, 128):
                s = mp.mpf(j) / 8
                best, simple, cuts = calculate(b, s)
                if b == 2 and j == 16:
                    assert cuts[0] < 0 and cuts[1] > s
                    assert mp.mpf(".39662815469") < best < mp.mpf(".39662815470")
                values.append(
                    (
                        b,
                        float(s),
                        mp.nstr(best, 20),
                        mp.nstr(simple, 20),
                        mp.nstr(1 - 2 * best, 20),
                        " ".join(mp.nstr(x, 20) for x in cuts),
                    )
                )
        # Check the small-s coefficient against closed forms from Hermite polynomials.
        phi = lambda z: mp.exp(-z * z / 2) / mp.sqrt(2 * mp.pi)
        norms = [None, 2 * phi(0), 4 * phi(1), 2 * phi(0) + 8 * phi(mp.sqrt(3))]
        # For H_3, integrate by parts at -sqrt(3),0,+sqrt(3).
        for b in range(1, 4):
            s = mp.mpf("1e-5")
            best, _, _ = calculate(b, s)
            assert abs((1 - 2 * best) * (2 * b / s) ** b - norms[b]) < mp.mpf("1e-10")
    save(folder, "gaussian", "b range_over_sigma error midpoint_error advantage thresholds", values)
    print("Gaussian sign changes and risks checked", len(values))


if __name__ == "__main__":
    run()
