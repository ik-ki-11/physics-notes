"""Fit a single, passive time series to lag moments. No simulator inputs.
A grid screens the full catalogue, then two continuous parameters are
refitted for the leading matchings. No likelihood or global-optimum claim.
"""
from pathlib import Path
import numpy as np
from scipy.optimize import least_squares
from listener import design, sensors, pairings, label, read
import sys


def moments(y, start=1, end=18):
    """Population mean is zero by assumption. Do not demean the record."""
    return np.array([y[k:].T @ y[:-k] / (len(y) - k) for k in range(start, end + 1)])


def gamma(p, theta, rho, n):
    T = design(p, theta, n + 1) @ sensors().T
    H = T.reshape(len(T), n + 1, 3, 3)
    return H * rho ** np.arange(n + 1)[None, :, None, None]


class Screen:
    def __init__(self, n=18, ports=3):
        self.ports = ports
        self.lags = n
        self.P = pairings()
        self.theta = np.deg2rad(np.arange(0.5, 20, 0.5))
        self.rho = np.arange(160, 200) / 200
        self.pow = self.rho[None, :] ** np.arange(1, n + 1)[:, None]
        self.bank = np.stack(
            [gamma(self.P, t, 1.0, n)[:, 1:, :ports, :ports] for t in self.theta]
        )
        self.norm = np.square(self.bank).sum((3, 4)).reshape(-1, n) @ (self.pow**2)

    def grid(self, A):
        v = np.einsum("tpkij,kij->tpk", self.bank, A).reshape(-1, len(A))
        score = (A * A).sum() + self.norm - 2 * (v @ self.pow)
        s = score.reshape(len(self.theta), len(self.P), len(self.rho)).transpose(1, 0, 2)
        i, j = np.unravel_index(s.reshape(len(self.P), -1).argmin(axis=1), s.shape[1:])
        return s[np.arange(len(self.P)), i, j], self.theta[i], self.rho[j]

    def estimate(self, y, leading=40):
        assert y.shape[1] == self.ports
        A = moments(y, end=self.lags)
        score, t, r = self.grid(A)
        rows = []
        for i in score.argsort()[:leading]:

            def diff(x):
                return (
                    gamma(self.P[i], *x, len(A))[0, 1:, : self.ports, : self.ports] - A
                ).ravel()

            sol = least_squares(
                diff,
                [t[i], r[i]],
                bounds=([1e-7, 0.8], [np.pi / 9, 0.99999]),
                gtol=1e-10,
                xtol=1e-11,
                ftol=1e-11,
                max_nfev=65,
            )
            if not sol.success:
                raise ValueError(sol.message)
            rows.append((float(2 * sol.cost), int(i), *sol.x, float(score[i])))
        return sorted(rows), score


if __name__ == "__main__":
    y = read(
        sys.argv[1]
        if len(sys.argv) > 1
        else Path(__file__).with_name("inputs") / "rain.csv"
    )
    model = Screen()
    top, _ = model.estimate(y)
    for loss, i, t, rho, _ in top[:4]:
        print(
            label(model.P[i]),
            "degrees",
            round(np.rad2deg(t), 6),
            "retention",
            round(rho, 6),
            "loss",
            round(loss, 7),
        )
