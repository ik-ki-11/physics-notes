"""Exact low-order summaries and persistence of the 18 covariance ties."""
from flint import fmpz_mat
from itertools import combinations
import numpy as np
from certificate import trajectory, evolution, all_p, lab, sensor
from joint12 import numerator
from store import TAB, emit, read


def control(code, u, ports=3):
    T = numerator(tuple(map(int, code)), u)
    A = fmpz_mat([row[:18] for row in T.tolist()[:18]])
    C = sensor()
    H = (trajectory(T, C, 18) * C.transpose()).tolist()
    return A.charpoly(), tuple(
        int(v) for i, row in enumerate(H) if i % 3 < ports for v in row[:ports]
    )


def produce(out=TAB):
    C = sensor()
    labels = []
    values = []
    for p in all_p():
        labels.append(lab(p))
        H = trajectory(evolution(p), C, 19) * C.transpose()
        values.append(tuple(map(int, H.entries())))
    class_counts = [len({h[: 9 * (k + 1)] for h in values}) for k in range(19)]
    small = [
        tuple(v for i, v in enumerate(h) if i % 3 < 2 and (i // 3) % 3 < 2) for h in values
    ]
    two_counts = [len({h[: 4 * (k + 1)] for h in small}) for k in range(19)]
    assert two_counts[-1] == two_counts[-2] == 700
    two_groups = {}
    for code, row in zip(labels, small):
        two_groups.setdefault(row, []).append(code)
    assert max(map(len, two_groups.values())) == 2
    ties = [group for group in two_groups.values() if len(group) == 2]
    assert len(ties) == 20
    emit(out, "two_ties", "first second", ties)
    assert class_counts[:7] == [1, 1, 229, 672, 693, 699, 702]
    emit(
        out,
        "lag_counts",
        "max_lag classes two_ports",
        zip(range(19), class_counts, two_counts),
    )

    # Are one or two *individual entries* among lags 1-18 enough?
    # Encode indistinguishable unordered pairs of classes as bit sets.
    Y = sorted(set(values))
    assert len(Y) == 702
    i, j = np.triu_indices(len(Y), 1)
    masks = []
    singles = []
    for k in range(9, 19 * 9):
        a = [z[k] for z in Y]
        ids = {v: i for i, v in enumerate(sorted(set(a)))}
        x = np.array([ids[w] for w in a])
        masks.append(int.from_bytes(np.packbits(x[i] == x[j]).tobytes(), "little"))
        singles.append(len(ids))
    # A nonempty intersection means that some class pair still collides.
    assert max(singles) == 667
    assert all(a & b for a, b in combinations(masks, 2))
    # One explicit triple of entries, with a common later port.
    ids = [6 * 9, 6 * 9 + 1, 7 * 9 + 2]
    selected = [tuple(h[k] for k in ids) for h in values]
    assert len(set(selected)) == 702
    emit(
        out,
        "three_lags",
        "pairing lag6_00 lag6_01 lag7_02",
        [[p, *r] for p, r in zip(labels, selected)],
    )

    # For the exceptional pairs prove equality for every turn: the
    # numerator matrix has degree 2, so the coefficients of the 18x18
    # characteristic polynomial have degree <=36. The first 18 kernels
    # have degree <=34. Compare at 37 distinct integer points.
    known = read(out, "skew_witness")
    for row in known:
        for u in range(-18, 19):
            assert control(row["A"], u) == control(row["B"], u)
    for a, b in ties:
        if not any(a == x["A"] and b == x["B"] for x in known):
            for u in range(-18, 19):
                assert control(a, u, 2) == control(b, u, 2)
    print("All one/two-entry choices through lag 18 fail. Three suffice for 702.")
    print("18 two-point ties persist for all angles.")


if __name__ == "__main__":
    produce()
