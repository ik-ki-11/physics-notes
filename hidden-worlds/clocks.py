"""When the lanes interact. Compare exact formulas with the hidden update."""
from math import pi, cos, sin, sqrt, asin, ceil
import numpy as np
from world import World, THETA
import listener


def split(theta):
    """acos(cos(theta)/2)-pi/3 without subtracting nearly equal angles."""
    c = cos(theta)
    return asin(sin(theta) ** 2 / (sqrt(4 - c * c) + sqrt(3) * c))


def impulse(t, theta, jump=13):
    """12 anchor values from a unit impulse at 0 on 36 sites."""
    v = np.zeros(12)
    if t % 3:
        return v
    S = cos(t * theta)
    if jump == 1:
        p = [S, 0.0, 0.0]
    else:
        assert jump == 13
        d = split(theta)
        a = sqrt(3) * sin(theta) / sqrt(4 - cos(theta) ** 2)
        D, F = cos(t * d), a * sin(t * d)
        p = [(S + 2 * D) / 3, (S - D + sqrt(3) * F) / 3, (S - D - sqrt(3) * F) / 3]
    for j, val in enumerate(p):
        for direction in (1, -1):
            v[(direction * (t // 3 + 4 * j)) % 12] += 0.5 * val
    return v


def traces(out):
    loc = range(0, 36, 3)
    res = []
    law = []
    verify = []
    rng = np.random.default_rng(7431)
    new = rng.normal(size=(8, 2, 2, 36))
    for theta in (0.0, THETA, THETA / 3, 0.017, 0.2):
        for jump in (1, 13):
            w = World(36, jump, theta)
            z = w.strike([0], [1.0])
            movie = w.trace(z, loc, 720)
            predicted = np.array([impulse(t, theta, jump) for t in range(721)])
            err = np.max(abs(movie - predicted))
            assert err < 2.0e-12
            verify.append([jump, theta, err])
            for t, v in enumerate(movie):
                if t <= 36 or t % 36 == 0:
                    res.append([jump, theta, t, np.sum(v * v), np.sum(v), *v])
            X = w.trace(new, loc, 128, stride=3)
            T = np.roll(np.eye(12), 1, axis=0)
            I = np.eye(12)
            c, s = cos(theta), sin(theta)
            if jump == 1:
                H = 2 * cos(3 * theta) * I
            else:
                H = 2 * c**3 * I - 3 * c * s * s * (
                    np.linalg.matrix_power(T, 4) + np.linalg.matrix_power(T, 8)
                )
            J = T + T.T
            L = T @ T + (T @ T).T + H @ H
            y = (X[1:-3] + X[3:-1]) @ (H @ J).T - X[2:-2] @ L.T - X[:-4]
            four = np.max(abs(y - X[4:]))
            two = np.max(abs(X[2:] + X[:-2] - X[1:-1] @ J.T))
            assert four < 1.0e-11
            if not theta:
                assert two < 1.0e-12
            # Verify the exact doubling of memory at a nonzero kick
            # by a rank calculation for both sampling schedules.
            for h in (1, 3):
                R = w.echoes(loc, 16, h)
                length, r = listener.infer(R)
                if theta in (0.0, THETA):
                    assert length == (12 if theta else 6) // h
                law.append([jump, theta, h, length, r, two, four])
    out(
        "echoes",
        "jump theta tick observed_norm2 sum " + " ".join("x" + str(i) for i in loc),
        res,
    )
    out("formula", "jump theta largest_error", verify)
    out(
        "laws",
        "jump theta stride numerical_memory rank baseline2_error_h3 " "effective4_error_h3",
        law,
    )


def laps(out):
    samples = []
    thresholds = []
    delays = []
    for factor in [1, 2, 4, 8, 10, 16, 32, 64, 100, 128, 256, 512, 1024]:
        theta = THETA / factor
        d = split(theta)
        fast = 36 * ceil(factor / 2)
        slow = 36 * ceil(pi / (72 * d))
        # Enclose the first nonpositive sample up to rounding at a root.
        for t, w in [(fast, theta), (slow, d)]:
            assert cos((t - 36) * w) > -1.0e-12 and cos(t * w) < 1.0e-12
        thresholds.append(
            [
                factor,
                theta,
                d,
                fast,
                slow,
                slow / fast,
                2 * (1 - cos(36 * theta)),
                4 * sin(18 * d) ** 2,
            ]
        )
        if factor in (1, 4, 10):
            horizon = 2 * slow
            for t in range(0, horizon + 1, 36):
                S, D = cos(t * theta), cos(t * d)
                R = impulse(t, theta)
                assert abs(R[0] - (S + 2 * D) / 3) < 1.0e-10
                assert abs(R[4] - (S - D) / 3) < 1.0e-10 and abs(R[8] - R[4]) < 1.0e-10
                samples.append([factor, t, S, D, R[0], R[4]])
        # Restrict the test below to observations of three anchors after
        # each complete lap. Fixed, known theta and one unit launch.
        for eps in (0.001, 0.01, 0.05, 0.1):
            for j in range(1, 2 * factor + 1):
                t = 36 * j
                gap = 2 * abs(cos(t * theta) - cos(t * d)) / 3
                if gap > 2 * eps:
                    delays.append([factor, eps, t, gap])
                    break
            else:
                raise AssertionError()
    out(
        "periods",
        "divisor theta shift first_fast first_slow ratio spring_fast " "spring_slow",
        thresholds,
    )
    out("beats", "divisor tick fast slow origin flank", samples)
    out("delay", "divisor epsilon first_lap_tick max_gap", delays)


def sensitivity(out):
    # What a fixed-amplitude threshold sees at the *first* anchor echo.
    contact = []
    loc = range(0, 36, 3)
    for theta in (0.0, 0.0001, 0.001, 0.003, 0.01, 0.02, 0.04, THETA, 0.125, 0.2):
        R = World(36, 13, theta).echoes(loc, 1, 3)
        for eps in (1.0e-12, 0.00001, 0.0001, 0.001, 0.003, 0.005, 0.006, 0.01, 0.03):
            _, G = listener.graph(R, eps)
            contact.append([theta, eps, len(G[0]), R[1, 1, 0], R[1, 5, 0], R[1, 9, 0]])
    out("threshold", "theta cutoff degree adjacent offset5 offset9", contact)


def produce(out):
    traces(out)
    laps(out)
    sensitivity(out)
