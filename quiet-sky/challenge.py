"""Fresh, end-to-end test on every one of the 720 maps with two ports.

One random record per matching. No map, turn, retention, innovation
probability or grouping is supplied to the blind observer. The scalar
ratio comparison receives the exact calibrated catalogue as an advantage.
"""
from concurrent.futures import ProcessPoolExecutor
import gzip
import numpy as np
from store import RAW, TAB, emit, read
from third import streams, TURN, R
from two_ports import empirical
from third_reader import identify, Screen
import listener

SIZE = 24
WIDTHS = (4096, 65536)
EXAMPLE = "012348675"
model = None


def batch(job):
    global model
    i, ref, labels = job
    if model is None:
        model = Screen(ports=2)
    ids = slice(SIZE * i, SIZE * (i + 1))
    p = model.P[ids]
    y = streams(p, max(WIDTHS), 0.01, 791314 + i)[:, :, :2].copy()
    records = []
    example = None
    for v, stream in zip(p, y):
        truth = listener.label(v)
        if truth == EXAMPLE:
            example = stream.copy()
        for n in WIDTHS:
            history = stream[:n]
            code, ties, theta, rho, loss, skew = identify(history, model)
            value = empirical(history)
            closest = labels[np.argmin(abs(ref - value))]
            records.append(
                [
                    truth,
                    n,
                    " ".join(ties),
                    code,
                    int(truth in ties),
                    int(code == truth),
                    np.rad2deg(theta),
                    rho,
                    loss,
                    skew if skew is not None else "",
                    value,
                    closest,
                    int(closest == truth),
                    ref[labels.index(truth)],
                ]
            )
    return records, example


def write_example(folder, example):
    raw = (
        "tick,P0,P1\n"
        + "".join(f"{i},{x:.17g},{y:.17g}\n" for i, (x, y) in enumerate(example))
    ).encode("ascii")
    with (folder / "only_two.csv.gz").open("wb") as dest:
        with gzip.GzipFile(filename="", mode="wb", fileobj=dest, mtime=0) as g:
            g.write(raw)


def produce(folder=RAW, out=TAB, workers=3):
    lookup = read(out, "two_ports")
    labels = [w["pairing"] for w in lookup]
    ref = np.array([(float(w["lower"]) + float(w["upper"])) / 2 for w in lookup])
    jobs = [(k, ref, labels) for k in range(720 // SIZE)]
    records = []
    assert len(jobs) * SIZE == 720
    with ProcessPoolExecutor(max_workers=workers) as pool:
        for i, (result, example) in enumerate(pool.map(batch, jobs), 1):
            if example is not None:
                write_example(folder, example)
            records.extend(result)
            if i % 5 == 0:
                print("Two ports", i, "of", len(jobs), flush=True)
    report = []
    for n in WIDTHS:
        z = [r for r in records if r[1] == n]
        assert len(z) == 720 and len(set(r[0] for r in z)) == 720
        angle = np.array([abs(r[6] - np.rad2deg(TURN)) for r in z])
        damp = np.array([abs(r[7] - R) for r in z])
        err = np.array([abs(r[10] - r[-1]) for r in z])
        group = [r for r in z if " " in r[2]]
        report.append(
            [
                n,
                len(z),
                sum(r[4] for r in z),
                len(group),
                sum(r[5] for r in group),
                sum(r[5] for r in z),
                sum(r[12] for r in z),
                np.median(err),
                np.median(angle),
                np.median(damp),
                np.quantile(angle, 0.90),
                np.quantile(damp, 0.90),
            ]
        )
        print("End-to-end result", report[-1], flush=True)
    emit(
        out,
        "two_trials",
        "truth frames options selected right_class right degrees retention loss fitted_skew "
        "ratio nearest nearest_right reference",
        records,
    )
    emit(
        out,
        "two_score",
        "frames trials right_class tied right_if_tied right nearest_right median_ratio_error "
        "median_angle_error median_retention_error p90_angle_error p90_retention_error",
        report,
    )


if __name__ == "__main__":
    produce()
