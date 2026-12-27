"""Independent forward wave calculation and exact checks of the published certificates."""

import sys
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import product
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile

import bits
import counts
import matching
import population
from model import HERE, MAPS, NAMES, TABLES, read, records, scale


def forward(p, k):
    """Start from the pulse. No transition matrix or backward row propagation."""
    launch = (1, -2, -1) if k == 2 else (1, 0, 0)
    output = [0] * 3
    for direction in (1, -1):
        a = [launch[i // 3] if i % 3 == 0 else 0 for i in range(9)]
        b = a.copy()
        denominator = 4
        for step in range(1, k + 1):
            # At tick 2 directly apply the rotation twice before shifting.
            for _ in range(2 if step == 2 else 1):
                a, b = (
                    [99 * x - 20 * y for x, y in zip(a, b)],
                    [20 * x + 99 * y for x, y in zip(a, b)],
                )
                denominator *= 101
            u, v = [0] * 9, [0] * 9
            for x in range(9):
                u[(x + direction) % 9] = a[x]
                v[p.index((p[x] + direction) % 9)] = b[x]
            a, b = u, v
        for j in range(3):
            output[j] += a[3 * j] + b[3 * j]
    return tuple(Fraction(z, denominator) * Fraction(97, 100) ** k for z in output)


def audit():
    for k in (2, 3):
        for p, y in zip(MAPS, records(k), strict=True):
            assert forward(p, k) == tuple(v * scale(k) for v in y)
    print("Forward propagation agrees on all 1440 trials")
    h, k = map(counts.tensor, population.CUBES)
    origin = Counter({t: 52 for t, c in h.items() if c < 0})
    origin.update({t: 51 for t, c in k.items() if c < 0})
    origin[0, 92139201, 92139201] = 91
    tables = population.marginal(origin)
    codes = set()
    for m, n in product(range(53), range(52)):
        if m + n > 91:
            continue
        joint = {t: origin[t] + m * h.get(t, 0) + n * k.get(t, 0) for t in h.keys() | k.keys()}
        assert min(joint.values()) >= 0 and sum(joint.values()) == 400
        assert population.marginal(joint) == tables
        codes.add((3 * m - 1600 * n) % 5430)
    assert len(codes) == 2678
    print("2678 distinct histograms, identical pair tables, distinct checksum values")
    # Evaluate the published left relation by propagating each unit vector.
    rows = read("wave_witness")
    p = MAPS[NAMES.index(rows[0]["pairing"])]
    w = {(int(t["port"]), int(t["tick"])): int(t["weight"]) for t in rows}
    assert w[0, 3] == 0
    for s in range(36):
        d = 1 if s < 18 else -1
        state = {(s // 9 % 2, s % 9): 1}
        v = 0
        for i in range(12):
            new = defaultdict(int)
            for (lane, x), amplitude in state.items():
                if x % 3 == 0:
                    v += w[x // 3, i] * amplitude * 97**i * 10100 ** (11 - i)
                new[0, (x + d) % 9] += amplitude * (-20 if lane else 99)
                new[1, p.index((p[x] + d) % 9)] += amplitude * (99 if lane else 20)
            state = new
        assert v == 0
    dist = Fraction(abs(w[0, 4]), sum(map(abs, w.values())))
    assert dist == max(Fraction(int(t["num"]), int(t["den"])) for t in read("wave_pulses"))
    print("36 unit waves annihilated, sharp radius", float(dist))
    with ZipFile(HERE / "experiment.zip") as z:
        assert (
            z.namelist() == ["index.html"]
            and z.read("index.html") == (HERE / "lab.html").read_bytes()
        )


def compute(folder, full):
    for module in matching, population, counts, bits:
        module.run(folder)
    if full:
        import lifts
        import waves

        for module in lifts, waves:
            module.run(folder)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O")
    if sys.argv[1:] == ["--write"]:
        compute(TABLES, True)
    elif sys.argv[1:] in ([], ["--full"]):
        full = sys.argv[1:] == ["--full"]
        with TemporaryDirectory() as tmp:
            compute(Path(tmp), full)
            tested = sorted(Path(tmp).glob("*.csv"))
            for p in tested:
                assert p.read_bytes() == (TABLES / p.name).read_bytes(), p.name
            assert len(tested) == (20 if full else 13)
            if full:
                assert {p.name for p in tested} == {p.name for p in TABLES.glob("*.csv")}
            print(len(tested), "CSV files reproduced byte for byte")
    else:
        raise SystemExit("Usage: python3 check.py [--full|--write]")
    audit()
