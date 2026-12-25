"""Which map is accessible to a listener, and how to change it."""
from itertools import combinations, permutations
from collections import Counter
import numpy as np
from world import World, ports, twin_state, SECRET
import listener as obs


def first_contacts(n, jump):
    # A single unit tap gives the displacement kernel. Translation of
    # the observed nonzero offsets generates all columns. Scramble before BFS.
    w = World(n, jump)
    v = w.tick(w.strike([0], [1]))
    kernel = w.read(v, range(n))
    moves = np.flatnonzero(kernel)
    perm = np.random.default_rng(34 + n + jump).permutation(n)
    a = np.empty(n, dtype=int)
    a[perm] = np.arange(n)
    G = [tuple(int(perm[(i + d) % n]) for d in moves) for i in a]
    return G, int(perm[0])


def growth(out):
    rows = []
    sites = []
    for b in (3, 9, 33):
        m = 4 * b
        n = b * m
        for jump in (1, 1 + m):
            G, o = first_contacts(n, jump)
            d = obs.distances(G, o)
            assert min(d) == 0
            count = Counter(d)
            value = 0
            for r in range(max(d) + 1):
                value += count[r]
                if jump == 1:
                    assert value == min(n, 2 * r + 1)
                elif r < b:
                    assert value == 1 + 2 * r * (r + 1)
                rows.append([n, b, jump, r, count[r], value])
            assert value == n
            if b == 3:
                sites.extend([jump, i, j, d[i]] for i, nb in enumerate(G) for j in nb)
    out("growth", "sites spacing jump radius shell volume", rows)
    out("wires", "jump source target source_distance", sites)


def indistinguishable(out):
    results = []
    rng = np.random.default_rng(332)
    for b in (3, 9, 33):
        m = 4 * b
        n = b * m
        jump = m + 1
        A, B = World(n, 1), World(n, jump)
        P = ports(range(m), b)
        z = rng.normal(size=(2, 2, n))
        y = twin_state(z, jump)
        initial = np.sum(z * z)
        err = 0.0
        # Add the same interventions computed from the common record.
        for t in range(2 * b + 24):
            u, v = A.read(z, P), B.read(y, P)
            err = max(err, np.max(abs(u - v)))
            z = A.tick(z + A.strike(P, np.sin(u) / 3))
            y = B.tick(y + B.strike(P, np.sin(v) / 3))
            assert np.array_equal(twin_state(z, jump), y)
        assert err == 0
        results.append([n, b, jump, t + 1, initial, err])
        one_step = A.tick(A.strike([0], [1]))
        alt_step = B.tick(B.strike([0], [1]))
        assert A.read(one_step, [1])[0] == 0.5
        assert B.read(alt_step, [1])[0] == 0.25
    out("equivalent", "sites spacing jump adaptive_rounds initial_norm2 largest_error", results)
    ports0 = ports()
    ports1 = ports0 + [1]
    probes = []
    for j in (1, 13):
        w = World(36, j)
        r = w.echoes(ports1, 1)[1, -1, :-1]
        for i, v in enumerate(r):
            probes.append([j, chr(65 + i), v])
    out("extra_port", "jump source first_signal", probes)


def edges(a):
    return frozenset(tuple(sorted((v, a[(j + 1) % len(a)]))) for j, v in enumerate(a))


def link_age(folder, out):
    """All ways of interleaving two observed hexagons into one 12-cycle.

    One additional simultaneous equal-strength tap pattern is allowed on
    one hexagon. Read all six other ports at physical tick three.
    """
    names, R = obs.read(folder / "plum.json")
    h, k = obs.loops(obs.graph(R)[1])
    candidates = []
    # Do not assume a direction or a beginning for the second hexagon.
    for seq in permutations(k):
        if edges(seq) == edges(k):
            merged = tuple(a for pair in zip(h, seq) for a in pair)
            candidates.append(merged)
    assert len({edges(q) for q in candidates}) == len(candidates) == 12

    def readout(seq, X):
        # For each opposite receiver, count its two neighbours that fired.
        return tuple(
            sum(v in X for v in (seq[(seq.index(j) - 1) % 12], seq[(seq.index(j) + 1) % 12]))
            for j in k
        )

    def code(seq):
        return "".join(names[j] for j in seq)

    def test(X):
        words = [readout(q, X) for q in candidates]
        smallest = min(max(abs(i - j) for i, j in zip(u, v)) for u, v in combinations(words, 2))
        return len(set(words)), smallest

    plans = []
    best = []
    for taps in range(7):
        fits = []
        for X in combinations(h, taps):
            count, diff = test(X)
            plans.append([taps, code(X), count, diff / 2])
            fits.append(count)
        best.append([taps, len(fits), max(fits), fits.count(12)])
    assert min(r[0] for r in best if r[-1]) == 3
    # A canonical choice made on the recovered hexagon itself.
    hits = (h[0], h[1], h[3])
    assert test(hits) == (12, 1)
    aimed = np.zeros(len(names))
    aimed[list(hits)] = 1.0
    raw = World(jump=13).trace(World().strike(ports(), aimed), ports(), 3)[3, k]
    # The observer has now received the one extra frame.
    matches = []
    detail = []
    for j, q in enumerate(candidates):
        word = readout(q, hits)
        found = bool(np.array_equal(raw, np.array(word) / 2))
        if found:
            matches.append(q)
        detail.append(
            [j + 1, code(q), code(hits), code(k), "".join(map(str, word)), int(found)]
        )
    assert len(matches) == 1
    true_cycle = [SECRET.index(j) for j in range(len(names))]
    assert edges(matches[0]) == edges(true_cycle)
    # Verify every alignment produces the same full even-time impulse matrices.
    for seq in candidates:
        place = [3 * seq.index(i) for i in range(12)]
        w = World()
        assert np.array_equal(w.echoes(place, 18, 2), World().echoes(ports(), 18, 2))
        assert np.array_equal(
            2 * w.trace(w.strike(place, aimed), place, 3)[3, k], np.array(readout(seq, hits))
        )
    out("patterns", "taps sources distinct min_sup_gap", plans)
    out("selection", "taps possible best_distinct perfect", best)
    out("weaves", "id cycle strikes receivers twice_signal matches", detail)


def produce(folder, out):
    growth(out)
    indistinguishable(out)
    link_age(folder, out)
