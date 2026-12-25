"""Bayes error for the two graph examples with a single random free wave."""
from flint import fmpq_mat
from math import exp, log, comb, factorial
from scipy.integrate import quad
from scipy.special import gammaincc
from certificate import trajectory, sensor, evolution, operator_relations
from lab import paired
from store import emit, TAB


def spectral_ratios():
    # Work in a common 30-coordinate chart on the support, before whitening.
    # Diagonal time scalings are the same for the two matrices.
    H = [trajectory(evolution(tuple(p.tolist())), sensor(), 17) for p in paired()]
    rules = [operator_relations(o) for o in H]
    assert rules[0] == rules[1]
    I = rules[0][0]
    assert max(I) < 36 and len(I) == 30
    A, B = [fmpq_mat([o.tolist()[j] for j in I]) for o in H]
    p = ((A * A.transpose()).inv() * (B * B.transpose())).charpoly()
    roots = []
    for q, mult in p.factor()[1]:
        assert q.degree() == 1
        roots.append((-q[0] / q[1], int(mult)))
    roots.sort()
    assert [(str(w), n) for w, n in roots] == [
        ("10201/14161", 12),
        ("1", 6),
        ("10201/6241", 12),
    ]
    return [float(w) for w, n in roots]


def right_tail(c, d):
    # Pr(X > c + d Y) where X,Y are independent Gamma(6,1).
    total = 0.0
    for i in range(6):
        for j in range(i + 1):
            total += (
                comb(i, j)
                * c ** (i - j)
                * d**j
                * factorial(5 + j)
                / (factorial(5) * factorial(i) * (1 + d) ** (6 + j))
            )
    ans = exp(-c) * total
    check, err = quad(
        lambda t: gammaincc(6, c + d * t) * exp(-t) * t**5 / 120,
        0.0,
        float("inf"),
        epsabs=1e-13,
        epsrel=1e-13,
    )
    assert abs(check - ans) < 2.0e-13 and err < 5.0e-13
    return ans


def risk(out=TAB):
    small, _, large = spectral_ratios()
    cut = 12 * log(small * large)
    assert cut > 0
    rows = []
    for name, ap, am in [("A", 1 - 1 / large, 1 / small - 1), ("B", large - 1, 1 - small)]:
        c, d = cut / (2 * ap), am / ap
        prob = right_tail(c, d)
        rows.append(
            [name, small, large, cut, c, d, prob, prob if name == "A" else 1 - prob]
        )
    error = sum(r[-1] for r in rows) / 2
    emit(
        out,
        "risk",
        "truth lambda_small lambda_large log_det c d choose_B wrong equal_prior_risk",
        [r + [error] for r in rows],
    )
    print("Best error, any noiseless free movie of length >=12:", error)
    return error


if __name__ == "__main__":
    risk()
