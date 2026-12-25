"""Geometric and energy information already in the record."""
from math import sin, pi
import numpy as np
from memory import jobs, observability
import listener


def produce(folder, out):
    pairs, energies, limit = [], [], []
    rng = np.random.default_rng(7395)
    for tag, w, loc, h in jobs():
        names, R = listener.read(folder / (tag + ".json"))
        D, graph = listener.graph(R)
        m = len(loc)
        L, rank = listener.infer(R)
        U = observability(w, loc, h, L)
        S = U[:m]
        F = (S + U[D * m : (D + 1) * m]) / np.sqrt(2.0)
        G = np.eye(m) + (R[D] + R[D].T) / 2
        assert np.max(abs(G - F @ F.T)) < 1.0e-12
        for i in range(m):
            for j in range(i + 1, m):
                d = np.sqrt(G[i, i] + G[j, j] - 2 * G[i, j])
                assert abs(np.linalg.norm(F[i] - F[j]) - d) < 1.0e-13
                if tag in ("amber", "plum", "jade", "blue"):
                    assert abs(d - (1.0 if j in graph[i] else np.sqrt(2.0))) < 1.0e-12
                pairs.append(
                    [
                        tag,
                        names[i],
                        names[j],
                        D,
                        np.linalg.norm(S[i] - S[j]),
                        d,
                        int(j in graph[i]),
                    ]
                )
        K = listener.gram(R, L)
        lam, Q = np.linalg.eigh(K)
        keep = lam > 1.0e-10
        inv = (Q[:, keep] / lam[keep]) @ Q[:, keep].T
        P = U.T @ inv @ U
        assert np.max(abs(P @ P - P)) < 1.0e-7
        assert abs(np.trace(P) - rank) < 1.0e-7
        x = rng.normal(size=(4096, 4 * w.n))
        y = x @ U.T
        least = np.einsum("ij,ij->i", y @ inv, y)
        norm = (x * x).sum(axis=1)
        assert np.all(norm > least)
        assert np.max(abs(least - ((x @ P) * x).sum(axis=1))) < 1.0e-6
        ratio = least / norm
        assert abs(ratio.mean() - rank / (4 * w.n)) < 0.005
        energies.append([tag, L, rank, 4 * w.n, rank / (4 * w.n), ratio.mean(), np.std(ratio)])
    # Angular spacing 2 pi/m per anchor. Tick duration is one third of this.
    # Graph Laplacian on each sampled cycle, divided by edge length squared.
    for m in (12, 24, 48, 96, 192, 384, 768):
        a = 2 * pi / m
        for r in (1, 2):
            for k in (1, 2):
                lam = 4 * (sin(r * a * k / 2) / (r * a)) ** 2
                alt = 4 * (sin(r * a * (k + m // 2) / 2) / (r * a)) ** 2
                if r == 2:
                    assert abs(lam - alt) < 1.0e-10
                limit.append([m, r, m // r, k, lam, abs(lam - k * k), alt])
    out("prices", "record first second lag simultaneous superposed edge", pairs)
    out("energy", "record frames rank size expected_ratio mean_ratio sd_ratio", energies)
    out("continuum", "ports step sites_per_loop mode eigenvalue error staggered", limit)
