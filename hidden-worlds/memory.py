"""Connect the listener's predictions to independent states of the hidden system."""
from math import gcd
import numpy as np
import listener as obs
from world import World, ports, THETA

TESTS = 4096


def jobs():
    yield "amber", World(), ports(), 1
    yield "plum", World(jump=13), ports(), 2
    yield "jade", World(jump=13), ports(), 3
    yield "blue", World(), ports(), 6
    yield "copper", World(jump=13, theta=THETA), ports(), 3
    yield "slate", World(jump=13), np.random.default_rng(535).permutation(36), 1


def observability(w, loc, h, k):
    """One column per initial coordinate. A direct construction for audit."""
    d = 4 * w.n
    z = np.eye(d).reshape(d, 2, 2, w.n)
    return w.trace(z, loc, k - 1, h).transpose(0, 2, 1).reshape(k * len(loc), d)


def summary(folder, out):
    tab, predict, errors, cases, scales = [], [], [], [], []
    for j, (tag, w, loc, h) in enumerate(jobs()):
        file = folder / (tag + ".json")
        names, R = obs.read(file)
        report = obs.inspect(file)
        k = report["memory"]
        rank = report["rank"]
        m = len(names)
        tab.append(
            [
                tag,
                w.jump,
                w.theta,
                h,
                m,
                report["first"],
                "+".join(map(str, report["degrees"])),
                "+".join(map(str, report["sizes"])),
                " | ".join(report["cycles"]),
                k,
                rank,
                4 * w.n - rank,
            ]
        )
        # Verification is the only place where we compare with hidden states.
        rows = observability(w, loc, h, k + 2)
        G = obs.gram(R, k + 2) if k + 2 <= len(R) else None
        assert G is not None and np.max(abs(G - rows @ rows.T)) < 1.0e-12
        assert np.linalg.matrix_rank(rows[: k * m], tol=1.0e-9) == rank
        assert np.linalg.matrix_rank(rows[: (k - 1) * m], tol=1.0e-9) < rank
        assert np.linalg.matrix_rank(rows, tol=1.0e-9) == rank
        rng = np.random.default_rng(2490 + j)
        new = rng.normal(size=(TESTS, 2, 2, w.n))
        history = w.trace(new, loc, k, h).transpose(1, 0, 2).reshape(TESTS, -1)
        for r in range(1, k + 1):
            A, mse, d = obs.train(R, r)
            f = history[:, : r * m] @ A.T
            diff = f - history[:, r * m : (r + 1) * m]
            row_error = A @ rows[: r * m] - rows[r * m : (r + 1) * m]
            independent = (row_error**2).sum() / m
            assert abs(independent - mse) < 1.0e-9
            assert abs(np.mean(diff**2) - mse) < 0.035
            if r == k:
                assert np.max(abs(diff)) < 1.0e-8
            predict.append(
                [
                    tag,
                    r,
                    d,
                    mse,
                    independent,
                    np.mean(diff**2),
                    np.max(abs(diff)),
                    np.max(abs(row_error)),
                ]
            )
            # Here only the movie, not the calibration responses, is noisy.
            for noise in (0.0, 0.001, 0.01, 0.05, 0.2):
                B, risk, _ = obs.train(R, r, noise)
                residual = rows[r * m : (r + 1) * m] - B @ rows[: r * m]
                loss = ((residual**2).sum() + noise**2 * (B**2).sum()) / m
                assert abs(loss - risk) < 1.0e-9
                errors.append([tag, r, noise, risk, np.linalg.norm(B) / np.sqrt(m)])
        # Free rollout on fresh states, without ever feeding the truth back.
        A = obs.train(R, k)[0]
        truth = w.trace(new[:48], loc, k + 95, h)
        trial = list(truth[:k].copy())
        for t in range(k, k + 96):
            y = np.concatenate(trial[-k:], axis=1) @ A.T
            assert np.max(abs(y - truth[t])) < 1.0e-7
            trial.append(y)
            cases.append(
                [
                    tag,
                    t - k + 1,
                    np.sqrt(np.mean((y - truth[t]) ** 2)),
                    np.max(abs(y - truth[t])),
                ]
            )
        # Probe sensitivity to the numerical rank threshold.
        for tol in (1.0e-8, 1.0e-10, 1.0e-12):
            L, Rk = obs.infer(R, tol)
            scales.append([tag, tol, L, Rk])
            assert (L, Rk) == (k, rank)
    out(
        "reports",
        "record jump theta stride ports first degrees components loops "
        "memory rank invisible",
        tab,
    )
    out(
        "prediction",
        "record frames rank mse measured_operator test_mse max_test " "max_operator",
        predict,
    )
    out("noise", "record frames sensor_sd mse weight_rms", errors)
    out("rollout", "record ahead rmse largest", cases)
    out("rank_check", "record tolerance frames rank", scales)


