"""A triangle-shape check using BOSS bispectrum monopoles.

Do not combine these scores with the other BOSS analysis: the galaxies
overlap. Training and evaluating a mock-direction contrast on disjoint
halves of the simulations avoids calibrating that direction on its own
noise. The null concerns a mean, with covariance estimated from Patchy.
"""
from store import RAW, TAB, emit
from tri_input import TAGS
import numpy as np
from scipy.linalg import solve_triangular


def design(k, case):
    # Columns are bins in side length, with multiplicity for isosceles
    # and equilateral triangles. Constant power is already in their span.
    ids = np.unique(k)
    side = (k[:, :, None] == ids[None, None, :]).astype(float)
    if case == "common":
        return side.sum(axis=1)
    if case == "ordered":
        return side.reshape(len(k), -1)
    if case == "constant":
        return np.ones((len(k), 1))
    raise ValueError(case)


def project(D, t, C):
    root = np.linalg.cholesky(C)

    def whiten(v):
        return solve_triangular(root, v, lower=True)

    A = whiten(D)
    x = whiten(t)
    nuisance, _, rank, _ = np.linalg.lstsq(A, x, rcond=1.0e-10)
    e = x - A @ nuisance
    w = solve_triangular(root.T, e, lower=False) / (e @ e)
    assert np.max(abs(D.T @ w)) < 1.0e-9 and abs(w @ t - 1) < 1.0e-9
    return w, rank, e @ e


def produce(out=TAB):
    rows = []
    weights = []
    joined = []
    with np.load(RAW / "triangles.npz", allow_pickle=False) as f:
        k = f["k"]
        for half in (0, 1):
            for case in ("common", "ordered", "constant"):
                D = design(k, case)
                amps = []
                variances = []
                expected = []
                for tag in TAGS:

                    def get(what, i):
                        return f[tag + "_" + what + str(i)]

                    t = get("mean", half)
                    C = get("cov", half)
                    w, rank, ss = project(D, t, C)
                    B = f[tag + "_observed"]
                    C2 = get("cov", 1 - half)
                    amp = w @ B
                    ref = w @ get("mean", 1 - half)
                    var = w @ C2 @ w
                    assert var > 0
                    amps.append(amp)
                    variances.append(var)
                    expected.append(ref)
                    rows.append(
                        [
                            half,
                            case,
                            tag,
                            rank,
                            amp,
                            var**0.5,
                            amp / np.sqrt(var),
                            ref,
                            ss**-0.5,
                        ]
                    )
                    weights.extend(
                        [
                            [half, case, tag, *q, b, m, v, v * b]
                            for q, b, m, v in zip(k, B, t, w)
                        ]
                    )
                # Illustrative inverse-variance combination, ignoring overlap
                # between redshift slices and correlations between caps.
                wt = 1 / np.array(variances)
                a = wt @ amps / wt.sum()
                s = wt.sum() ** -0.5
                joined.append(
                    [
                        half,
                        case,
                        a,
                        s,
                        a / s,
                        wt @ expected / wt.sum(),
                        np.sum(wt * (amps - a) ** 2),
                    ]
                )
    emit(
        out,
        "tri_score",
        "training null tag rank data sd standardized other_mean train_sd",
        rows,
    )
    emit(
        out, "tri_weights", "training null tag k1 k2 k3 data mock_mean weight term", weights
    )
    emit(
        out,
        "tri_combined",
        "training null amplitude sd standardized other_mean scatter",
        joined,
    )


if __name__ == "__main__":
    produce()
