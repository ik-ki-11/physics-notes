"""Two tracks with an unknown correspondence between hidden slots.

The switch is a genuinely new experimental capability. It acts at *all*
sites at the same instant. When it is off, even adaptive local experiments
at the anchors cannot learn the correspondence.
"""
from itertools import permutations
from math import factorial
import json
import numpy as np
import listener as obs
import switch_reader


def wiring(b, m, kind, rng=None):
    n = b * m
    j = np.arange(n)
    if kind == "equal":
        return j
    if kind == "shortcut":
        # A slot x co-locates with B slot pi(x); its B neighbour in A
        # coordinates is pi^{-1}(pi(x)+1). Works for b dividing m.
        assert m % b == 0
        return (j * pow(m + 1, -1, n)) % n
    a = j % b != 0
    j[a] = rng.permutation(j[a])
    return j


def adjacency(pi):
    n = len(pi)
    inv = np.argsort(pi)
    return [
        tuple(sorted({(i - 1) % n, (i + 1) % n, int(inv[(j - 1) % n]), int(inv[(j + 1) % n])}))
        for i, j in enumerate(pi)
    ]


def slide(x, t):
    return np.stack(
        [np.roll(x[..., 0, :], t, axis=-1), np.roll(x[..., 1, :], -t, axis=-1)], axis=-2
    )


