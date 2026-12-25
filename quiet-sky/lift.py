"""Read third products as squared Euclidean distances between data columns."""
import numpy as np
from store import emit, RAW, TAB
from two_ports import empirical


def produce(folder=RAW, out=TAB):
    raw = np.loadtxt(folder / "only_two.csv.gz", delimiter=",", skiprows=1)
    assert np.array_equal(raw[:, 0], np.arange(65536))
    details = []
    for L in [1024, 4096, 16384, 65536]:
        x = raw[:L, 1]
        y = raw[:L, 2]
        a = x[:-3]
        first = (a * a, y[1:-2])
        second = (a, x[3:] * y[3:])
        denom = (a * a, a)

        def distance(u, v):
            return np.mean((u - v) ** 2) ** 0.5

        values = []
        for label, (u, v) in zip(
            ("first", "second", "denominator"), (first, second, denom)
        ):
            r, s, d = distance(u, 0.0), distance(v, 0.0), distance(u, v)
            dot = (r * r + s * s - d * d) / 2
            assert abs(dot - np.mean(u * v)) < 2.0e-14
            details.append([L, label, r, s, d, dot, np.mean(u * v)])
            values.append(dot)
        ratio = (values[0] - values[1]) / values[2]
        assert abs(ratio - empirical(raw[:L, 1:])) < 1.0e-12
    emit(out, "lift", "frames term norm_u norm_v distance reconstructed direct", details)


if __name__ == "__main__":
    produce()
