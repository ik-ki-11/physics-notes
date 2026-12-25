"""Independent reader's checks, Python standard library only.

Run with python -S quick.py from any directory. This is a short audit of
individual claims. The full exhaustive certificates use python-flint.
"""
from pathlib import Path
import csv, math, gzip

HERE = Path(__file__).resolve().parent


def read(name, kind="tables"):
    with (HERE / kind / (name + ".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def exact_and_future():
    def load(name):
        return [[float(r["P" + str(i)]) for i in range(3)] for r in read(name, "inputs")]

    y = load("first")
    for j, r in enumerate(read("counts", "inputs")):
        for c in range(3):
            assert abs(y[j][c] - int(r["P" + str(c)]) / (200 * 101**11)) < 3.0e-14
    # Solve for the nine independent recurrence coefficients without an
    # eigenvalue solver. On the unit circle the reciprocal polynomial
    # reduces to a real trigonometric polynomial.
    A = []
    for t in range(3):
        for i in range(3):
            A.append(
                [y[t + k][i] + y[t + 18 - k][i] for k in range(1, 9)]
                + [y[t + 9][i], -y[t + 18][i] - y[t][i]]
            )
    for k in range(9):
        pivot = max(range(k, 9), key=lambda i: abs(A[i][k]))
        A[pivot], A[k] = A[k], A[pivot]
        assert abs(A[k][k]) > 1.0e-9
        A[k] = [v / A[k][k] for v in A[k]]
        for i in range(9):
            if i != k:
                A[i] = [v - A[i][k] * w for v, w in zip(A[i], A[k])]
    h = [1.0] + [row[-1] for row in A]

    def g(w):
        return h[9] + 2 * sum(h[j] * math.cos((9 - j) * w) for j in range(9))

    lo, hi = 0.0, math.pi / 9
    assert g(lo) * g(hi) < 0
    for _ in range(62):
        mid = (lo + hi) / 2
        if g(lo) * g(mid) <= 0:
            hi = mid
        else:
            lo = mid
    assert abs(math.tan(hi / 2) - 0.1) < 1.0e-11
    poly = h + h[-2::-1]
    for _ in range(160):
        y.append(
            [-sum(v * y[-18 + j][i] for j, v in enumerate(poly[:-1])) for i in range(3)]
        )
    gap = max(abs(u - v) for s, r in zip(y[21:], load("future")) for u, v in zip(s, r))
    assert gap < 1.0e-9
    print(
        f"21 frames -> turn {math.degrees(hi):.8f} degrees, 480 forecasts, max error {gap:.3g}"
    )


def finite_records():
    # Read the published rational enclosures as integers in units of 10^-12.
    catalogue = read("two_ports")

    def raw(s):
        return int(s.replace(".", ""))

    assert len(set(r["pairing"] for r in catalogue)) == 720
    gaps = [raw(b["lower"]) - raw(a["upper"]) for a, b in zip(catalogue, catalogue[1:])]
    assert min(gaps) > 3500000
    print(
        f"720 disjoint reported intervals, minimum gap between interval endpoints {min(gaps)/1e12:.8g}"
    )
    with gzip.open(HERE / "inputs/only_two.csv.gz", "rt") as f:
        data = list(csv.DictReader(f))
    x = [float(r["P0"]) for r in data]
    y = [float(r["P1"]) for r in data]
    assert len(x) == 65536

    def dot(u, v):
        return math.fsum(a * b for a, b in zip(u, v)) / len(u)

    r = x[:-3]
    Q = (
        dot([v * v for v in r], y[1:-2]) - dot(r, [a * b for a, b in zip(x[3:], y[3:])])
    ) / dot(r, [v * v for v in r])
    assert abs(Q - 0.06212946751287) < 1.0e-11
    print(f"Empirical ratio in the public two-port example {Q:.8f}")
    for n in ("4096", "65536"):
        rows = [r for r in read("two_trials") if r["frames"] == n]
        assert len(rows) == len({r["truth"] for r in rows}) == 720
        nearest = sum(r["truth"] == r["nearest"] for r in rows)
        full = sum(r["truth"] == r["selected"] for r in rows)
        assert (nearest, full) == {"4096": (2, 686), "65536": (13, 719)}[n]
        print(f"{n} frames, calibrated ratio {nearest}/720, joint fit {full}/720")


def vary_and_dependence():
    for n, expected in [("4096", 468), ("65536", 634)]:
        data = [x for x in read("vary_trials") if x["frames"] == n]
        assert len(data) == len({a["truth"] for a in data}) == 720
        assert all(
            float(x["min_deg"]) <= float(x["degrees"]) < float(x["min_deg"]) + 6
            and float(x["min_r"]) <= float(x["retention"]) < float(x["min_r"]) + 0.06
            for x in data
        )
        correct = sum(x["truth"] == x["selected"] for x in data)
        misses = sum(x["truth"] != x["selected"] and float(x["degrees"]) < 7 for x in data)
        assert correct == expected
        if n == "65536":
            assert misses == 79
        print(f"{n} frames, varied parameters {correct}/720, {misses} low-turn misses")
    # Independent direct summation with a negligible geometric tail.
    theta = 2 * math.atan(0.1)
    r = 0.97

    def s(a, b):
        return math.fsum(
            r ** (3 * j + a + b)
            * math.cos(j * theta)
            * math.cos((j + a) * theta)
            * math.cos((j + b) * theta)
            for j in range(600)
        )

    value = (s(0, 1) - s(3, 3)) / s(0, 0)
    row = next(x for x in read("common_mode") if x["quantity"] == "ratio")
    assert abs(value - int(row["numerator"]) / int(row["denominator"])) < 1.0e-13
    assert value > max(float(a["upper"]) for a in read("two_ports"))
    print(f"Shared skew mode, map-independent ratio {value:.9f}, outside the catalogue")


def check_peak():
    # Check the two matching numerical endpoints with exact fractions.
    # The independent construction of the lag constraint row span E
    # and full feasibility check are in minimax.py.
    from fractions import Fraction as F

    data = read("minimax")
    assert len(data) == 198
    x = [F(a["exact_correlation"]) for a in data]
    g = [F(a["exact_weight"]) for a in data]
    peak = max(map(abs, x))
    assert sum(map(abs, g)) == 1
    assert sum(a * b for a, b in zip(g, x)) == peak
    assert F(1796218060276, 10**13) < peak < F(1796218060277, 10**13)
    print(f"Peak and weighted sum agree exactly, about {float(peak):.12f}")


def check_horizon():
    # These reader checks use rounded entries. The certificate uses exact
    # fractions for covariance sums, tail bounds and integer thresholds.
    r = read("length")[-1]
    cap, t, theta, v1, v2, w = map(
        float,
        [
            r[k]
            for k in (
                "cap",
                "peak",
                "cut",
                "var_bound_A",
                "var_bound_B_iid",
                "affinity_ratio",
            )
        ],
    )
    lower = math.ceil(2 * math.log(0.19) / (3 * math.log1p(-w * w)))
    m = math.ceil(
        19 * max(v1 / (t - theta) ** 2, (1 + 11 * cap) ** 2 * v2 / (theta - cap) ** 2)
    )
    upper = 3 * m + 13
    assert (lower, upper) == (3965, 16145095)
    for x in read("watch"):
        assert x["choice"] == ("A" if float(x["observed"]) > theta else "B")
        assert int(x["windows"]) == (int(x["frames"]) - 13) // 3
    print(f"Both error rates at most 5%, 0.17 cap: {lower} necessary, {upper} sufficient")


def geometry():
    # Ideal expectation ratios at two bands, without damping and noise.
    def power(n, g, beta, u):
        return (1 + (g * g - 1) * u) ** (n / 2 - 2) * (
            1 + ((1 + beta) * g * g - 1) * u
        ) ** 2

    for j in range(101):
        assert abs(power(4, 1, 0.44, j / 100) - power(4, 1.2, 0, j / 100)) < 1.0e-14
    n1, n2 = -1.0, -2.0
    v1, v2 = power(n1, 1.1, 0.35, 1.0), power(n2, 1.1, 0.35, 1.0)
    g = (v1 / v2) ** (1 / (n1 - n2))
    beta = math.sqrt(v1 / g**n1) - 1
    assert abs(g - 1.1) + abs(beta - 0.35) < 1.0e-14
    print(f"Two ideal slopes -> g {g:.3f}, beta {beta:.3f}, n=4 exact alias checked")


def sky():
    # Recombine the released 62 BOSS triangle measurements and weights.
    obs = {
        (r["tag"], r["k1"], r["k2"], r["k3"]): float(r["B0_in_billions"])
        for r in read("triangles", "inputs")
    }
    for case in ("common", "ordered"):
        scores = [
            r for r in read("tri_score") if r["training"] == "0" and r["null"] == case
        ]
        numerator = precision = 0
        for r in scores:
            rows = [
                v
                for v in read("tri_weights")
                if v["tag"] == r["tag"] and v["training"] == "0" and v["null"] == case
            ]
            assert len(rows) == 62
            terms = {}
            for v in rows:
                for key in ("k1", "k2", "k3"):
                    leg = (key if case == "ordered" else "any", v[key])
                    terms[leg] = terms.get(leg, 0.0) + float(v["weight"])
            assert max(map(abs, terms.values())) < 1.0e-9
            value = sum(
                float(w["weight"]) * obs[w["tag"], w["k1"], w["k2"], w["k3"]] for w in rows
            )
            assert abs(value - float(r["data"])) < 1.0e-9
            p = 1 / float(r["sd"]) ** 2
            numerator += p * value
            precision += p
        print(
            f"BOSS {case} triangle contrast {numerator/precision:.4f} +/- {precision**-.5:.4f}"
        )
    for r in read("survey_fits"):
        if r["run"] == "base":
            assert abs(float(r["fid"]) * float(r["g"]) - float(r["AP"])) < 1.0e-10
            print(
                f'BOSS table at z={r["z"]} -> F_AP {float(r["AP"]):.4f}, growth {float(r["F"]):.4f}'
            )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Use Python with assertions enabled")
    exact_and_future()
    finite_records()
    vary_and_dependence()
    check_peak()
    check_horizon()
    geometry()
    sky()
