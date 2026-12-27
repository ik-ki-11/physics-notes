"""Verify the tables in place, recompute in a temporary directory or rebuild."""

import sys
import zipfile
from collections import Counter, defaultdict
from pathlib import Path
from tempfile import TemporaryDirectory

import ring
from model import (
    ALL,
    HERE,
    LEFT,
    MAPS,
    RIGHT,
    TABLES,
    adj,
    edges,
    name,
    read,
    sign,
    support,
    walk,
)


def direct_return(p, mask, a, b, T):
    """One state, arbitrary precision integers, no gauge fixing."""
    wave = [1] + [0] * 8
    result = [1]
    for _ in range(T):
        new = [0] * 9
        for v, row in enumerate(adj(p)):
            for u, j in row:
                new[u] += wave[v] * sign(mask, 1 << j) * (a if j < 9 else b)
        wave = new
        result.append(wave[0])
    return result


def precision_triples():
    """Direct integer propagation for the three alternating targets of section 27."""
    tested = 0
    for n in range(3, 66):
        far = n // 2
        for heavy, light in ((1, 1), (4, 3), (3, 2), (n - 1, 1), (127, 8), (1, 0)):
            total, gap = heavy + light, heavy - light
            readings = []
            for changes in ((), (far - 1,), (far - 1, far)):
                weights = [heavy + (light if i in changes else -light) for i in range(n)]
                field = [1] + [0] * (n - 1)
                for _ in range(n):
                    field = [
                        weights[i - 1] * field[i - 1] + weights[i] * field[(i + 1) % n]
                        for i in range(n)
                    ]
                readings.append(field[0])
            if n % 2:
                factors = (2 * gap**2, 2 * gap * total, 2 * total**2)
                if gap == 1:
                    assert readings[1] - readings[0] == 4 * light
            else:
                factors = (4 * gap**2, (gap + total) ** 2, 4 * total**2)
            offsets = [x - gap ** (n - 2) * q for x, q in zip(readings, factors, strict=True)]
            assert len(set(offsets)) == 1 and (n % 2 == 0 or offsets[0] == 0)
            assert n * (readings[-1] - readings[0]) <= 8 * total**n
            if 0 < gap < total:
                assert readings[0] < readings[1] < readings[2]
            else:
                assert len(set(readings)) == 1
            tested += 1
    print(tested, "alternating triples agree with direct propagation (n=3..65)")


def examples(folder):
    for r in read("ratios", folder):
        a, b = map(int, (r["upper"], r["lower"]))
        for key, expected in (("plus", 1), ("minus", -1)):
            p = tuple(map(int, r["map_" + key]))
            neg = int(r["id_" + key]) << 8
            assert sign(neg) == expected
            assert direct_return(p, neg, a, b, 9)[-1] == int(r["value_" + key])
    for r in read("echoes", folder):
        if int(r["first"]) != -1:
            continue
        p = tuple(map(int, r["map"]))
        traces = []
        for field in ("plus", "minus"):
            neg = support(r["negative_" + field])
            assert neg == int(r["id_" + field]) << 8
            trace = direct_return(p, neg, 1, 1, 17)
            assert trace == [int(r[field + str(t)]) for t in range(18)]
            traces.append(trace)
        assert traces[0] == traces[1]


def enumerate_arms(p):
    """Five steps, no compression of prefixes and no dynamic programming."""
    conn = adj(p)
    current = [(0, 0)]
    available = {0}
    sizes = []
    for _ in range(5):
        current = [(u, s ^ (1 << j)) for v, s in current for u, j in conn[v]]
        available.update(s for v, s in current if v == 0)
        sizes.append(len(available))
    assert sizes == [1, 1, 4, 8, 22]
    pairs = {v ^ w for v in available for w in available}
    two = {v ^ w for v in pairs for w in pairs}
    three = {v ^ w for v in pairs for w in two}
    assert ALL in {v ^ w for v in pairs for w in three}
    return [min((v ^ ALL).bit_count() for v in layer) for layer in (pairs, two, three)]


