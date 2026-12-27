"""Exact pair marginals for the third-tick pulse. Standard library only."""

from collections import Counter, defaultdict
from fractions import Fraction as Q
from itertools import product

from model import MAPS, NAMES, TABLES, join, records, save, scale

CUBES = (
    ((-31799180, 0), (80952011, 92139201), (80952011, 92139201)),
    ((8596780, 0), (99565991, 92139201), (99565991, 92139201)),
)
BITS = tuple(product(range(2), repeat=3))


def edges(v):
    # Label an edge by the omitted station. Flip all XZ rows of the oriented
    # boundary once so the three marginal sums can all use positive signs.
    x, y, z = v
    return ((0, y, z), (1, x, z), (2, x, y))


def marginal(weights):
    sums = Counter()
    for v, w in weights.items():
        for e in edges(v):
            sums[e] += w
    return {e: w for e, w in sums.items() if w}


def links(faces):
    """Label each vertex in each link by its connected component."""
    graph = defaultdict(set)
    stars = defaultdict(lambda: defaultdict(set))
    for v in faces:
        for i, a, b in edges(v):
            j, k = (1, 0, 0)[i], (2, 2, 1)[i]
            for g in (graph, stars[i, v[i]]):
                g[j, a].add((k, b))
                g[k, b].add((j, a))

    def components(g):
        labels = {}
        for root in sorted(g):
            if root in labels:
                continue
            labels[root] = root
            stack = [root]
            while stack:
                for w in g[stack.pop()]:
                    if w not in labels:
                        labels[w] = root
                        stack.append(w)
        return labels

    assert len(graph) == 189 and len(set(components(graph).values())) == 1
    return {key: components(g) for key, g in stars.items()}


def separates(components, v, i):
    # Two different components give a pair of indicator functions that
    # agree on every true face incident to (i,v[i]) but disagree on v.
    c = components[i, v[i]]
    j, k = (i + 1) % 3, (i + 2) % 3
    return int(c[j, v[j]] != c[k, v[k]])


def peel(faces):
    """Synchronously remove faces with a free edge, a unit integer pivot."""
    left = set(faces)
    removed = {}
    sizes = []
    while left:
        degree = Counter(e for v in left for e in edges(v))
        cut = {v for v in left if any(degree[e] == 1 for e in edges(v))}
        if not cut:
            break
        sizes.append(len(cut))
        removed.update(dict.fromkeys(cut, len(sizes)))
        left -= cut
    return removed, sizes, left


def corner(box, bits):
    return tuple(axis[b] for axis, b in zip(box, bits, strict=True))


def cycle(box):
    return {corner(box, bits): (-1) ** sum(bits) for bits in BITS}


def kernel(faces):
    rounds, sizes, core = peel(faces)
    assert sizes == [329, 51, 7, 2]
    a, b = (cycle(box) for box in CUBES)
    assert set(a) | set(b) == core and len(core) == 15
    assert set(a) & set(b) == {(0, 92139201, 92139201)}
    assert not marginal(a) and not marginal(b)
    # Removing one private face per cycle leaves 402 independent columns
    # with a unimodular minor. The two cycles are therefore an integral basis.
    markers = {corner(box, (0, 0, 0)) for box in CUBES}
    assert not peel(faces - markers)[2]
    return (a, b), rounds


def signed_fill(hole, faces):
    """Seven true corners give one signed lift of the missing corner."""
    for opposite in sorted(faces):
        if any(a == b for a, b in zip(hole, opposite, strict=True)):
            continue
        box = tuple(zip(hole, opposite, strict=True))
        lift = {v: -w for v, w in cycle(box).items() if v != hole}
        if lift.keys() <= faces:
            assert marginal(lift) == marginal({hole: 1})
            return box, lift
    raise AssertionError(hole)


def eliminate(rows):
    # Fourier-Motzkin for nonnegative affine expressions, eliminating
    # their last coefficient by combining every lower and upper bound.
    out = {r[:-1] for r in rows if not r[-1]}
    for a in rows:
        if a[-1] > 0:
            for b in rows:
                if b[-1] < 0:
                    out.add(
                        tuple(a[-1] * y - b[-1] * x for x, y in zip(a[:-1], b[:-1], strict=True))
                    )
    return out


def capacity(counts, lift, cycles):
    # m + lambda * lift + s * a + t * b >= 0, lambda = 720*alpha/(1-alpha).
    a, b = cycles
    rows = {(m, lift.get(v, 0), a.get(v, 0), b.get(v, 0)) for v, m in counts.items()}
    without_t = eliminate(rows)
    projected = eliminate(without_t)
    maximum = min(Q(m, -w) for m, w in projected if w < 0)
    s = max(-(m + maximum * w) / p for m, w, p in without_t if p > 0)
    t = max(-(m + maximum * w + s * p) / q for m, w, p, q in rows if q > 0)
    assert all(m + maximum * w + s * p + t * q >= 0 for m, w, p, q in rows)
    return maximum / (maximum + 720), maximum, s, t


