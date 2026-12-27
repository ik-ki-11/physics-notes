"""Identify the wiring from feasibility questions, never from a sign reading.

A bit in a subset of the 720 wirings is one complete wiring. A bit in an
18-bit edge mask is an edge. The two uses are separated in the functions below.
All deadlines >=9 give identical unrestricted-bin feasibility for every target.
"""

from collections import Counter, deque
from functools import lru_cache
from itertools import combinations

from model import ALL, MAPS, TABLES, adj, edges, letters, name, save

WORLD = (1 << len(MAPS)) - 1
TIMES = tuple(range(2, 10))
SCHEDULE = (4, 5, 8)


def costs(p):
    """Shortest time to include each labelled edge in a round trip."""
    graph = adj(p)
    d = [None] * 9
    d[0] = 0
    todo = deque([0])
    while todo:
        i = todo.popleft()
        for u, _ in graph[i]:
            if d[u] is None:
                d[u] = d[i] + 1
                todo.append(u)
    return [d[i] + 1 + d[j] for i, j in edges(p)]


def cycles(p):
    """Parametrise the cycle space by the signs on edges off the tree A..H."""
    masks = [0]
    for j, (a, b) in enumerate(edges(p)[8:], 8):
        # The tree path from a to b is the interval of edges [min(a,b),max(a,b)).
        cycle = (1 << j) | abs((1 << a) - (1 << b))
        masks += [m ^ cycle for m in masks]
    assert len(masks) == 1024
    return masks


def arriving(p):
    """Group all 1023 nonempty feasible targets by their first possible time."""
    layer = [0] * 10
    for i, t in enumerate(costs(p)):
        layer[t] |= 1 << i
    forbidden = ALL
    remaining = cycles(p)[1:]
    for t in TIMES:
        forbidden ^= layer[t]
        blocked = []
        for mask in remaining:
            if mask & forbidden:
                blocked.append(mask)
            else:
                yield mask, t
        remaining = blocked
    assert not remaining


def catalogue():
    """One 720-bit column per product and deadline. Remove constant products later."""
    data = {}
    for i, p in enumerate(MAPS):
        for m, t in arriving(p):
            if m not in data:
                data[m] = [0] * 10
            data[m][t] |= 1 << i
    for row in data.values():
        for t in TIMES:
            row[t] |= row[t - 1]
    assert len(data) == 14783
    return {m: data[m] for m in sorted(data, key=lambda m: (m.bit_count(), m))}


def columns(data, times):
    """Keep just one name per distinct nonconstant yes-set."""
    res = {}
    for m, row in data.items():
        for t in times:
            y = row[t]
            if 0 < y < WORLD:
                res.setdefault(y, (m, t))
    return res


def pairs(data):
    """The optional single archive cell can complete a two-edge question."""
    cols = {}
    for i, j in combinations(range(18), 2):
        m = (1 << i) | (1 << j)
        y = 0
        for e in [0] + [1 << b for b in range(18)]:
            if (m ^ e) in data:
                y |= data[m ^ e][9]
        if 0 < y < WORLD and (y not in cols or m < cols[y][0]):
            cols[y] = (m, 9)
    return {s: cols[s] for s in sorted(cols, key=lambda a: cols[a])}


def partitions(data):
    """Count possible maps after *all* questions up to a given deadline."""
    cells = [WORLD]
    for t in range(1, 10):
        for col in {row[t] for row in data.values() if row[t]}:
            if len(cells) == 720:
                break
            cells = [v for g in cells for v in (g & col, g & ~col) if v]
        sizes = [v.bit_count() for v in cells]
        # The filtration is nested as a sequence of vector spaces. Here we count
        # answers to the whole menu through t, not just tests at the final tick.
        yield t, len(cells), sizes.count(1), max(sizes)


class Search:
    """Exact binary decision trees. No heuristic removes an eligible partition."""

    def __init__(self, questions):
        self.cols = questions
        self.order = sorted(questions, key=int.bit_count, reverse=True)
        self.solve = lru_cache(maxsize=None)(self._solve)

    def choices(self, x, depth):
        n = x.bit_count()
        cap = 1 << (depth - 1)
        parts = {}
        for y in self.order:
            if y.bit_count() < n - cap:
                break
            z = x & y
            if z == 0 or z == x or x ^ z in parts:
                continue
            if max(z.bit_count(), n - z.bit_count()) <= cap:
                parts.setdefault(z, y)
        # Try balanced questions first; try both answers and backtrack on failure.
        return sorted(
            parts.items(),
            key=lambda pair: (abs(n - 2 * pair[0].bit_count()), self.cols[pair[1]][0].bit_count()),
        )

    def _solve(self, x, depth):
        if x.bit_count() == 1:
            return x.bit_length() - 1
        if x.bit_count() > 1 << depth:
            return None
        for z, y in self.choices(x, depth):
            big, small = sorted([z, x ^ z], key=int.bit_count, reverse=True)
            a = self.solve(big, depth - 1)
            if a is None:
                continue
            b = self.solve(small, depth - 1)
            if b is not None:
                return (y, a, b) if big == z else (y, b, a)
        return None

    def hardest_size(self, x):
        return min(max((x & y).bit_count(), (x & ~y).bit_count()) for y in self.order)


