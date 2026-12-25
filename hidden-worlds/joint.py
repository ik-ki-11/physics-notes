"""A held-out intervention. Ground truth is used only by the examiner."""
from math import cos, sin, pi
import json
import numpy as np
import audit
from world import SECRET, ports, THETA, World
import weaving
import joint_reader as blind
from switch_reader import recover


def exam(pairing, theta, steps):
    """A direct 144 x 144 map on physical cells, no relabelling in time."""
    inv = np.argsort(pairing)
    W = np.zeros((144, 144))
    c, s = cos(theta), sin(theta)
    for i, x in enumerate(pairing):
        for d, k in enumerate((1, -1)):
            j = 4 * i + 2 * d
            W[4 * ((i + k) % 36) + 2 * d, j : j + 2] = c, -s
            W[4 * inv[(x + k) % 36] + 2 * d + 1, j : j + 2] = s, c
    C = audit.detector(ports())
    z = C.T
    rows = [C @ z]
    for t in range(steps):
        z = W @ z
        rows.append(C @ z)
    return np.array(rows)


def mixed_input(pairing, folder, random):
    """In the lab's alphabetical order. Supply no coordinates or hidden state."""
    b, h = 3, 2
    ops = weaving.probes(pairing, b, h)
    x, y = (a[:, SECRET, :, :][:, :, :, SECRET] for a in ops)
    firing = "AI"
    weights = np.array([int(chr(j + 65) in firing) for j in range(12)])
    v = World().strike(ports(), weights)
    extra = World().trace(v, ports(), 3)[-1]

    def noisy(a):
        return (a + 0.124 * random.choice([-1.0, 1.0], size=a.shape)).tolist()

    obj = dict(
        spacing=b,
        stride=h,
        launch=list(firing),
        extra_tick=3,
        receivers=list("BD"),
        extra=noisy(extra[[1, 3]]),
        exchange=noisy(x),
        turn=noisy(y),
    )
    (folder / "joint.json").write_text(
        json.dumps(obj, separators=(",", ":")) + chr(10), encoding="utf-8"
    )


def vary_controls(out):
    # One switch of any fixed real 2x2 orthogonal type per run.
    # Rotations see an antisymmetric combination. Reflections see a sum.
    j = np.arange(36)
    p = j.copy()
    p[[1, 2]] = 2, 1
    q = j.copy()
    q[[1, 2, 4]] = 2, 4, 1
    inv = np.argsort(q)
    rows = []

    def single(p, h, t, u, M):
        # Both diagonal no-conversion channels have the same record.
        free = World().echoes(range(0, 36, 3), (t + u) * h)[-1].T
        a, b = weaving.probes(p, 3, h)
        ab = (a + b)[t - 1, :, u - 1, :] / 2
        ba = (a - b)[t - 1, :, u - 1, :] / 2
        return 0.5 * np.trace(M) * free + M[1, 0] * ab + M[0, 1] * ba

    for h in (1, 2):
        for label, X, Y, kind in [("rotation", j, p, 1), ("reflection", q, inv, -1)]:
            for alpha in (0.0, 0.25, pi / 4, pi / 2, 2.31):
                c, s = cos(alpha), sin(alpha)
                M = np.array([[c, -kind * s], [s, kind * c]])
                gap = max(
                    np.max(abs(single(X, h, 1, w, M) - single(Y, h, 1, w, M)))
                    for w in range(1, 6)
                )
                assert gap < 1.0e-14
                full = np.max(abs(np.array(weaving.probes(X, 3, h)) - weaving.probes(Y, 3, h)))
                assert full > 0
                rows.append([h, label, alpha, gap, full])
    out("one_switch", "stride type angle single_gap both_gap", rows)