def plans(folder):
    forecast = {(r["map"], int(r["T"])): r for r in read("frontier", folder)}
    assert len(forecast) == 6480
    all_plans = defaultdict(list)
    for row in read("plans", folder):
        p = tuple(map(int, row["map"]))
        t, b, k = [int(row[z]) for z in ("T", "b", "k")]
        arms = row["arms"].split()
        missing = support(row["archive"])
        assert missing.bit_count() == k and len(arms) == 2 * b
        combined = missing
        for word in arms:
            assert len(walk(p, word)) <= t + 1
            combined ^= support(word)
        assert combined == ALL
        all_plans[name(p), t].append((b, k))
    for key, r in forecast.items():
        for k in range(19):
            j = min((b for b, v in all_plans[key] if v <= k), default=-1)
            assert int(r[f"k{k}"]) == j
    assert enumerate_arms(tuple(map(int, LEFT))) == [8, 4, 0]
    assert enumerate_arms(tuple(map(int, RIGHT))) == [8, 3, 2]
    # For each path on the two illustrative maps verify edge labels literally.
    for row in read("returns", folder):
        assert support(row["word"]) == int(row["mask"])
        assert walk(tuple(map(int, row["map"])), row["word"]) == row["vertices"]
    observable = Counter(
        (int(row["first_zero_archive"])) for row in forecast.values() if row["T"] == "9"
    )
    assert observable == {5: 408, 6: 208, 7: 88, 8: 8, 9: 8}


def replay(folder):
    """Use parity of vertex degrees and Floyd-Warshall, independent of tree search."""
    kinds = ("file", "clock", "plain")
    nodes = {key: [] for key in kinds}
    for row in read("trees", folder):
        n = nodes[row["mode"]]
        assert int(row["node"]) == len(n)
        n.append(row)
    stats = Counter()
    used = Counter()
    for p in MAPS:
        es = edges(p)
        ends = [(1 << i) | (1 << j) for i, j in es]
        dist = [[0 if i == j else 10 for i in range(9)] for j in range(9)]
        for i, j in es:
            dist[i][j] = dist[j][i] = 1
        for mid in range(9):
            for i in range(9):
                for j in range(9):
                    dist[i][j] = min(dist[i][j], dist[i][mid] + dist[mid][j])
        for kind in kinds:
            v = 0
            depth = 0
            while True:
                used[kind, v] += 1
                r = nodes[kind][v]
                assert int(r["depth"]) == depth
                if r["leaf"]:
                    assert r["leaf"] == name(p)
                    stats[kind, depth] += 1
                    break
                t = int(r["T"])
                m = support(r["edges"])
                boundary = 0
                need = 0
                for j, (x, y) in enumerate(es):
                    if m & (1 << j):
                        boundary ^= ends[j]
                        need = max(need, dist[0][x] + 1 + dist[0][y])
                if kind == "file":
                    assert t == 9 and m.bit_count() == 2
                    yes = boundary == 0 or boundary in ends
                else:
                    assert (kind == "plain" and t == 9) or (kind == "clock" and t in (4, 5, 8))
                    yes = not boundary and need <= t
                v = int(r["yes" if yes else "no"])
                depth += 1
                assert depth <= 15
    for k, n in nodes.items():
        assert len(n) == 1439
        for i, r in enumerate(n):
            assert used[k, i] == int(r["maps"])
            if not r["leaf"]:
                for child in ("yes", "no"):
                    assert used[k, int(r[child])] == int(r[child + "_size"])
    assert stats == {(r["mode"], int(r["depth"])): int(r["maps"]) for r in read("lengths", folder)}
    assert stats["file", 9] == 304 and stats["file", 10] == 416
    print("All 2160 map identifications replayed, including every branch size")


def capacity_barrier(folder):
    """Confirm no depth-10 clock tree by child counts without the search code."""
    from questions import catalogue

    data = catalogue()
    full = (1 << len(MAPS)) - 1
    sets = {n for counts in data.values() for n in counts}
    assert len(sets) == 4753

    def splits(x, cap):
        return {
            (x & y, x & ~y) for y in sets if max((x & y).bit_count(), (x & ~y).bit_count()) <= cap
        }

    def width(x):
        return min(max((x & s).bit_count(), (x & ~s).bit_count()) for s in sets)

    seen = Counter()
    for row in read("ten_limit", folder):
        y = data[support(row["first"])][int(row["t1"])]
        assert int(row["yes"]) == y.bit_count()
        x = max(y, y ^ full, key=int.bit_count)
        assert x.bit_count() == int(row["heavy"]) and width(x) == int(row["least_max_child"])
        item = None
        if row["second"]:
            q = data[support(row["second"])][int(row["t2"])]
            item = x & q, x & ~q
            assert [e.bit_count() for e in item] == [int(row["yes2"]), int(row["no2"])]
            a, b = map(width, item)
            assert max(a, b) > 128
            assert (a, b) == (int(row["least_max_yes"]), int(row["least_max_no"]))
        else:
            assert width(x) > 256
        seen[y, item] += 1
    expect = Counter()
    for pos, neg in splits(full, 512):
        x = max(pos, neg, key=int.bit_count)
        for second in splits(x, 256) or {None}:
            expect[pos, second] += 1
    assert expect == seen and len(seen) == 8
    print("All five admissible first questions and all second splits ruled out at depth ten")


