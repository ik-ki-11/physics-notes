"""Independent implementations of the microscopic update and the probes.

We build matrices by hand in site-major order, evolve a whole lap by
binary powers, and propagate the switch in physical A coordinates. These
operations do not use the array shifts or the frequency reduction of the
forward model. No saved numerical table is used as an input.
"""
from math import cos, sin, pi, ceil
import numpy as np
import clocks
import weaving
from world import World, ports, THETA


def step(jump, theta, sites=36):
    a = np.zeros((4 * sites, 4 * sites))
    c, s = cos(theta), sin(theta)
    for x in range(sites):
        for arm, sign in enumerate((1, -1)):
            u = 4 * x + 2 * arm
            i = 4 * ((x + sign) % sites) + 2 * arm
            j = 4 * ((x + sign * jump) % sites) + 2 * arm + 1
            a[i, u : u + 2] = c, -s
            a[j, u : u + 2] = s, c
    return a


def detector(loc, sites=36):
    c = np.zeros((len(loc), 4 * sites))
    for i, x in enumerate(loc):
        c[i, 4 * x : 4 * x + 4] = 0.5
    return c


def probe(pi, b, stride=1):
    """Use co-located coordinates throughout, switching without a permutation."""
    n = len(pi)
    m = n // b
    inv = np.argsort(pi)
    C = detector(range(0, n, b), n)
    free = np.zeros((4 * n, 4 * n))
    for x in range(n):
        for arm, s in enumerate((1, -1)):
            u = 4 * x + 2 * arm
            free[4 * ((x + s) % n) + 2 * arm, u] = 1.0
            free[4 * inv[(pi[x] + s) % n] + 2 * arm + 1, u + 1] = 1.0
    V = np.linalg.matrix_power(free, stride)
    out = np.zeros((2, b // 2, m, 2 * b - 1, m))
    for op, sgn in enumerate((1, -1)):
        act = np.kron(np.eye(2 * n), np.array([[0, sgn], [1, 0]]))
        for t in range(b // 2):
            state = act @ np.linalg.matrix_power(V, t + 1) @ C.T
            for u in range(2 * b - 1):
                state = V @ state
                out[op, t, :, u, :] = (C @ state).T
    return out


def independent_checks(out):
    rng = np.random.default_rng(4841)
    C = detector(ports())
    perm = weaving.wiring(3, 12, "random", rng)
    for t in (1, 2):
        assert np.array_equal(probe(perm, 3, t), np.stack(weaving.probes(perm, 3, t)))
    tests = []
    for jump in (1, 13):
        for theta in (0.0, THETA, 0.31):
            a = step(jump, theta)
            err = np.max(abs(a @ a.T - np.eye(144)))
            assert err < 1.0e-14
            w = World(36, jump, theta)
            init = rng.normal(size=(32, 2, 2, 36))
            f = w.tick(init)
            rev = np.max(abs(init - w.tick(f, reverse=True)))
            assert rev < 1.0e-14
            norm = np.max(
                abs(np.sum(f * f, axis=(1, 2, 3)) - np.sum(init**2, axis=(1, 2, 3)))
            )
            assert norm < 1.0e-11
            for h in (1, 2, 3, 6):
                V = np.linalg.matrix_power(a, h)
                z = C.T
                echo = 0.0
                for y in w.echoes(ports(), 24, h):
                    echo = max(echo, np.max(abs(y - C @ z)))
                    z = V @ z
                assert echo < 1.0e-12
                tests.append([jump, theta, h, err, rev, norm, echo])
    out("matrix_check", "jump theta stride orthogonal inverse energy echo", tests)
    tb = []
    taps = detector(range(0, 36, 3))
    for div in (1, 10, 100, 1024):
        theta = pi / (36 * div)
        phase = clocks.split(theta)
        root = 36 * ceil(pi / (72 * phase))
        U = step(13, theta)
        for t in (root - 36, root):
            z = np.linalg.matrix_power(U, t) @ taps[0]
            obs = taps @ z
            D = obs[0] - 0.5 * (obs[4] + obs[8])
            diff = np.max(abs(obs - clocks.impulse(t, theta)))
            norm = abs(z @ z - 1)
            assert diff < 1.0e-6 and norm < 1.0e-6
            assert (D > 0) == (t < root)
            tb.append([div, t, D, cos(t * phase), diff, norm])
    out("power_check", "divisor tick dense_slow reduced_slow max_error norm_error", tb)


if __name__ == "__main__":

    def show(name, cols, rows):
        print(name, cols)
        for row in rows:
            print(*row)

    independent_checks(show)