def joint(folder, out):
    rng = np.random.default_rng(7896)
    truth = weaving.wiring(3, 12, "random", rng)
    mixed_input(truth, folder, rng)
    order_code, order, pairing = blind.solve(folder)
    # The lexicographic orientation in the listener is opposite to ours.
    assert np.array_equal(np.array(SECRET)[order], (-np.arange(12)) % 12)
    assert np.array_equal(pairing, (-truth[-np.arange(36)]) % 36)
    rows = []
    truths = exam(truth, THETA, 72)
    assert (
        np.max(abs(exam(truth, 0.0, 32)[::2] - blind.read(folder / "plum.json")[1])) < 1.0e-14
    )
    test = blind.predict(order, pairing, THETA)
    assert np.max(abs(truths - test)) < 2.0e-13
    cases = []
    for code, seq, perm, ok in blind.candidates(folder):
        if perm is None:
            gap = ""
        else:
            pred = blind.predict(seq, perm, THETA)
            gap = np.max(abs(pred - truths))
            cases.append(pred)
        rows.append([code, int(ok), int(perm is not None), int(code == order_code), gap])
    out("joint_choices", "order odd_ok even_controls_ok true_order forecast_gap", rows)
    assert len(cases) == 6
    design(rows, out)
    gauge(truth, truths, out)
    # Predict all unit-tap movies at 5 degrees. We also show the envelope
    # over alignments consistent with all controls if the odd frame is hidden.
    fits = np.array(cases)
    tab = []
    for t in range(73):
        for i in range(12):
            tab.append(
                [
                    t,
                    chr(65 + i),
                    truths[t, i, 0],
                    test[t, i, 0],
                    fits[:, t, i, 0].min(),
                    fits[:, t, i, 0].max(),
                    np.max(abs(test[t, i] - truths[t, i])),
                ]
            )
    out(
        "forecast",
        "tick receiver actual_A predicted_A min_no_odd max_no_odd " "max_over_sources",
        tab,
    )
    out("joint_pairing", "slot_A slot_B", list(enumerate(pairing)))
    print(
        "even-compatible:",
        len(cases),
        "/12. after odd frame:",
        order_code,
        "max absolute forecast error:",
        np.max(abs(test - truths)),
    )


def other_rates(out):
    rng = np.random.default_rng(266)
    table = []
    from math import gcd

    for b, m in [(3, 12), (3, 5), (4, 7), (5, 10), (7, 17)]:
        for h in (1, 2, 3, 4, 5, 7, 10):
            if gcd(b, h) != 1 or 2 * h % m == 0:
                continue
            for _ in range(25):
                p = weaving.wiring(b, m, "shuffled", rng)
                X, Y = weaving.probes(p, b, h)
                for v in (X, Y):
                    v += 0.124 * rng.choice([-1.0, 1.0], size=v.shape)
                assert np.array_equal(recover(X, Y, b, h), p)
            table.append([b, m, h, 25])
    out("other_rates", "spacing ports stride successes", table)


def produce(folder, out):
    joint(folder, out)
    vary_controls(out)
    other_rates(out)


def design(rows, out):
    """Exhaust the 64 x 64 one-shot menu before and after the controls."""
    from itertools import combinations
    from collections import Counter

    tab = []
    codes = []
    for known in (False, True):
        allowed = [code for code, _, controlled, _, _ in rows if controlled or not known]

        def response(order, s, r):
            return tuple(sum(order[(order.index(x) + d) % 12] in s for d in (-1, 1)) for x in r)

        def menus(a):
            return [s for k in range(7) for s in combinations(a, k)]

        n = Counter()
        best = Counter()
        for s in menus("AILJHK"):
            for r in menus("BCFGDE"):
                W = [response(order, s, r) for order in allowed]
                a = len(s), len(r)
                best[a] = max(best[a], len(set(W)))
                if len(set(W)) == len(allowed):
                    n[a] += 1
                if known and s == ("A", "I") and r == ("B", "D"):
                    assert len(set(W)) == 6
                    for q, (B, D) in zip(allowed, W):
                        codes.append([q, B / 2, D / 2])
        front = sorted(
            [
                key
                for key in n
                if not any(x <= key[0] and y <= key[1] and (x, y) != key for x, y in n)
            ]
        )
        assert front == ([(1, 4), (2, 2)] if known else [(3, 4)])
        tab.extend(
            [[len(allowed), *a, k, n[a], int(a in front)] for a, k in sorted(best.items())]
        )
    out("menu", "choices taps receivers best_distinct resolving_plans pareto", tab)
    out("two_numbers", "order B D", codes)


def gauge(pi, truths, out):
    """Rotate only the odd slots in both lanes. Coarse pulses are unchanged."""
    X = np.array(weaving.probes(pi, 3, 2))
    # Put the source and receiver axes in the original lab order.
    Z = X[:, :, SECRET, :, :][:, :, :, :, SECRET]
    rows = []
    for shift in range(6):
        g = np.arange(36)
        g[1::2] = (g[1::2] + 6 * shift) % 36
        alt = g[pi[np.argsort(g)]]
        order = g[ports()] // 3
        obs = np.array(weaving.probes(alt, 3, 2))[:, :, order, :, :][:, :, :, :, order]
        assert np.array_equal(obs, Z)
        pred = exam(alt, THETA, 72)
        # 'exam' reads the original order, so permute to the transformed order.
        reindex = np.argsort(SECRET)[order]
        pred = pred[:, reindex, :][:, :, reindex]
        gap = np.max(abs(pred - truths))
        if shift:
            assert gap > 0.5
        rows.append([shift, np.max(abs(obs - Z)), gap, pred[3, 5, 0], pred[36, 0, 0]])
    out("relabel", "odd_shifts even_probe_gap forecast_gap F_at_3 A_at_36", rows)
