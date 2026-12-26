"""Optional numerical audit, separate from the rational and ball proofs.

Construct the step from two permutations. Sum the infinite stationary series by
doubling, predict directly from a dense lag matrix, and independently evaluate
the covariance sensitivities of all 5,760 surviving designs. No files written.
"""

from fractions import Fraction
from itertools import product
from statistics import NormalDist

import numpy as np

from apparatus import HERE, MAPS, NAMES, read
from correlated import S, gram

I = np.eye(36)
R = 0.97
BATH = 1 - R**2
C = np.tile(np.eye(9)[::3], (1, 4)) / 2


def step(p, twice=False):
    # First store the two rails in their individual slot coordinates.
    permutation = np.eye(9)[np.argsort(p)]
    change = np.eye(36)
    for k in (9, 27):
        change[k : k + 9, k : k + 9] = permutation
    translate = np.zeros((36, 36))
    for k in (0, 9, 18, 27):
        translate[k : k + 9, k : k + 9] = np.roll(np.eye(9), 1 if k < 18 else -1, axis=0)
    theta = 2 * np.arctan(0.1) * (1 + int(twice))
    c, s = np.cos(theta), np.sin(theta)
    rotation = np.kron(np.eye(2), np.kron([[c, -s], [s, c]], np.eye(9)))
    return R * (change.T @ translate @ change @ rotation)


def stationary(f, a):
    # Sums t=0,...,2047, leaving less than 1e-53 of the weight for a unit source.
    out = BATH * a
    for _ in range(11):
        out = out + f @ out @ f.swapaxes(-2, -1)
        f = f @ f
    return out


def twins():
    sources = read("minimax", HERE.parent / "quiet-sky" / "tables")
    w = I.copy()
    for row in sources:
        i, j = int(row["i"]), int(row["j"])
        w[i, j] = w[j, i] = float(Fraction(row["exact_correlation"]))
    assert np.linalg.eigvalsh(w).min() > 0
    fa, fb = (step(MAPS[NAMES.index(code)]) for code in ("012378645", "015372648"))
    sb = stationary(fb, w)
    a, b = I.copy(), I.copy()
    lags = []
    for k in range(300):
        lags.append(C @ a @ C.T)
        assert np.max(np.abs(lags[-1] - C @ b @ sb @ C.T)) < 2e-13
        a, b = fa @ a, fb @ b
    for port, row in enumerate(read("variance")):
        w = I.copy()
        for v in read("sources"):
            if int(v["port"]) == port:
                i, j = int(v["i"]), int(v["j"])
                w[i, j] = w[j, i] = float(Fraction(v["witness"]))
        assert np.linalg.eigvalsh(w).min() > 0
        val = C[port] @ stationary(fb, w) @ C[port]
        assert abs(val - float(row["signal_var"])) < 1e-12

    # Direct Schur complements for full prefixes, including unused residue blocks.
    z = NormalDist().inv_cdf(0.95)
    for row in read("memory"):
        length = int(row["full_frames"])
        if length not in (0, 1, 4, 7, 10, 22, 40, 190):
            continue
        if length:
            g = np.block(
                [
                    [lags[j - i] if j >= i else lags[i - j].T for j in range(length)]
                    for i in range(length)
                ]
            )
            g += 0.0064 * np.eye(len(g))
        for k in (12, 21):
            v = 1.0064
            if length:
                c = np.concatenate([lags[k + i][2] for i in range(length)])
                v -= c @ np.linalg.solve(g, c)
            gap = np.linalg.norm((lags[k] - C @ np.linalg.matrix_power(fb, k) @ C.T)[2])
            assert abs((2 * z / gap) ** 2 * v - float(row["e" + str(k)])) < 5e-9
    print("A/B stationary output law through lag 299, source variances and dense history checks OK")


def coefficients(f, doubled, switch, other):
    # Direct derivative of the 2x2 output covariance w.r.t. a 36x36 source.
    def outer(a, b):
        return a[:, :, None] * b[:, None, :]

    v = np.zeros((len(f), 2, 36))
    v[:, 1] = C[other]
    out = np.zeros((len(f), 3, 36, 36))
    for clock in range(6, -1, -1):
        if clock == 5:
            v[:, 0] = C[0]
        aa, bb = outer(v[:, 0], v[:, 0]), outer(v[:, 1], v[:, 1])
        ab = outer(v[:, 0], v[:, 1])
        q = np.stack((aa, bb, (ab + ab.swapaxes(-2, -1)) / 2), axis=1)
        if clock:
            out += BATH * q
            v = v @ (doubled if clock == switch else f)
        else:
            out += stationary(f[:, None].swapaxes(-2, -1), q)
    out[:, :, np.arange(36), np.arange(36)] = 0
    return out.reshape(len(f), 3, -1)


def all_cases():
    peak = 0.0
    for i in range(0, 720, 48):
        plans = MAPS[i : i + 48]
        f, doubled = (np.stack([step(p, flag) for p in plans]) for flag in (False, True))
        for switch, other in product((2, 3, 5, 6), (0, 1)):
            dense = coefficients(f, doubled, switch, other)
            integer = gram(plans, switch, other) / S
            peak = max(peak, float(np.amax(np.linalg.norm(integer - dense, axis=2))))
    assert peak < 2.3e-6
    print("5,760 covariance maps, largest numerical row discrepancy", peak)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    twins()
    all_cases()
