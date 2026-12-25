"""A second route to the main numbers, using the Python standard library.

Run with python3 -S quick.py. It reads only the observer inputs. No access to
the simulator, random seeds, answer tables, matrix libraries or plotting code.
"""
from decimal import Decimal as D, localcontext
from fractions import Fraction
from itertools import permutations
import json
from math import cos, sin, pi
from pathlib import Path


def load(name):
    return json.loads((Path(__file__).parent / "inputs" / (name + ".json")).read_text())


def rank(echo, L):
    """Exact rational elimination for the unmixed data."""
    A = [
        [
            Fraction(echo[abs(i - j)][u][v] if i >= j else echo[j - i][v][u])
            for j in range(L)
            for v in range(12)
        ]
        for i in range(L)
        for u in range(12)
    ]
    k = 0
    for j in range(len(A)):
        t = next((n for n in range(k, len(A)) if A[n][j]), None)
        if t is None:
            continue
        A[t], A[k] = A[k], A[t]
        for n in range(k + 1, len(A)):
            if A[n][j]:
                c = A[n][j] / A[k][j]
                A[n][j:] = [v - c * w for v, w in zip(A[n][j:], A[k][j:])]
        k += 1
    return k


def loops(data):
    names = data["ports"]
    r = next(
        R
        for R in data["echo"][1:]
        if any(x for i, row in enumerate(R) for j, x in enumerate(row) if i != j)
    )
    edges = {a: {b for b, y in zip(names, v) if y and a != b} for a, v in zip(names, r)}
    remain = set(names)
    rings = []
    while remain:
        first = min(remain)
        seq = [first, min(edges[first])]
        while first not in edges[seq[-1]] - {seq[-2]}:
            (v,) = edges[seq[-1]] - {seq[-2]}
            seq.append(v)
        rings.append("".join(seq))
        remain.difference_update(seq)
    return rings


def visible():
    for name in ("amber", "plum", "jade", "blue"):
        x = load(name)
        v = [rank(x["echo"], 1)]
        while len(v) < 2 or v[-1] > v[-2]:
            v.append(rank(x["echo"], len(v) + 1))
        assert (len(v) - 1, v[-1]) == {
            "amber": (6, 66),
            "plum": (6, 60),
            "jade": (2, 22),
            "blue": (2, 20),
        }[name]
        print(name, *loops(x), "ranks", v)
    a, b = loops(load("plum"))

    def same_ring(seq):
        return all(
            (b.index(u) - b.index(v)) % 6 in (1, 5) for u, v in zip(seq, seq[1:] + seq[:1])
        )

    return ["".join(x + y for x, y in zip(a, s)) for s in permutations(b) if same_ring(s)]


def volume(p):
    frontier = seen = {0}
    for _ in range(16):
        frontier = {(i + d) % 4356 for i in frontier for d in (1, -1, p, -p)}
        frontier -= seen
        seen |= frontier
    return len(seen)


def match(x, seq):
    """Enumerate the two possible destinations for each outgoing direction.

    Each track encounters exactly two receivers in the five frames after
    switching. Compare whole multisets, including coincident arrivals.
    """

    def possible(k, s):
        return sorted(
            (u, seq[((k + 2 * s * u) % 36) // 3])
            for u in range(1, 6)
            if (k + 2 * s * u) % 3 == 0
        )

    plus = {k: possible(k, 1) for k in range(36) if k % 3}
    minus = {k: possible(k, -1) for k in plus}
    choices = {tuple(sorted(t + u)): (k, j) for k, t in plus.items() for j, u in minus.items()}
    assert len(choices) == 24**2
    both = []
    for sign in (1, -1):
        p = list(range(36))
        for i, src in enumerate(seq):
            index = ord(src) - 65
            X = x["exchange"][0][index]
            Y = x["turn"][0][index]
            events = tuple(
                (u + 1, chr(j + 65))
                for u in range(5)
                for j in range(12)
                for _ in range(round(2 * (X[u][j] + sign * Y[u][j])))
            )
            if events not in choices:
                return
            p[(3 * i + 2) % 36], p[(3 * i - 2) % 36] = choices[events]
        both.append(p)
    if all(both[1][v] == k for k, v in enumerate(both[0])):
        return both[0]


def silent(rings):
    x = load("joint")
    solutions = []
    passed = 0
    for seq in rings:
        p = match(x, seq)
        if p:
            passed += 1
            observed = [round(2 * v) for v in x["extra"]]
            predicted = [
                sum(seq[(seq.index(r) + d) % 12] in x["launch"] for d in (-1, 1))
                for r in x["receivers"]
            ]
            if observed == predicted:
                solutions.append((seq, p))
    assert len(rings) == 12 and passed == 6 and len(solutions) == 1
    print("Choices", len(rings), "->", passed, "->", len(solutions))
    seq, p = solutions[0]
    print("Decoded order", seq, "and B slots", p)
    # Evolve a unit tap with a new control, keeping both lanes at each site.
    c, s = cos(pi / 36), sin(pi / 36)
    z = {(seq.index("A") * 3, k, l): 0.5 for k in (-1, 1) for l in (0, 1)}
    for t in range(1, 37):
        nxt = {}
        for j in range(36):
            for k in (-1, 1):
                a, b = z.get((j, k, 0), 0), z.get((j, k, 1), 0)
                nxt[(j + k) % 36, k, 0] = c * a - s * b
                nxt[p.index((p[j] + k) % 36), k, 1] = s * a + c * b
        z = nxt
        if t in (3, 36):
            r = "F" if t == 3 else "A"
            v = sum(a / 2 for (j, k, l), a in z.items() if j == seq.index(r) * 3)
            print("Forecast", r, t, v)
            assert abs(v - (0.49431374007 if t == 3 else 0.47243881290)) < 1.0e-10


def slow(divisor, t):
    # cos(t acos(x)) by doubling, avoiding a subtraction of close angles.
    # t is a multiple of 36, so subtracting pi/3 inside the phase has no effect.
    with localcontext() as ctx:
        ctx.prec = 68
        a = D("3.141592653589793238462643383279502884197169399375105820974944592307816") / (
            36 * divisor
        )
        val = term = D(1)
        for k in range(1, 38):
            term *= -a * a / (2 * k * (2 * k - 1))
            val += term
        x = val / 2
        u, v = D(1), x
        for bit in bin(t)[2:]:
            odd = 2 * u * v - x
            u, v = (2 * u * u - 1, odd) if bit == "0" else (odd, 2 * v * v - 1)
        return u


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions are required.")
    rings = visible()
    volumes = [volume(p) for p in (1, 133)]
    print("Volumes at radius 16", volumes)
    assert volumes == [33, 545]
    silent(rings)
    for divisor, t in [(1, 720), (10, 71460), (100, 7145244), (1024, 749230884)]:
        before, now = slow(divisor, t - 36), slow(divisor, t)
        print(f"Angle 5/{divisor} deg, tick {t}: {before:.9e} -> {now:.9e}")
        assert before > 0 > now
    print("OK")