def clock_proof(data):
    """Short certificate ruling out ten queries even with every clock setting."""
    questions = columns(data, TIMES)
    assert len(questions) == 4751
    s = Search(questions)
    assert s.solve(WORLD, 10) is None
    roots = s.choices(WORLD, 10)
    assert len(roots) == 5
    rows = []
    for _, y in roots:
        m, t = questions[y]
        heavy = max(y, y ^ WORLD, key=int.bit_count)
        start = (letters(m), t, y.bit_count(), heavy.bit_count(), s.hardest_size(heavy))
        candidates = s.choices(heavy, 9)
        if not candidates:
            assert start[-1] > 256
            rows.append((*start, "", "", 0, 0, 0, 0))
        for z, q in candidates:
            r, h = questions[q]
            u, v = s.hardest_size(z), s.hardest_size(heavy ^ z)
            assert max(u, v) > 128
            rows.append((*start, letters(r), h, z.bit_count(), (heavy ^ z).bit_count(), u, v))
    assert len(rows) == 8
    return rows


def unlimited():
    """Try upper site i against lower j by walking the two short arcs from 0."""

    def arc(j):
        return (1 << j) - 1 if j <= 4 else (1 << 9) - (1 << j)

    questions = {}
    order = []
    for i in (1, 2, 4, 5, 7, 8):
        for j in (1, 2, 4, 5, 7, 8):
            y = sum(1 << k for k, p in enumerate(MAPS) if p[i] == j)
            questions[y] = (arc(i) | (arc(j) << 9), 9)
            order.append(y)

    def refine(x):
        if x.bit_count() == 1:
            return x.bit_length() - 1
        y = next(y for y in order if 0 < x & y < x)
        return y, refine(x & y), refine(x & ~y)

    return questions, refine(WORLD)


def flatten(mode, questions, tree):
    """A preorder list with explicit yes/no child IDs and a unique map per leaf."""
    rows = []
    lengths = Counter()

    def visit(a, x, depth):
        slot = len(rows)
        rows.append(None)
        if isinstance(a, int):
            assert x == 1 << a
            lengths[depth] += 1
            rows[slot] = (mode, slot, depth, 1, "", "", 0, 0, "", "", name(MAPS[a]))
        else:
            y, yes, no = a
            m, t = questions[y]
            u, v = x & y, x & ~y
            l = visit(yes, u, depth + 1)
            r = visit(no, v, depth + 1)
            rows[slot] = (
                mode,
                slot,
                depth,
                x.bit_count(),
                letters(m),
                t,
                u.bit_count(),
                v.bit_count(),
                l,
                r,
                "",
            )
        return slot

    visit(tree, WORLD, 0)
    assert len(rows) == 1439 and len({v[-1] for v in rows if v[-1]}) == 720
    return rows, sorted(lengths.items())


def menus(data):
    """No fixed pair of deadlines admits depth 11. Classify all triples as well."""
    good = []
    for r in (2, 3):
        for opts in combinations(TIMES, r):
            if opts[-1] < 8:
                yield " ".join(map(str, opts)), "twins", 0
                continue
            s = Search(columns(data, opts))
            ok = s.solve(WORLD, 11) is not None
            if ok:
                good.append(opts)
            yield " ".join(map(str, opts)), "tree", int(ok)
            s.solve.cache_clear()
    assert good == [SCHEDULE, (4, 5, 9)]


def run(folder=TABLES):
    data = catalogue()
    assert len(columns(data, [9])) == 461
    counts = list(partitions(data))
    assert counts[-3][1] == 716 and counts[-2][1] == 720
    save(folder, "capabilities", "deadline classes singletons largest", counts)
    save(
        folder,
        "ten_limit",
        "first t1 yes heavy least_max_child second t2 yes2 no2 least_max_yes least_max_no",
        clock_proof(data),
    )
    save(folder, "clocks", "times method depth11", menus(data))
    allrows = []
    depths = []
    for mode, d in (("plain", 15), ("clock", 11), ("file", 10)):
        if mode == "plain":
            questions, tree = unlimited()
            assert all(data[m][t] == col for col, (m, t) in questions.items())
        else:
            questions = columns(data, SCHEDULE) if mode == "clock" else pairs(data)
            tree = Search(questions).solve(WORLD, d)
        assert tree is not None
        rows, levels = flatten(mode, questions, tree)
        assert levels[-1][0] == d
        if mode == "file":
            assert len(questions) == 69 and levels == [(9, 304), (10, 416)]
            assert rows[0][4] == "AJ" and rows[0][6:8] == (336, 384)
        allrows += rows
        depths.extend((mode, t, n) for t, n in levels)
        print(mode, len(questions), "branches available to this construction", levels, flush=True)
    save(folder, "trees", "mode node depth maps edges T yes_size no_size yes no leaf", allrows)
    save(folder, "lengths", "mode depth maps", depths)


if __name__ == "__main__":
    run()