def probes(pi, b, stride=1):
    """Explicit force, propagation, local transformation and observation.

    Internally the arrays use each lane's own slot coordinates. The permutation
    is used exactly once per movie, when the waves change lanes.
    """
    n = len(pi)
    m = n // b
    inv = np.argsort(pi)
    initial = np.zeros((m, 2, n))
    initial[:, :, ::b] = np.eye(m)[:, None, :] / 2
    swap = []
    turn = []
    for t in range(1, b // 2 + 1):
        # The two lanes have the same pre-switch state in their own coordinates.
        before = slide(initial, t * stride)
        moving_A = before[..., pi]
        moving_B = before[..., inv]
        rows = []
        rot = []
        for u in range(1, 2 * b):
            a = slide(moving_A, u * stride)[..., ::b].sum(-2) / 2
            bpart = slide(moving_B, u * stride)[..., ::b].sum(-2) / 2
            rows.append(a + bpart)
            rot.append(-a + bpart)
        swap.append(np.stack(rows, axis=1))
        turn.append(np.stack(rot, axis=1))
    return np.array(swap), np.array(turn)


def experiment(folder, out):
    rng = np.random.default_rng(79033)
    stats = []
    locations = []
    gallery = []
    fixed = []
    for b, m, nt in [
        (2, 3, 6),
        (3, 3, 720),
        (3, 12, 1000),
        (4, 7, 48),
        (5, 9, 48),
        (6, 12, 24),
    ]:
        n = b * m
        hidden = np.flatnonzero(np.arange(n) % b)
        complete = len(hidden) <= 6
        ok = noisy = 0
        degrees = []
        if complete:
            assert nt == factorial(len(hidden))
            cases = permutations(hidden.tolist())
        else:
            cases = (rng.permutation(hidden) for _ in range(nt))
        for k, p in enumerate(cases):
            pi = np.arange(n)
            pi[hidden] = p
            x, y = probes(pi, b)
            est = switch_reader.recover(x, y, b)
            ok += int(np.array_equal(pi, est))
            # Every reading is moved by 0.124, with signs drawn independently.
            nx, ny = [a + 0.124 * rng.choice([-1.0, 1.0], size=a.shape) for a in (x, y)]
            est = switch_reader.recover(nx, ny, b)
            noisy += int(np.array_equal(pi, est))
            G = adjacency(est)
            degrees.append(np.mean(list(map(len, G))))
            if (b, m) == (3, 12) and k == 0:
                obj = dict(spacing=b, exchange=nx.tolist(), turn=ny.tolist())
                (folder / "switch.json").write_text(
                    json.dumps(obj, separators=(",", ":")) + chr(10), encoding="utf-8"
                )
                assert np.array_equal(switch_reader.load(folder / "switch.json"), pi)
                locations.extend([[j, pi[j], est[j], int(not (j % b))] for j in range(n)])
                fixed = pi.copy()
        assert ok == noisy == nt
        stats.append(
            [
                b,
                m,
                n,
                len(hidden),
                factorial(len(hidden)),
                int(complete),
                nt,
                ok,
                noisy,
                2 * m * (b // 2),
                np.mean(degrees),
            ]
        )
    for label, pi in [
        ("equal", wiring(3, 12, "equal")),
        ("shortcut", wiring(3, 12, "shortcut")),
        ("shuffled", fixed),
    ]:
        G = adjacency(pi)
        for v, nb in enumerate(G):
            for u in nb:
                if u > v:
                    gallery.append(
                        [
                            label,
                            v,
                            u,
                            int((u - v) % 36 in (1, 35)),
                            int((pi[u] - pi[v]) % 36 in (1, 35)),
                        ]
                    )
    out(
        "switch_tests",
        "spacing ports sites hidden permutations exhaustive cases exact "
        "noisy movies mean_degree",
        stats,
    )
    out("pairing", "A B decoded anchor", locations)
    out("gallery", "world i j lane_A lane_B", gallery)


def volumes(out):
    # Sample radius counts from anchor 0, the same sparse port in each wiring.
    rng = np.random.default_rng(9352)
    table = []
    ratios = []
    b, m = 33, 132
    n = b * m
    for key, count in (("equal", 1), ("shortcut", 1), ("shuffled", 128)):
        volume = []
        for k in range(count):
            pi = wiring(b, m, key, rng)
            G = adjacency(pi)
            d = obs.distances(G, 0)
            assert min(d) >= 0
            v = np.bincount(d, minlength=67).cumsum()[:67]
            volume.append(v)
            ratios.append(
                [
                    key,
                    k,
                    max(d),
                    np.mean(d),
                    sum(map(len, G)) // 2,
                    *v[[1, 2, 4, 8, 16, 32, 64]],
                ]
            )
        sample = np.array(volume)
        for r, V in enumerate(sample.T):
            if key == "shortcut":
                assert V[0] == (1 + 2 * r * (r + 1) if r < b else min(n, b * (2 * r + 1)))
            table.append([key, r, V.min(), np.median(V), V.max(), V.mean()])
    out("balls", "world radius low median high mean", table)
    out(
        "random_maps",
        "world index eccentricity mean_distance count_edges "
        "vol1 vol2 vol4 vol8 vol16 vol32 vol64",
        ratios,
    )


def produce(folder, out):
    experiment(folder, out)
    volumes(out)
    limits(out)


def limits(out):
    # Two maps for which the l-infinity distance between the complete
    # controlled records is exactly one quarter. Midpoints then cost 1/8.
    p, q = np.arange(36), np.arange(36)
    p[[1, 2, 7, 8]] = [7, 8, 1, 2]
    q[[1, 2, 7, 8]] = [8, 7, 1, 2]
    r = np.argsort(q)
    differences = []
    for h in (1, 2):
        seq = [np.stack(probes(v, 3, h)) for v in (p, q, r)]
        assert np.max(abs(seq[0] - seq[1])) == 0.25
        assert np.array_equal(seq[1][0], seq[2][0]) and np.array_equal(seq[1][1], -seq[2][1])
        assert not np.array_equal(q, r)
        assert np.max(abs(seq[1][1])) > 0
        for a, t, i, u, j in np.argwhere(seq[0] != seq[1]):
            x, y = seq[0][a, t, i, u, j], seq[1][a, t, i, u, j]
            differences.append(
                [h, ["exchange", "turn"][a], i, t + 1, u + 1, j, x, y, (x + y) / 2]
            )
    out(
        "switch_limit",
        "stride control source before after receiver first second midpoint",
        differences,
    )
