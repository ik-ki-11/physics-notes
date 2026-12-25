"""Blind three-point observer. No simulator parameters or table lookups."""
from pathlib import Path
import sys
import numpy as np
import listener as obs
from rain import Screen, gamma


def templates(p, theta, rho, ports=3):
    # 3 x 24 x 24 mixed moments, ignoring an arbitrary common factor.
    n = 224
    L = obs.design(p, theta, n + 21).reshape(len(p), n + 21, 3, 36)[:, :, :ports]
    S = np.concatenate([L[:, l : l + n] * rho**l for l in range(0, 22, 3)], axis=2)
    S = S.transpose(0, 1, 3, 2).reshape(len(p), 36 * n, 8 * ports)
    weight = np.repeat(rho ** (3 * np.arange(n)), 36)
    W = np.stack(
        [
            ((S[:, :, i] * weight)[:, None, :] * S.transpose(0, 2, 1)) @ S
            for i in range(ports)
        ],
        axis=1,
    )
    W *= (1 - rho**2) ** 1.5
    return W


def measure(y):
    m = len(y) - 21
    S = np.column_stack([y[k : k + m] for k in range(0, 22, 3)])
    empirical = np.array([S.T @ (S * S[:, i, None]) for i in range(y.shape[1])]) / m
    return empirical


def identify(y, screen, leading=40):
    ranked, _ = screen.estimate(y, leading=leading)
    loss, i, t, r, _ = ranked[0]
    # Compare predicted covariances for every matching at the fitted
    # continuous parameters. Numerical grouping is an estimator, not
    # the exact proof of equality in the separate integer audit.
    G = gamma(screen.P, t, r, 18)[:, :, : screen.ports, : screen.ports]
    ties = screen.P[np.max(abs(G - G[i]), axis=(1, 2, 3)) < 1.0e-9]
    codes = [obs.label(p) for p in ties]
    if len(codes) == 1:
        return codes[0], codes, t, r, loss, None
    W = templates(ties, t, r, screen.ports).reshape(len(ties), -1)
    dots = W @ measure(y).ravel()
    norms = np.linalg.norm(W, axis=1)
    best = int(np.argmax(abs(dots) / norms))
    return codes[best], codes, t, r, loss, dots[best] / norms[best] ** 2


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Pass a tick,P0,P1[,P2] CSV file.")
    data = np.loadtxt(sys.argv[1], delimiter=",", skiprows=1, ndmin=2)
    if data.shape[1] not in (3, 4) or not np.array_equal(data[:, 0], np.arange(len(data))):
        raise ValueError("Consecutive tick,X,Y[,Z] rows expected")
    answer = identify(data[:, 1:], Screen(ports=data.shape[1] - 1))
    print("Selected, ties, turn (radians), retention, loss, fitted skew (if needed)")
    print(answer)
