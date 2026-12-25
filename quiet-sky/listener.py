"""Blind inversion of one uninterrupted three-port record.

No generator or answer table is imported. Inputs are frame number and
three signed readings. Assumptions are stated in README.en.md.
"""
import numpy as np
from itertools import permutations
from pathlib import Path
import sys


def pairings():
    hidden = (1, 2, 4, 5, 7, 8)
    a = np.tile(np.arange(9), (720, 1))
    a[:, hidden] = list(permutations(hidden))
    return a


def label(q):
    return "".join(str(int(x)) for x in q)


def sensors():
    return np.tile(np.eye(9)[::3], (1, 4)) * 0.5


def dynamics(P, theta):
    """Independent first-track site coordinates, sign + then sign -.
    Within each sign: all first-track amplitudes, then all second-track ones.
    """
    P = np.atleast_2d(P)
    r = np.arange(len(P))[:, None]
    j = np.arange(9)
    inv = np.argsort(P, axis=1)
    c, s = np.cos(theta), np.sin(theta)
    U = np.zeros((len(P), 36, 36))
    for sign, o in [(1, 0), (-1, 18)]:
        a = (j + sign) % 9 + o
        b = inv[r, (P + sign) % 9] + o + 9
        U[r, a, j + o], U[r, a, j + o + 9] = c, -s
        U[r, b, j + o], U[r, b, j + o + 9] = s, c
    return U


def design(P, theta, n):
    U = dynamics(P, theta)
    H = np.empty((len(U), n, 3, 36))
    H[:, 0] = sensors()
    for j in range(1, n):
        H[:, j] = H[:, j - 1] @ U
    return H.reshape(len(U), 3 * n, 36)


def read(path):
    x = np.loadtxt(path, delimiter=",", skiprows=1, ndmin=2)
    if x.shape[1] != 4 or not np.array_equal(x[:, 0], np.arange(len(x))):
        raise ValueError("Expected consecutive frames and three signed readings")
    return x[:, 1:]


def equations(y):
    """Reciprocity leaves nine coefficients of the degree-18 polynomial."""
    n = len(y) - 18
    if n < 3:
        raise ValueError("At least 21 frames needed for this solver")
    L = [y[j : j + n] + y[18 - j : 18 - j + n] for j in range(1, 9)]
    A = np.stack([*L, y[9 : 9 + n]], axis=-1).reshape(-1, 9)
    b = -(y[18:] + y[:n]).reshape(-1)
    return A, b


def recurrence(y):
    A, b = equations(y)
    h, _, rank, s = np.linalg.lstsq(A, b, rcond=1e-11)
    if rank < 9:
        raise ValueError("The nine recurrence coefficients are not determined")
    coef = np.r_[1.0, h, h[-2::-1], 1.0]
    roots = np.roots(coef)
    phases = np.sort(np.abs(np.angle(roots)))[::2]
    return coef, phases, float(np.max(abs(abs(roots) - 1))), float(s[0] / s[-1])


def march(y, poly, steps):
    z = list(y[-18:])
    for _ in range(steps):
        z.append(-poly[:-1] @ np.asarray(z[-18:]))
    return np.array(z[18:])


def fits(P, theta, y):
    """Distances to ranges of the observability matrices, unrestricted initial states."""
    H = design(P, theta, len(y))
    Q, s, Vh = np.linalg.svd(H, full_matrices=False)
    b = y.ravel()
    mask = s > 1.0e-10
    u = (Q.transpose(0, 2, 1) @ b) * mask
    residual = np.linalg.norm(b[None, :] - (Q @ u[..., None])[:, :, 0], axis=1)
    x = (
        Vh.transpose(0, 2, 1) @ np.divide(u, s, out=np.zeros_like(u), where=mask)[..., None]
    )[:, :, 0]
    return residual, mask.sum(axis=1), x


def solve(y):
    poly, angles, drift, cond = recurrence(y)
    if drift > 1.0e-6 or not 0 < angles[0] < np.pi / 9:
        raise ValueError(
            "Off-circle roots or incompatible turn. Use a noise-aware analysis."
        )
    P = pairings()
    err, r, x = fits(P, angles[0], y)
    return dict(
        order=np.argsort(err),
        residual=err,
        initial=x,
        rank=r,
        poly=poly,
        angles=angles,
        drift=drift,
        condition=cond,
    )


if __name__ == "__main__":
    y = read(
        sys.argv[1]
        if len(sys.argv) > 1
        else Path(__file__).with_name("inputs") / "first.csv"
    )
    result = solve(y)
    print("Turn in degrees:", np.rad2deg(result["angles"][0]))
    for i in result["order"][:4]:
        print(label(pairings()[i]), "residual", result["residual"][i])
    print("Next frame:", march(y, result["poly"], 1)[0])
