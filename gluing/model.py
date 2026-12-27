"""Integer propagation on the two oriented tracks. Only the standard library."""

import csv
from fractions import Fraction
from functools import lru_cache
from itertools import permutations
from math import prod
from pathlib import Path

HERE = Path(__file__).resolve().parent
TABLES = HERE / "tables"
MAPS = tuple((0, a, b, 3, c, d, 6, e, f) for a, b, c, d, e, f in permutations((1, 2, 4, 5, 7, 8)))
NAMES = tuple("".join(map(str, p)) for p in MAPS)
ORDINARY = (99, 20, 101)
TWICE = (9401, 3960, 10201)
SIMPLE = (1, -2, -1)


def save(folder, name, header, records):
    folder.mkdir(exist_ok=True, parents=True)
    with (folder / (name + ".csv")).open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(header.split())
        writer.writerows(records)


def read(name, folder=TABLES):
    with (folder / (name + ".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def schedule(k, switch=0):
    """Tick 1 is the first rotation. Zero means no double turn."""
    return tuple(TWICE if t == switch else ORDINARY for t in range(1, k + 1))


def dot(u, v):
    return sum(x * y for x, y in zip(u, v, strict=True))


def row(p, steps, j):
    """Propagate 2 C_j^T backwards with the *transposed* integer steps."""
    plus = [int(i == 3 * j) for i in range(9)] * 2
    minus = plus[:]
    for c, s, _ in reversed(steps):
        for direction, wave in ((1, plus), (-1, minus)):
            a = [wave[(x + direction) % 9] for x in range(9)]
            b = [wave[9 + p.index((p[x] + direction) % 9)] for x in range(9)]
            wave[:] = [c * x + s * y for x, y in zip(a, b)] + [c * y - s * x for x, y in zip(a, b)]
    return tuple(plus[j] + minus[j] + plus[j + 9] + minus[j + 9] for j in (0, 3, 6))


@lru_cache(None)
def rows(k, switch=0, j=0):
    """Integer rows and their common denominator, including damping and both 1/2s."""
    if switch < 1 or switch > k:
        switch = 0
    steps = schedule(k, switch)
    f = 97**k
    scale = 4 * 100**k * prod(h for _, _, h in steps)
    return tuple(tuple(f * v for v in row(p, steps, j)) for p in MAPS), scale


def matrix(p):
    """36 by 36 integer step, forward. Channels ordered +upper,+lower,-upper,-lower."""
    t = [[0] * 36 for _ in range(36)]
    for direction, offset in ((1, 0), (-1, 18)):
        for i in range(9):
            x = offset + (i + direction) % 9
            y = offset + 9 + p.index((p[i] + direction) % 9)
            t[x][i + offset], t[x][i + offset + 9] = 99, -20
            t[y][i + offset], t[y][i + offset + 9] = 20, 99
    return t


def ports():
    return [[int(k % 9 == j * 3) for k in range(36)] for j in range(3)]


def units(k):
    """Common integer factor removed from the three signed amplitudes."""
    return {2: 97**2 * 3960, 3: 2 * 97**3}[k]


def scale(k):
    return Fraction(units(k), rows(k, 2, 0)[1])


@lru_cache(None)
def records(k):
    u = {2: SIMPLE, 3: (1, 0, 0)}[k]
    data = zip(*(rows(k, 2, j)[0] for j in range(3)), strict=True)
    values = tuple(tuple(dot(a, u) for a in group) for group in data)
    assert all(v % units(k) == 0 for group in values for v in group)
    return tuple(tuple(v // units(k) for v in group) for group in values)


def join(triples):
    xy = {(x, y) for x, y, z in triples}
    xz = {(x, z) for x, y, z in triples}
    yz = {(y, z) for x, y, z in triples}
    return {(x, y, z) for x, y in xy for w, z in xz if w == x and (y, z) in yz}