def spacing(out):
    stats = []
    for b in (1, 2, 3, 4, 6):
        for h in (1, 2, 3, 4, 5, 6, 8, 9, 12):
            w = World()
            m = w.n // b
            loc = list(range(0, w.n, b))
            d = gcd(h, b)
            lag, step = b // d, h // d
            branches = 1 if not (2 * step) % m else 2
            L = lag * branches
            rank = lag * (2 * m - gcd(m, 2 * step))
            R = w.echoes(loc, L + 1, h)
            assert obs.infer(R) == (L, rank)
            y = w.trace(
                np.random.default_rng(130 * b + h).normal(size=(2, 2, w.n)), loc, 2 * lag + 4, h
            )
            err = (
                y[2 * lag :]
                + y[: -2 * lag]
                - np.roll(y[lag:-lag], step, axis=1)
                - np.roll(y[lag:-lag], -step, axis=1)
            )
            assert np.max(abs(err)) < 1.0e-12
            if step % m:
                first, G = obs.graph(R)
                assert first == lag and len(obs.components(G)) == gcd(m, step)
            else:
                assert np.max(abs(R * (1 - np.eye(m)))) == 0.0
            stats.append([b, h, m, lag, step, gcd(m, step), L, rank, 4 * w.n - rank])
    out("clocks", "spacing stride ports lag step components memory rank invisible", stats)


def twins(out):
    """Opposite initial states of the same energy, plus a permanently dark one."""
    w = World()
    z = np.zeros((2, 2, 36))
    z[0, :, -2] = 0.5
    z[1, :, 2] = -0.5
    y = w.trace(z, ports(), 36)
    assert np.max(abs(y[:5])) == 0.0 and np.max(abs(y[5])) == 0.5
    assert (z * z).sum() == 1.0
    dark = np.zeros_like(z)
    dark[0, 0, 0], dark[0, 1, 0] = 1 / np.sqrt(2), -1 / np.sqrt(2)
    assert not w.trace(dark, ports(), 72).any()
    series = []
    for t, v in enumerate(y):
        on_sites = np.sum(z[..., ports()] ** 2)
        series.append([t, np.sum(z * z), on_sites, np.sum(v * v), np.linalg.norm(2 * v), *v])
        z = w.tick(z)
    out(
        "twins",
        "tick total at_ports observed_norm2 separation " + " ".join("ABCDEFGHIJKL"),
        series,
    )


def projected_memory(out):
    """Direct elimination with Q=I-C^T C for an arbitrary orthogonal update.

    This convolution covers probes alone. Finite history predictors can be
    shorter because the emitted records also obey additional identities.
    """
    table = []
    for name, w, loc, h in jobs():
        U = np.linalg.matrix_power(w.dense(), h)
        C = w.strike(loc, np.eye(len(loc))).reshape(len(loc), -1)
        Q = np.eye(U.shape[0]) - C.T @ C
        A = C @ U @ C.T
        R = w.echoes(loc, 28, h)
        assert np.max(abs(A - R[1])) < 1.0e-12
        step = Q @ U
        sent = step @ C.T
        hidden = step @ Q
        kernels = []
        for k in range(1, 28):
            kernel = C @ U @ sent
            kernels.append(kernel)
            echo = A @ R[k] + sum(u @ R[k - 1 - i] for i, u in enumerate(kernels))
            err = np.max(abs(echo - R[k + 1]))
            assert err < 1.0e-11
            table.append([name, k + 1, np.linalg.norm(kernel) / np.sqrt(len(loc)), err])
            sent = hidden @ sent
    out("kernels", "record lag rms max_error", table)


def produce(folder, out):
    summary(folder, out)
    spacing(out)
    twins(out)
    projected_memory(out)
    rounding(out)


def rounding(out):
    """Capped-covariance inverse when a calibration log has rounded entries.

    For p decimals a rounded Lm-square Gram block is displaced by at most
    Lm 10^(-p)/2 in operator norm. Discard eigenvalues at twice that scale.
    This is a practical regulariser, not an optimum or a bound on rollout.
    """
    tag, w, loc, h = list(jobs())[4]
    assert tag == "copper"
    R = w.echoes(loc, 16, h)
    m = len(loc)
    new = np.random.default_rng(2494).normal(size=(48, 2, 2, w.n))
    Z = np.concatenate((new, np.eye(4 * w.n).reshape(-1, 2, 2, w.n)))
    truth = w.trace(Z, loc, 111, h)
    tab = []
    for digits in (0, 14, 12, 10, 8, 6, 4):
        rounded = R.round(digits) if digits else R
        for k in (4, 6, 8, 12, 16):
            tol = max(1.0e-10, k * m * 10.0 ** (-digits)) if digits else 1.0e-10
            G = obs.gram(rounded, k)
            eig, V = np.linalg.eigh(G)
            keep = eig > tol
            D = np.hstack(list(rounded[1 : k + 1][::-1]))
            A = ((D @ V[:, keep]) / eig[keep]) @ V[:, keep].T
            history = list(truth[:k])
            rms = []
            worst = 0.0
            for t in range(k, k + 96):
                y = np.concatenate(history[-k:], axis=1) @ A.T
                history.append(y)
                e = y - truth[t]
                rms.append(np.linalg.norm(e[48:]) / np.sqrt(m))
                worst = max(worst, np.max(abs(e[:48])))
            tab.append(
                [
                    digits,
                    k,
                    tol,
                    keep.sum(),
                    eig[keep].min(),
                    rms[0],
                    max(rms),
                    np.mean(np.square(rms)) ** 0.5,
                    worst,
                ]
            )
    out(
        "rounding",
        "decimals frames threshold rank smallest_kept one_rms "
        "peak_rms rollout_rms largest_sample",
        tab,
    )
