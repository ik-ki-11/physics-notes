"""Stress-test the fixed two-port observer away from the calibration point.

Each map appears once. Vary both parameters continuously and simulate in
native loop coordinates. The observer works in a different coordinate
system, with the same settings as in the main two-port challenge.
"""
from concurrent.futures import ProcessPoolExecutor
from itertools import permutations, product
import numpy as np
from source import move
from store import emit, TAB
from third_reader import identify, Screen

WIDTHS = (4096, 65536)
BATCH = 20
PER_CELL = 80
WARM = 3072
SEED = 884072
observer = None


def plan():
    labels = []
    for a, b, c, d, e, f in permutations((1, 2, 4, 5, 7, 8)):
        labels.append((0, a, b, 3, c, d, 6, e, f))
    rng = np.random.default_rng(SEED)
    maps = rng.permutation(np.array(labels))
    assert len(maps) == PER_CELL * 9 and PER_CELL % BATCH == 0
    blocks = []
    for cell, (low_d, low_r) in enumerate(product((1, 7, 13), (0.81, 0.87, 0.93))):
        turns = rng.uniform(low_d, low_d + 6, PER_CELL)
        retention = rng.uniform(low_r, low_r + 0.06, PER_CELL)
        for i in range(0, PER_CELL, BATCH):
            j = cell * PER_CELL + i
            blocks.append(
                (
                    cell,
                    low_d,
                    low_r,
                    j // BATCH,
                    maps[j : j + BATCH],
                    turns[i : i + BATCH],
                    retention[i : i + BATCH],
                )
            )
    return blocks


def local_step(p, deg):
    """Basis-vector images from the track-coordinate simulator."""
    angle = np.deg2rad(deg)
    c, s = np.cos(angle), np.sin(angle)
    return np.stack([move(e.reshape(2, 2, 9), p, c, s).ravel() for e in np.eye(36)], axis=1)


def records(maps, deg, r, seed):
    U = np.stack([local_step(p, d) for p, d in zip(maps, deg)])
    assert np.max(np.abs(U @ U.transpose(0, 2, 1) - np.eye(36))) < 1e-13
    # Slots 0 and 3 coincide on both loops in every candidate.
    C = np.tile(np.eye(9)[[0, 3]], (1, 4)) / 2
    n = max(WIDTHS)
    rng = np.random.default_rng(seed)
    z = np.zeros((len(U), 36, 1))
    y = np.empty((n, len(U), 2))
    p = 0.01
    w = np.sqrt((1 - r * r) / (p * (1 - p)))[:, None, None]
    F = U * r[:, None, None]
    for tick in range(-WARM, n):
        z = F @ z + w * ((rng.random(z.shape) < p) - p)
        if tick >= 0:
            y[tick] = (C @ z)[:, :, 0] + 0.08 * rng.normal(size=(len(U), 2))
    return y.transpose(1, 0, 2)


def run(job):
    global observer
    cell, low_d, low_r, block, maps, deg, r = job
    if observer is None:
        observer = Screen(ports=2)
    y = records(maps, deg, r, SEED + 1 + block)
    result = []
    for a, (p, t, s, vals) in enumerate(zip(maps, deg, r, y)):
        truth = "".join(map(str, p))
        for frames in WIDTHS:
            fit, options, angle, retention, loss, _ = identify(vals[:frames], observer)
            result.append(
                [
                    cell,
                    low_d,
                    low_r,
                    block,
                    a,
                    truth,
                    t,
                    s,
                    frames,
                    " ".join(options),
                    fit,
                    int(truth in options),
                    int(fit == truth),
                    np.rad2deg(angle),
                    retention,
                    loss,
                ]
            )
    return result


def produce(out=TAB, workers=3):
    rows = []
    with ProcessPoolExecutor(max_workers=workers) as pool:
        for j, group in enumerate(pool.map(run, plan()), 1):
            rows.extend(group)
            if j % 4 == 0:
                print("Continuously varied cell", j // 4, "of 9", flush=True)
    summary = []
    for length in WIDTHS:
        one = [a for a in rows if a[8] == length]
        assert len(one) == len(set(a[5] for a in one)) == 720
        for c in list(range(9)) + [-1]:
            q = [a for a in one if c < 0 or a[0] == c]
            assert len(q) == (720 if c < 0 else PER_CELL)
            err = np.array([[abs(a[13] - a[6]), abs(a[14] - a[7])] for a in q])
            summary.append(
                [
                    length,
                    c,
                    *(q[0][1:3] if c >= 0 else ["", ""]),
                    len(q),
                    sum(a[11] for a in q),
                    sum(a[12] for a in q),
                    *np.median(err, axis=0),
                    *np.quantile(err, 0.9, axis=0),
                ]
            )
        print("Varied results", summary[-1], flush=True)
    emit(
        out,
        "vary_trials",
        "cell min_deg min_r block offset truth degrees retention frames "
        "options selected right_class right fitted_deg fitted_r loss",
        rows,
    )
    emit(
        out,
        "vary_score",
        "frames cell min_deg min_r trials right_class right "
        "median_deg median_r p90_deg p90_r",
        summary,
    )


if __name__ == "__main__":
    produce()
