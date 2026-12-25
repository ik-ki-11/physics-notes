"""Generate uninterrupted synthetic records, without taps or restarts.
The two tracks are stored in their own coordinates, so a switch uses rho
and rho^{-1} before the two uniform shifts. The listener uses a different
coordinate system. This file is not needed to run either observer.
"""
import numpy as np
from itertools import permutations
from pathlib import Path
from store import emit


def case():
    rng = np.random.default_rng(20261225)
    i = int(rng.integers(720))
    table = list(permutations((1, 2, 4, 5, 7, 8)))
    p = np.arange(9)
    p[p % 3 != 0] = table[i]
    v = np.rint(rng.normal(size=36) * 100).astype(int)
    return p, v


def local(p, v):
    z = v.reshape(2, 2, 9).copy()
    z[:, 1, p] = v.reshape(2, 2, 9)[:, 1, :]
    return z


def move(z, p, c, s):
    a, b = z[:, 0], z[:, 1]
    h = np.empty_like(z)
    h[:, 0] = c * a - s * b[:, p]
    h[:, 1, p] = s * a + c * b[:, p]
    h[0] = np.roll(h[0], 1, axis=1)
    h[1] = np.roll(h[1], -1, axis=1)
    return h


def record(p, v, angle, length):
    z = local(p, v.astype(float))
    answer = np.empty((length, 3))
    c, s = np.cos(angle), np.sin(angle)
    for i in range(length):
        answer[i] = z[:, :, ::3].sum(axis=(0, 1)) / 2
        z = move(z, p, c, s)
    return answer


def episode(folder):
    p, v = case()
    y = record(p, v / 100, 2 * np.arctan(0.1), 181)
    for key, span in [("first", range(21)), ("future", range(21, 181))]:
        emit(
            folder,
            key,
            "tick P0 P1 P2",
            [[t, *[format(a, ".17g") for a in y[t]]] for t in span],
        )
    return y


def counts(folder):
    """Twelve exact measurements in a common unit. The decoder may use
    any common nonzero rescaling and never needs the unit or initial state.
    """
    p, v = case()
    z = local(p, v.astype(object))
    rows = []
    for t in range(12):
        rows.append([t, *(z[:, :, ::3].sum(axis=(0, 1)) * 101 ** (11 - t))])
        z = move(z, p, 99, 20)
    emit(folder, "counts", "tick P0 P1 P2", rows)
    return np.asarray([r[1:] for r in rows], float) / (200.0 * 101**11)


def soaked(p, theta, rho, sigma, n, seed):
    """One uninterrupted stationary series. Innovations are not observed."""
    rng = np.random.default_rng(seed)
    z = rng.normal(size=(2, 2, 9))
    c, s = np.cos(theta), np.sin(theta)
    shocks = rng.normal(size=(n, 2, 2, 9)) * np.sqrt(1 - rho * rho)
    obs = rng.normal(size=(n, 3)) * sigma
    for i in range(n):
        obs[i] += z[:, :, ::3].sum(axis=(0, 1)) / 2
        z = rho * move(z, p, c, s) + shocks[i]
    return obs


def stream(folder):
    p = np.array(list(map(int, "012378645")))
    y = soaked(p, 2 * np.arctan(0.1), 0.97, 0.08, 40960, 24601)
    for key, idx in [("rain", range(32768)), ("later", range(32768, len(y)))]:
        emit(folder, key, "tick P0 P1 P2", ([i, *y[i]] for i in idx))
    return y