def check_moments(cycles):
    # Degree <= 3 adds at most XYZ. These two mixed moments resolve both cycles.
    def mixed(weights, i):
        return sum(w * x**i * y * z for (x, y, z), w in weights.items())

    c, d = [mixed(w, 1) for w in cycles]
    a, b = [mixed(w, 2) for w in cycles]
    assert (a, b) == (-31799180 * c, 8596780 * d) and c * b != d * a


def coding(cycles):
    # Only the three sorted levels per axis seen on the two cycles matter.
    # The five words are all partitions of three labels, up to renaming.
    levels = [sorted(set(CUBES[0][i] + CUBES[1][i])) for i in range(3)]
    words = ("000", "001", "010", "011", "012")
    report = []
    for codes in product(words, repeat=3):
        enc = [dict(zip(axis, code, strict=True)) for axis, code in zip(levels, codes, strict=True)]
        images = []
        for w in cycles:
            sums = Counter()
            for v, n in w.items():
                sums[tuple(enc[i][v[i]] for i in range(3))] += n
            images.append({k: x for k, x in sums.items() if x})
        a, b = images
        rank = int(bool(a or b))
        if a and b:
            keys = a.keys() | b.keys()
            rank += any(
                a.get(i, 0) * b.get(j, 0) != a.get(j, 0) * b.get(i, 0) for i in keys for j in keys
            )
        bits = sum((len(set(code)) - 1).bit_length() for code in codes)
        report.append((*codes, int("010" not in codes), bits, rank))
    good = [r for r in report if r[-1] == 2]
    assert min(r[-2] for r in good) == 4 and min(r[-2] for r in good if r[-3]) == 6
    return report


def run(folder=TABLES):
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    assert len(MAPS) == len(NAMES) == 720
    assert scale(3) == Q(97, 100) ** 3 / (2 * 101**4)
    by_face = defaultdict(list)
    for name, v in zip(NAMES, records(3), strict=True):
        by_face[v].append(name)
    counts = Counter(records(3))
    faces = set(counts)
    assert len(faces) == 404 and sum(counts.values()) == 720
    assert [len({v[i] for v in faces}) for i in range(3)] == [19, 85, 85]
    witnesses = defaultdict(list)
    for name, v in zip(NAMES, records(3), strict=True):
        for e in edges(v):
            witnesses[e].append(name)
    assert [sum(e[0] == i for e in witnesses) for i in range(3)] == [333, 234, 234]
    components = links(faces)
    cycles, rounds = kernel(faces)
    check_moments(cycles)
    save(
        folder,
        "population",
        "x y z maps first peel kernel1 kernel2",
        [
            (*v, counts[v], by_face[v][0], rounds.get(v, 0), *(w.get(v, 0) for w in cycles))
            for v in sorted(faces)
        ],
    )
    save(
        folder,
        "cubes",
        "cube bits x y z sign first maps",
        [
            (i + 1, "".join(map(str, b)), *v, w[v], by_face[v][0], counts[v])
            for i, w in enumerate(cycles)
            for b in BITS
            for v in [corner(CUBES[i], b)]
        ],
    )
    tables = coding(cycles)
    save(folder, "coding", "x_code y_code z_code ordered bits rank", tables)

    missing = sorted(join(faces) - faces)
    assert len(missing) == 520 and all(sum(v) % 2 == 0 for v in missing)
    holes, boxes, caps = [], [], Counter()
    for i, v in enumerate(missing, 1):
        detected = tuple(separates(components, v, k) for k in range(3))
        if any(detected):
            alpha = Q(0)
            limit, s, t = 0, "", ""
        else:
            box, lift = signed_fill(v, faces)
            alpha, limit, s, t = capacity(counts, lift, cycles)
            for b in BITS[1:]:
                w = corner(box, b)
                boxes.append((i, "".join(map(str, b)), *w, lift[w], by_face[w][0], counts[w]))
        caps[alpha] += 1
        holes.append(
            (i, *v, *(witnesses[e][0] for e in reversed(edges(v))), *detected, alpha, limit, s, t)
        )
    assert [sum(r[i] for r in holes) for i in (7, 8, 9)] == [332, 387, 387]
    assert len(boxes) == 19 * 7
    assert caps == {Q(0): 501, Q(1, 721): 1, Q(1, 181): 10, Q(1, 145): 8}
    h = (-11601200, 72697201, 72697201)
    assert next(r[10] for r in holes if r[1:4] == h) == Q(1, 721)
    assert witnesses[2, h[0], h[1]] == ["072348615"]
    assert len(witnesses[0, h[1], 84298401]) == 2
    assert records(3)[NAMES.index("072348615")][2] == 84298401
    save(
        folder,
        "holes",
        "id x y z xy_map xz_map yz_map link_x link_y link_z alpha_max lambda_max s t",
        holes,
    )
    save(folder, "boxes", "id bits x y z weight first maps", boxes)
    print("Population: 404 faces, 520 holes, 501 link witnesses, 19 signed fills.")
    print("Contamination caps:", {str(k): v for k, v in sorted(caps.items())})
    print("Codes retaining both directions:", sum(t[-1] == 2 for t in tables), "of", len(tables))


if __name__ == "__main__":
    run()
