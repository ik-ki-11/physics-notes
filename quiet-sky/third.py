"""Third moments of a passive series with iid skew innovations.

The exact witness uses only two population summaries. Each finite sample
in the numerical challenge is a single continuous stream. The two maps
in each pair are given to that observer, but neither skew nor forcing
realisation is provided to it.
"""
from fractions import Fraction as Q
import numpy as np
from store import TAB, read, emit
from certificate import trajectory, sensor, evolution
import listener as obs
from third_reader import templates, measure, identify, Screen

R = 0.97
TURN = 2 * np.arctan(0.1)


def pairs(out):
    rows = read(out, "families")
    labels = {}
    for rec in rows:
        if rec["bath_size"] == "2":
            labels.setdefault(rec["bath_class"], []).append(rec["pairing"])
    assert len(labels) == 18 and all(len(x) == 2 for x in labels.values())
    return list(labels.values())


def exact(code, J=224):
    """True interval for a ratio in which common unknown skewness cancels.

    In the numerator use ports (0,2,2) and offsets (0,3,15). In the
    denominator sum three single-port cubic moments. Drop the common
    factor kappa_3*(1-r^2)^(3/2) before bounding infinite tails.
    """
    p = tuple(map(int, code))
    O = trajectory(evolution(p), sensor(), J + 15)
    L = [[int(v) for v in r] for r in O.tolist()]
    r = Q(97, 100)
    q = r / 101

    def product(k):
        return sum(
            a * b * c for a, b, c in zip(L[3 * k], L[3 * (k + 3) + 2], L[3 * (k + 15) + 2])
        )

    def cubes(k):
        return sum(v**3 for row in L[3 * k : 3 * k + 3] for v in row)

    def total(f, delay):
        # Homogeneous Horner evaluation in the integers.
        m, n = q.numerator**3, q.denominator**3
        a, b = 0, 1
        for j in reversed(range(J)):
            a, b = m * a + b * f(j), b * n
        return Q(a, b // n) * q**delay / 8

    num = total(product, 18)
    den = total(cubes, 0)
    tail = r ** (3 * J) / (1 - r**3)
    # Each exact, physical sensor row in C U^j has Euclidean norm 1.
    # Hence every triple contraction has absolute value at most 1.
    assert den > 3 * tail
    bounds = [
        (num + i * tail * r**18) / (den + j * 3 * tail) for i in (-1, 1) for j in (-1, 1)
    ]
    return min(bounds), max(bounds), num, den


def certify(out=TAB):
    rows = []
    for a, b in pairs(out):
        lo, hi, x, y = exact(a)
        u, v, z, w = exact(b)
        sep = max(u - hi, lo - v)
        assert sep > Q(22, 10000)
        assert max(hi - lo, v - u) < Q(1, 10**7)
        rows.append([a, b, *map(float, (lo, hi, u, v, sep, x, y, z, w))])
    emit(
        out,
        "skew_witness",
        "A B lo_A hi_A lo_B hi_B separation num_A den_A num_B den_B",
        rows,
    )
    print("Certified gap", min(row[6] for row in rows))


def streams(p, n, prob, seed):
    """Simulate in parallel for speed. No observations are shared between trials."""
    rng = np.random.default_rng(seed)
    U = obs.dynamics(p, TURN)
    burn = 832
    s = np.zeros((len(p), 36, 1))
    y = np.empty((n, len(p), 3))
    C = obs.sensors()
    for j in range(-burn, n):
        if prob:
            xi = ((rng.random(s.shape) < prob) - prob) / np.sqrt(prob * (1 - prob))
        else:
            xi = rng.normal(size=s.shape)
        s = R * (U @ s) + (1 - R**2) ** 0.5 * xi
        if j >= 0:
            y[j] = (C @ s)[:, :, 0] + 0.08 * rng.normal(size=(len(p), 3))
    return y.transpose(1, 0, 2)


def simulate(out=TAB):
    names = pairs(out)
    p = np.array([list(map(int, k)) for pair in names for k in pair])
    W = templates(p, TURN, R)
    for i, rec in enumerate(read(out, "skew_witness")):
        for j, h in enumerate(("A", "B")):
            A = W[2 * i + j]
            ratio = A[0, 5, 17] / sum(A[k, k, k] for k in range(3))
            assert float(rec["lo_" + h]) < ratio < float(rec["hi_" + h])
    W = W.reshape(18, 2, -1)
    wn = np.linalg.norm(W, axis=2)
    results = []
    summary = []
    screen = Screen()
    blind = []
    scores = []
    for case, prob in enumerate((0.0, 0.01, 0.001)):
        rec = streams(p, 65536, prob, 181926 + case)
        for n in (1024, 4096, 16384, 65536):
            correct = 0
            in_ties = 0
            right = 0
            tied = 0
            angles = []
            ret = []
            for j, yy in enumerate(rec):
                code, options, theta, rho, loss, skew = identify(yy[:n], screen)
                truth = obs.label(p[j])
                in_ties += int(truth in options)
                right += int(truth == code)
                tied += int(len(options) > 1)
                angles.append(abs(np.rad2deg(theta - TURN)))
                ret.append(abs(rho - R))
                blind.append(
                    [
                        prob,
                        n,
                        truth,
                        " ".join(options),
                        code,
                        int(truth in options),
                        int(truth == code),
                        np.rad2deg(theta),
                        rho,
                        loss,
                        skew if skew is not None else "",
                    ]
                )
                q = measure(yy[:n]).ravel()
                # Fit any real third cumulant (including either sign)
                i = j // 2
                proj = W[i] @ q / wn[i]
                ans = int(np.argmax(abs(proj)))
                estimate = proj[ans] / wn[i, ans]
                correct += int(ans == j % 2)
                results.append(
                    [
                        prob,
                        n,
                        *names[i],
                        names[i][j % 2],
                        names[i][ans],
                        int(ans == j % 2),
                        estimate,
                        *proj,
                    ]
                )
            summary.append([prob, n, 36, correct])
            scores.append(
                [prob, n, 36, in_ties, tied, right, np.median(angles), np.median(ret)]
            )
            print("skew", prob, n, correct, "blind", in_ties, right, flush=True)
        del rec
    emit(
        out,
        "skew_trials",
        "p frames first second truth selected right fitted_skew projection1 projection2",
        results,
    )
    emit(out, "skew_score", "p frames trials correct", summary)
    emit(
        out,
        "blind_trials",
        "p frames truth options selected right_class right degrees retention loss fitted_skew",
        blind,
    )
    emit(
        out,
        "blind_score",
        "p frames trials right_class tied right median_angle_error median_retention_error",
        scores,
    )


def produce(out=TAB):
    certify(out)
    simulate(out)


if __name__ == "__main__":
    produce()
