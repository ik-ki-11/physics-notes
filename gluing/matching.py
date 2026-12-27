"""The tick-2 matching matrix, local pruning, cycle obstruction and parity test."""

from collections import Counter, defaultdict
from itertools import product

from model import MAPS, NAMES, TABLES, join, records, save, scale

PORTS = range(3)
PAIRS = ((0, 1), (1, 2), (2, 0))
CYCLE = (40, 0, 40)


def matching(p):
    """Count opposite-residue pairings across slots adjacent to marked ports."""
    return tuple(
        tuple(
            int(p[3 * i + 1] == (3 * j - 1) % 9) + int(p[(3 * i - 1) % 9] == 3 * j + 1)
            for j in PORTS
        )
        for i in PORTS
    )


def weight(v):
    return v[0] - 2 * v[1] - v[2]


def response(m):
    return tuple(79 * weight(c) - 119 * weight(r) for c, r in zip(zip(*m), m, strict=True))


def mass(m):
    return sum(map(sum, m))


LINES = tuple(t for t in product(PORTS, repeat=3) if sum(t) <= 2)
OPTIONS = {k: tuple(t for t in LINES if weight(t) == k) for k in range(-4, 3)}
DECODE = {79 * a - 119 * b: (a, b) for a, b in product(OPTIONS, repeat=2)}


def prune(y):
    """Rows 0..2, columns 3..5. Delete unsupported options in synchronous rounds."""
    a, b = zip(*(DECODE[t] for t in y))
    domains = [OPTIONS[k] for k in b + a]
    rounds = 0
    while all(domains):
        updated = []
        for i, choices in enumerate(domains):
            other = domains[3:] if i < 3 else domains[:3]
            support = [{v[i % 3] for v in opts} for opts in other]
            updated.append(tuple(v for v in choices if all(v[j] in support[j] for j in PORTS)))
        if updated == domains:
            break
        domains = updated
        rounds += 1
    return domains, rounds


def consistent(domains):
    """After pruning, every active cell gives an equality or a flip of two bits."""
    edges = defaultdict(list)
    for i, j in product(PORTS, repeat=2):
        left = [v[j] for v in domains[i]]
        right = [v[i] for v in domains[j + 3]]
        assert set(left) == set(right)
        if len(set(left)) == 2:
            flip = int(left[0] != right[0])
            edges[i].append((j + 3, flip))
            edges[j + 3].append((i, flip))
    bits = {}
    for root in edges:
        if root in bits:
            continue
        bits[root] = 0
        stack = [root]
        while stack:
            u = stack.pop()
            for v, flip in edges[u]:
                bit = bits[u] ^ flip
                if v not in bits:
                    bits[v] = bit
                    stack.append(v)
                elif bits[v] != bit:
                    return False
    return True


def classify(y):
    domains, rounds = prune(y)
    if not all(domains):
        return "prune", rounds, []
    if not consistent(domains):
        return "cycle", rounds, []
    # Enumerate at most eight row choices. Accept if ANY lift has even mass.
    lifts = [
        m for m in product(*domains[:3]) if all(c in domains[3 + j] for j, c in enumerate(zip(*m)))
    ]
    assert lifts
    reason = "real" if any(mass(m) % 2 == 0 for m in lifts) else "odd"
    return reason, rounds, lifts


def cycle_rows(observations, matrices):
    # Each row is a whole map witnessing one edge. x_i = M[i,0].
    out = []
    for i, j in PAIRS:
        counts = Counter()
        for name, y, m in zip(NAMES, observations, matrices, strict=True):
            if (y[i], y[j]) != (CYCLE[i], CYCLE[j]):
                continue
            a, b = m[i][0], m[j][0]
            assert (a, b) == (m[0][i], m[0][j])
            counts[a, b] += 1
            out.append([i, j, name, *y, a, b, a ^ b])
        expected = {(1, 0): 4, (0, 1): 2} if i == 2 else {(0, 0): 8, (1, 1): 2}
        assert counts == expected
    return out


def run(folder=TABLES):
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    observations = records(2)
    matrices = tuple(map(matching, MAPS))
    assert tuple(map(response, matrices)) == observations
    assert len(DECODE) == 49 and max(map(len, OPTIONS.values())) == 2

    # Independent exhaustive check of every nonnegative matrix of capacity two.
    reference = defaultdict(set)
    for m in product(LINES, repeat=3):
        if all(sum(c) <= 2 for c in zip(*m)):
            reference[response(m)].add(m)
    assert {m for ms in reference.values() for m in ms if mass(m) % 2 == 0} == set(matrices)
    for y, lifts in reference.items():
        assert set(classify(y)[2]) == lifts
    observed = set(observations)
    joined = join(observed)
    assert (len(set(matrices)), len(observed), len(joined)) == (229, 225, 573)
    edges = [defaultdict(list) for _ in PAIRS]
    for i, y in enumerate(observations):
        for index, (a, b) in enumerate(PAIRS):
            edges[index][y[a], y[b]].append(i)
    assert [len(edge) for edge in edges] == [196, 201, 201]
    ghosts = []
    counts = Counter()
    residues = Counter()
    gaps = {}
    for y in sorted(joined):
        reason, rounds, lifts = classify(y)
        assert set(lifts) == reference.get(y, set())
        assert (reason == "real") == (y in observed)
        if reason == "real":
            assert weight(y) % 40 == 0
            continue
        counts[reason] += 1
        residues[weight(y) % 40] += 1
        assert (reason == "cycle") == (y == CYCLE)
        witnesses = []
        for edge, (a, b) in zip(edges, PAIRS, strict=True):
            ids = edge[y[a], y[b]]
            witnesses.extend([len(ids), NAMES[ids[0]]])
        distance, nearest = min(
            (max(abs(z[i] - y[i]) for i in PORTS), name)
            for name, z in zip(NAMES, observations, strict=True)
        )
        gaps[y] = distance
        totals = "|".join(map(str, sorted(map(mass, lifts))))
        ghosts.append([*y, reason, weight(y) % 40, rounds, totals, *witnesses, distance, nearest])
    assert counts == {"prune": 241, "odd": 106, "cycle": 1}
    assert residues == {0: 138, 2: 96, 38: 96, 4: 9, 36: 9}
    assert gaps[CYCLE] == 39 and min(gaps.values()) == 1 and max(gaps.values()) == 118
    assert {y for y, d in gaps.items() if d == 118} == {(-198, 0, 278), (-198, 0, 238)}
    save(
        folder,
        "matching",
        "map m00 m01 m02 m10 m11 m12 m20 m21 m22 mass y0 y1 y2",
        (
            [name, *m[0], *m[1], *m[2], mass(m), *y]
            for name, m, y in zip(NAMES, matrices, observations, strict=True)
        ),
    )
    save(
        folder,
        "ghosts",
        "y0 y1 y2 reason residue40 rounds totals n01 map01 n12 map12 n20 map20 gap nearest",
        ghosts,
    )
    save(folder, "cycle", "i j map y0 y1 y2 xi xj flip", cycle_rows(observations, matrices))
    print("Tick 2, unit", scale(2), "real", len(observed), "ghosts", len(ghosts), dict(counts))


if __name__ == "__main__":
    run()
