"""Exact cold-start cost of all 720 labelled double rings. Standard library."""

from collections import Counter, defaultdict

from model import (
    ALL,
    LEFT,
    LETTERS,
    MAPS,
    RIGHT,
    TABLES,
    adj,
    edges,
    letters,
    name,
    save,
    support,
    walk,
)


def access_time(p):
    graph = adj(p)
    dist = [10] * 9
    dist[0] = 0
    for t in range(1, 9):
        for j in range(9):
            if dist[j] == t - 1:
                for i, _ in graph[j]:
                    dist[i] = min(dist[i], t)
    return max(dist[u] + dist[v] + 1 for u, v in edges(p))


def paths(p):
    """All distinct sign products returning by each deadline, including a reference.

    At each vertex keep only the first word for each support. A shorter prefix
    can wait. Appending the same suffix therefore cannot uncover a lost mask.
    """
    graph = adj(p)
    frontier = {(0, 0): ""}
    seen = set(frontier)
    at_home = {0: "."}
    for t in range(1, 10):
        nxt = {}
        for (j, s), word in frontier.items():
            for i, idx in graph[j]:
                new = (i, s ^ (1 << idx))
                if new in seen:
                    continue
                seen.add(new)
                nxt[new] = word + LETTERS[idx]
                if not i:
                    at_home[new[1]] = nxt[new]
        frontier = nxt
        yield t, dict(at_home)


def records(t, paths_at_t):
    """Yield (number of path pairs, minimum raw cells still needed, witness).

    A path paired with itself contributes the empty set. Therefore all sets
    attainable with <=2b arms remain available at b+1. At a fixed point no
    number of further pairs can improve the answer.
    """
    yield 0, 18, ()
    if t == 9:
        assert support("ABCDEFGHI") in paths_at_t and support("JKLMNOPQR") in paths_at_t
        yield 1, 0, ("ABCDEFGHI", "JKLMNOPQR")
        return
    options = sorted(paths_at_t)
    pool = {0: ()}
    old = 18
    for count in range(1, 23):
        enlarged = {}
        for s, history in pool.items():
            for m in options:
                u = s ^ m
                if u not in enlarged:
                    enlarged[u] = history + (paths_at_t[m],)
        stable = len(enlarged) == len(pool)
        pool = enlarged
        if count % 2 == 0 or ALL in pool or stable:
            best = max(pool, key=int.bit_count)
            residual = 18 - best.bit_count()
            if residual < old:
                route = pool[best]
                yield (count + 1) // 2, residual, route + (".",) * (count % 2)
                old = residual
            if not residual or stable:
                return
    raise AssertionError("Closed masks span at most ten dimensions")


def verify(p, t, b, left, route):
    assert len(route) == 2 * b
    residual = ALL
    for word in route:
        assert len(walk(p, word)) - 1 <= t
        residual ^= support(word)
    assert residual.bit_count() == left
    return letters(residual)


def run(folder=TABLES):
    forecasts = []
    plans = []
    pair_routes = []
    hist = defaultdict(Counter)
    times = Counter()
    signatures = set()
    focus = {}
    for p in MAPS:
        label = name(p)
        first = access_time(p)
        times[first] += 1
        sig = []
        for t, words in paths(p):
            if label in (LEFT, RIGHT) and t == 5:
                for mask, word in sorted(words.items()):
                    pair_routes.append((label, word, walk(p, word), letters(mask), mask))
            choices = list(records(t, words))
            assert (choices[-1][1] == 0) == (t >= first)
            for b, k, route in choices:
                leftover = verify(p, t, b, k, route)
                plans.append((label, t, b, k, leftover, " ".join(route)))
            costs = []
            for k in range(19):
                b = next((b for b, left, _ in choices if left <= k), -1)
                costs.append(b)
                hist[t, k][b] += 1
            forecasts.append((label, t, len(words), first, *costs))
            if t == 5 and label in (LEFT, RIGHT):
                focus[label] = costs
            sig.extend(costs)
        signatures.add(tuple(sig))
    assert focus[LEFT] == [3] * 4 + [2] * 4 + [1] * 10 + [0]
    assert focus[RIGHT] == [4] * 2 + [3] + [2] * 5 + [1] * 10 + [0]
    assert times == {5: 408, 6: 208, 7: 88, 8: 8, 9: 8}
    assert hist[5, 0] == {-1: 312, 3: 264, 4: 144}
    assert hist[5, 3] == {-1: 312, 2: 196, 3: 212}
    assert hist[6, 0] == {-1: 104, 2: 568, 3: 48}
    assert hist[7, 0] == {-1: 16, 2: 696, 3: 8}
    assert hist[8, 0] == {-1: 8, 2: 712} and hist[9, 0] == {1: 720}
    assert len(signatures) == 124
    save(
        folder,
        "frontier",
        "map T returns first_zero_archive " + " ".join(f"k{i}" for i in range(19)),
        forecasts,
    )
    save(folder, "plans", "map T b k archive arms", plans)
    save(folder, "returns", "map word vertices odd_edges mask", pair_routes)
    save(
        folder,
        "distribution",
        "T k b maps",
        [(t, k, b, count) for (t, k), d in sorted(hist.items()) for b, count in sorted(d.items())],
    )
    print(
        "Cold-start maps",
        len(MAPS),
        "distinct budgets",
        len(signatures),
        "first usable deadlines",
        dict(sorted(times.items())),
    )


if __name__ == "__main__":
    run()
