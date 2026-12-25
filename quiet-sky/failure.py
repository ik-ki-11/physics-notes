"""Diagnose the long-prefix error after the two-port challenge, without
changing its score. Follow the same stream past the original endpoint.
"""
import numpy as np
from challenge import streams, SIZE
from rain import Screen, moments, gamma
from store import TAB, emit, read
import listener


def produce(out=TAB):
    p = listener.pairings()
    names = [listener.label(u) for u in p]
    misses = [
        r for r in read(out, "two_trials") if r["frames"] == "65536" and r["right"] == "0"
    ]
    assert len(misses) == 1
    ref = misses[0]
    correct = names.index(ref["truth"])
    wrong = names.index(ref["selected"])
    block, idx = divmod(correct, SIZE)
    y = streams(p[block * SIZE : (block + 1) * SIZE], 131072, 0.01, 791314 + block)[
        idx, :, :2
    ]
    summary = []
    diagnosis = []
    for lag in (18, 36):
        model = Screen(n=lag, ports=2)
        for n in [4096, 16384, 32768, 65536, 98304, 131072]:
            # In the original 65,536-frame experiment here, allow all 720
            # maps to refine continuously, including the discarded ones.
            width = 720 if n == 65536 else 40
            rows, grid = model.estimate(y[:n], leading=width)
            best = rows[0]
            for j in (correct, wrong):
                rank = next((k for k, row in enumerate(rows, 1) if row[1] == j), None)
                rg = int(1 + np.sum(grid < grid[j]))
                a = rows[rank - 1] if rank is not None else None
                summary.append(
                    [
                        n,
                        lag,
                        width,
                        names[j],
                        int(j == correct),
                        rg,
                        rank or "",
                        a[0] if a else "",
                        names[best[1]],
                        best[0],
                    ]
                )
            if n == 65536 and lag == 18:
                assert best[1] == wrong and abs(best[0] - float(ref["loss"])) < 1.0e-8
                test = moments(y[65536:], end=36)
                for row in rows[:5]:
                    loss, j, t, r, _ = row
                    model_test = gamma(p[j], t, r, 36)[0, 1:, :2, :2]
                    diff = test - model_test
                    diagnosis.append(
                        [
                            names[j],
                            loss,
                            np.rad2deg(t),
                            r,
                            np.square(diff[:18]).sum(),
                            np.square(diff[18:]).sum(),
                        ]
                    )
    emit(
        out,
        "mistake",
        "frames lags refined candidate truth grid_rank fit_rank loss winner best_loss",
        summary,
    )
    emit(
        out,
        "mistake_test",
        "pairing original_loss degrees retention next_lag1_18 next_lag19_36",
        diagnosis,
    )


if __name__ == "__main__":
    produce()
