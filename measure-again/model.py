"""Nine sites, two labelled tracks. A sign attaches to an undirected edge."""

import csv
from fractions import Fraction as Q
from itertools import permutations
from pathlib import Path

HERE = Path(__file__).resolve().parent
TABLES = HERE / "tables"
MAPS = tuple((0, a, b, 3, c, d, 6, e, f) for a, b, c, d, e, f in permutations((1, 2, 4, 5, 7, 8)))
LETTERS = "ABCDEFGHIJKLMNOPQR"
ALL = (1 << 18) - 1
LEFT, RIGHT = "024318657", "048357612"
IDENTITY, SWAP = "084327651", "087354621"
R = Q(97, 100)


def save(folder, name, header, rows):
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / (name + ".csv")).open("w", newline="", encoding="utf-8") as f:
        out = csv.writer(f, lineterminator="\n")
        keys = header.split()
        out.writerow(keys)
        for row in rows:
            assert len(row) == len(keys), (name, row)
            out.writerow(row)


def read(name, folder=TABLES):
    with (folder / (name + ".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def name(p):
    return "".join(map(str, p))


def edges(p):
    # A-I go from upper j to j+1. J-R go from lower j to j+1.
    # Positions are always expressed in upper coordinates.
    upper = [(i, (i + 1) % 9) for i in range(9)]
    return upper + [(p.index(i), p.index(j)) for i, j in upper]


def adj(p):
    out = [[] for _ in range(9)]
    for i, (u, v) in enumerate(edges(p)):
        out[u].append((v, i))
        out[v].append((u, i))
    return out


def support(word):
    """Edges with odd multiplicity. A dot denotes an empty path."""
    s = 0
    for ch in word:
        if ch != ".":
            s ^= 1 << LETTERS.index(ch)
    return s


def letters(mask):
    return "".join(ch for j, ch in enumerate(LETTERS) if mask >> j & 1) or "."


def walk(p, word):
    """Return the vertex itinerary and check that each step is possible."""
    es = edges(p)
    vertices = [0]
    for ch in word:
        if ch != ".":
            u, v = es[LETTERS.index(ch)]
            last = vertices[-1]
            assert last in (u, v)
            vertices.append(u + v - last)
    assert vertices[-1] == 0
    return name(vertices)


def sign(neg, mask=ALL):
    return (-1) ** ((neg & mask).bit_count())


def ceildiv(m, n):
    return (m + n - 1) // n