def lift(p):
    """A closed parity mask is fixed by its ten non-tree edges I through R.

    Fill A..H from left to right so incidence at each vertex becomes even.
    """
    import numpy as np

    labels = np.arange(1024, dtype=np.int64)
    parity = np.zeros((9, 1024), dtype=np.int64)
    for j, (u, v) in enumerate(edges(p)[8:]):
        bit = (labels >> j) & 1
        parity[u] ^= bit
        parity[v] ^= bit
    words = labels << 8
    for j in range(8):
        words |= parity[j] << j
        parity[j + 1] ^= parity[j]
    assert not parity[8].any()
    return words


def algebraic_check(folder):
    """Independently verify each minimum via Fourier support of ordinary echoes.

    Positive unnormalised weights mean no cancellation between walks giving
    the same character. Multiplying two signed echoes forms all allowed
    pairs. Intermediate indicator transforms are bounded by 1024 in modulus.
    """
    import numpy as np

    from station import fwht, traces

    data = iter(read("frontier", folder))
    from questions import arriving

    for p in MAPS:
        lifted = lift(p)
        rem = np.array([(ALL ^ int(w)).bit_count() for w in lifted])
        raw = traces(p, T=9)
        cumulative = np.cumsum(raw, axis=1)[:, 1:]
        assert np.max(np.abs(cumulative)) < 2**20
        arms = fwht(cumulative) > 0
        possible = fwht(cumulative**2) > 0
        optimum = np.full((19, 9), -1, dtype=int)
        optimum[18] = 0

        # Transform in the opposite direction. This version lacks the 1/1024.
        def inverse(ind):
            a = ind.astype(np.int64)
            for stride in (512, 256, 128, 64, 32, 16, 8, 4, 2, 1):
                # Pair positions differing in one bit.
                mate = a[np.arange(1024) ^ stride]
                a = mate + np.where((np.arange(1024) & stride)[:, None] > 0, -a, a)
            return a

        values = inverse(possible)
        known = possible
        for b in range(1, 12):
            best = np.where(known, rem[:, None], 19).min(axis=0)
            for i, k in enumerate(best):
                optimum[k:, i] = np.where(optimum[k:, i] < 0, b, optimum[k:, i])
            larger = fwht(inverse(known) * values) > 0
            if np.array_equal(larger, known):
                break
            known = larger
        else:
            raise AssertionError(name(p))
        # Mask indices are 10-bit characters. The closure contains exactly
        # those measurable using unlimited bins and no archived sign.
        assert known[:, -1].all()
        first = {
            int(w): int(t) + 1 for w, t in zip(lifted[1:], known.argmax(axis=1)[1:], strict=True)
        }
        assert first == dict(arriving(p))
        for i in range(9):
            row = next(data)
            assert row["map"] == name(p) and int(row["T"]) == i + 1
            assert int(row["returns"]) == int(arms[:, i].sum())
            assert [int(row[f"k{k}"]) for k in range(19)] == optimum[:, i].tolist(), (name(p), i)
    assert next(data, None) is None
    print("All 123120 map/deadline/archive costs agree with the echo transform")


def compute(folder):
    import atlas
    import calibration
    import fixed
    import noise
    import questions
    import reliability
    import rounds
    import station

    for module in (ring, atlas, station, calibration, noise, questions, fixed, rounds, reliability):
        module.run(folder)


def run():
    if not __debug__:
        raise SystemExit("Keep Python assertions enabled")
    mode = sys.argv[1:]
    if mode == ["--write"]:
        compute(TABLES)
    elif mode not in ([], ["--full"]):
        raise SystemExit("Use python3 check.py [--full|--write]")
    with TemporaryDirectory() as path:
        temp = Path(path)
        if mode == ["--full"]:
            compute(temp)
            assert {f.name for f in temp.glob("*.csv")} == {f.name for f in TABLES.glob("*.csv")}
        else:
            import fixed
            import reliability

            ring.run(temp)
            fixed.run(temp)
            reliability.run(temp)
        for f in temp.glob("*.csv"):
            assert f.read_bytes() == (TABLES / f.name).read_bytes(), f.name
        print(len(list(temp.glob("*.csv"))), "tables regenerated byte for byte")
    plans(TABLES)
    examples(TABLES)
    precision_triples()
    import rounds

    replay(TABLES)
    rounds.replay(TABLES)
    capacity_barrier(TABLES)
    if mode:
        algebraic_check(TABLES)
    if mode == ["--full"]:
        rounds.verify_two()
    if mode != ["--write"]:
        with zipfile.ZipFile(HERE / "experiment.zip") as z:
            assert z.namelist() == ["index.html"]
            assert z.read("index.html") == (HERE / "lab.html").read_bytes()
    print("All witnesses verified")


if __name__ == "__main__":
    run()
