"""Exhaustive independent check of the nine-site time and readout limits.

Run python3 -S miniature.py. No imports from the generator or its data.
We route signed packets through physical sites with the switch specified
by a 0/1 word. For the construction we evolve real numbers separately.
"""
from itertools import combinations, permutations
from math import sin, cos, pi
from collections import Counter


def all_mates():
    for a, b, c, d, e, f in permutations([1, 2, 4, 5, 7, 8]):
        yield 0, a, b, 3, c, d, 6, e, f


def next_slots(p):
    return {
        (x, sign, lane): ((x + sign) % 9 if not lane else p.index((p[x] + sign) % 9))
        for x in range(9)
        for sign in (1, -1)
        for lane in range(2)
    }


def observe_words(nbr):
    # A path through I and J for each tap, sign and starting track.
    initial = [
        (i, 3 * i, sign, lane, 1) for i in range(3) for sign in (1, -1) for lane in (0, 1)
    ]
    stack = [initial]
    indices = []
    constant = []
    for t in range(1, 7):
        children = []
        block = [[] for _ in range(3)]
        for wave in stack:
            for op in (0, 1):
                signals = [0] * 9
                paths = []
                for src, x, s, lane, pulse in wave:
                    if op:
                        if lane == 1:
                            pulse = -pulse
                        lane = 1 - lane
                    y = nbr[x, s, lane]
                    paths.append((src, y, s, lane, pulse))
                    if y % 3 == 0:
                        signals[y + src] += pulse
                for j in range(3):
                    block[j] += signals[3 * j : 3 * j + 3]
                children.append(paths)
        stack = children
        # Group words by their number of turns to get exact polynomial
        # coefficients for a constant angle. The order of words is binary.
        for row in block:
            poly = [0] * (3 * (t + 1))
            for i, x in enumerate(row):
                if x:
                    poly[3 * (i // 3).bit_count() + i % 3] += x
            constant.extend(poly)
        if 2 <= t <= 5:
            indices.extend(tuple(u) for u in block)
        if t == 1:
            assert all(all(v == 0 for v in row) for row in block)
    return indices, tuple(constant)


def constant_echo(nbr):
    # One large-integer evaluation certifies equality of the full coefficient
    # lists. At t<=71 each output includes at most 4*2^t signed paths.
    # The difference of two coefficients has magnitude < 2^77. For an
    # integer polynomial with this bound, a zero at 2^77 forces every
    # coefficient to vanish, by reducing the constant term first.
    for src in (0, 3, 6):
        a = [int(i == src) for i in range(9)] * 4
        links = [
            (nbr[j, d, 0] + k, nbr[j, d, 1] + k + 9)
            for k, d in ((0, 1), (18, -1))
            for j in range(9)
        ]
        for t in range(1, 72):
            b = [0] * 36
            for i, (j, l) in enumerate(links):
                u = 18 * (i // 9) + i % 9
                b[j] = a[u] - (a[u + 9] << 77)
                b[l] = a[u + 9] + (a[u] << 77)
            a = b
            for k in (0, 3, 6):
                yield a[k] + a[k + 9] + a[k + 18] + a[k + 27]


def direct(nbr, weights=(1, -1, 0)):
    # Real local mixing and physical movement. Divide the launch by two.
    state = {
        (j, s, q): (weights[j // 3] / 2 if j % 3 == 0 else 0.0)
        for j in range(9)
        for s in (1, -1)
        for q in range(2)
    }
    observed = []
    for t, angle in enumerate((5, 10, 5, 5, 5), 1):
        c = cos(angle * pi / 180)
        d = sin(angle * pi / 180)
        z = {}
        for j in range(9):
            for s in (1, -1):
                a, b = state[j, s, 0], state[j, s, 1]
                z[nbr[j, s, 0], s, 0] = c * a - d * b
                z[nbr[j, s, 1], s, 1] = d * a + c * b
        state = z
        if t >= 3:
            for dest in [0, 3] if t == 3 else [0]:
                observed.append(sum(state[dest, s, k] for s in (1, -1) for k in (0, 1)) / 2)
    return observed


def branching(mates, X):
    # Columns give every path coefficient at a single port and tick.
    # Grant these entire columns to an adaptive decoder and allow queries
    # even in reverse time. For every first column, a common response
    # exists on which no single further column is injective.
    for j in range(12):
        groups = {}
        for row in X:
            groups.setdefault(row[j], []).append(row)

        def can_finish(group):
            return any(len(set(col)) == len(group) for col in zip(*group))

        assert any(not can_finish(g) for g in groups.values())
    # A strictly one-per-tick device can see at most one tick-3 column.
    # For each possible choice keep everything before and after that tick.
    for j in (3, 4, 5):
        rows = [r[:3] + (r[j],) + r[6:] for r in X]
        assert rows.count(rows[0]) > 1
    print("Two adaptive queries fail. One port per tick also fails.")
    # New launch at fixed total energy. Use direct floating-point motion,
    # independent of the interval proof in natural.py.
    readings = [direct(next_slots(p), (-1 / 3, 1 / 3, 4 / 3)) for p in mates]
    assert min(abs(a - 0.8139) for a, *_ in readings) > 0.000368
    histories = [(a, c if a > 0.8139 else b, d) for a, b, c, d in readings]
    assert sum(a > 0.8139 for a, *_ in histories) == 303
    gaps = [max(abs(u - v) for u, v in zip(i, j)) for i, j in combinations(histories, 2)]
    assert 0.000734836034 < min(gaps) < 0.000734836834
    assert sum(g <= 0.000736 for g in gaps) == 1
    print("Adaptive triples: 417 now, 303 wait. Minimum gap:", min(gaps))


def check():
    mates = list(all_mates())
    assert len(mates) == 720
    columns = [{} for _ in range(12)]
    fixed = {}
    Y = []
    X = []
    for p in mates:
        nbr = next_slots(p)
        idx, constant = observe_words(nbr)
        fixed.setdefault(constant, []).append(p)
        X.append(tuple(d.setdefault(r, len(d)) for d, r in zip(columns, idx)))
        Y.append(direct(nbr))
    assert Counter(map(len, fixed.values())) == {1: 684, 2: 18}
    for group in fixed.values():
        if len(group) == 2:
            a, b = [constant_echo(next_slots(p)) for p in group]
            assert all(u == v for u, v in zip(a, b, strict=True))
    print("Constant rotation: 684 singletons and 18 identical pairs through tick 71")
    t = [len(set(q[:k] for q in X)) for k in (0, 3, 6, 9, 12)]
    assert t == [1, 229, 696, 717, 720]
    print("All protocols through each tick:", t)
    best = []
    for k in range(1, 5):
        sizes = Counter(
            len(set(tuple(row[j] for j in m) for row in X))
            for m in combinations(range(12), k)
        )
        best.append(max(sizes))
        print(k, "preselected readings, best upper bound", max(sizes))
    assert best == [679, 717, 719, 720]
    gap, i, j = min(
        (max(abs(a - b) for a, b in zip(Y[i], Y[j])), i, j)
        for i in range(len(Y))
        for j in range(i)
    )
    assert 0.000974259817 < gap < 0.000974260617
    print("Closest pair:", mates[i], mates[j])
    print("Minimum L-infinity gap:", gap)
    branching(mates, X)
    print("OK")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions are required.")
    check()
