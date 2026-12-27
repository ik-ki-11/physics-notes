"""A fixed questionnaire of two-edge products: 18 suffice and 17 cannot.

No optimisation library is required. Each question allows the lab one archive
entry. A pair of edges passes iff it is parallel or can complete a triangle.
The reply depends on the wiring, never on the sign assignment.
"""

from itertools import combinations

from model import MAPS, TABLES, edges, letters, name, save

QUESTIONNAIRE = [
    "BC",
    "DE",
    "EF",
    "GH",
    "AJ",
    "JK",
    "DL",
    "KL",
    "CM",
    "DM",
    "FO",
    "GO",
    "NO",
    "FP",
    "GP",
    "PQ",
    "IR",
    "QR",
]


def positions(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def direct_tests():
    """Compute all yes-sets using only incidence at the two queried edges."""
    boundary = [[(1 << i) | (1 << j) for i, j in edges(p)] for p in MAPS]
    full = (1 << len(MAPS)) - 1
    answers = {}
    for i, j in combinations(range(18), 2):
        yes = sum(1 << k for k, e in enumerate(boundary) if e[i] == e[j] or (e[i] ^ e[j]) in e)
        question = (1 << i) | (1 << j)
        if yes and yes != full:
            answers[yes] = min(answers.get(yes, question), question)
    assert len(answers) == 69
    cols = sorted(answers, key=answers.get)
    names = [letters(answers[t]) for t in cols]
    codes = [sum(1 << i for i, col in enumerate(cols) if col >> j & 1) for j in range(720)]
    return names, codes


def small_obstacles(codes):
    """Keep selected necessary constraints only. A lower bound stays valid."""
    seen = {}
    for i, j in combinations(range(len(codes)), 2):
        diff = codes[i] ^ codes[j]
        assert diff
        if diff.bit_count() <= 9:
            seen.setdefault(diff, (i, j))
    assert len(seen) == 1961
    minimal = {}
    for m in sorted(seen, key=lambda x: (x.bit_count(), x)):
        if not any(u & m == u for u in minimal):
            minimal[m] = seen[m]
    assert len(minimal) == 887
    return minimal


def can_hit(masks, n, limit):
    """Decide if at most limit columns hit all the listed nonempty row masks.

    State: live is a bitset of still unsatisfied rows. Banned columns are
    unavailable. sizes[d] contains the rows with d non-banned columns.
    Exactly one branch is considered for each possible first chosen column
    of the selected row. No bound uses floating point or solver tolerances.
    """
    # Static order makes small and frequent constraints convenient to try first.
    score = [sum(1024 >> m.bit_count() for m in masks if m >> j & 1) for j in range(n)]
    order = sorted(range(n), key=lambda j: -score[j])
    rows = sorted(masks, key=lambda m: (m.bit_count(), -sum(score[j] for j in positions(m))))
    cover = [sum(1 << i for i, m in enumerate(rows) if m >> j & 1) for j in order]
    options = [sum(1 << k for k, j in enumerate(order) if m >> j & 1) for m in rows]
    overlap = []
    for m in options:
        conflict = 0
        for j in positions(m):
            conflict |= cover[j]
        overlap.append(conflict)
    width = max(m.bit_count() for m in options)
    sizes = tuple(
        sum(1 << i for i, m in enumerate(options) if m.bit_count() == d) for d in range(width + 1)
    )
    visits = 0

    def solve(live, ban, k, buckets):
        nonlocal visits
        visits += 1
        if not live:
            return True
        if k == 0 or live & buckets[0]:
            return False
        unit = live & buckets[1]
        if unit:
            required = options[(unit & -unit).bit_length() - 1] & ~ban
            assert required.bit_count() == 1
            return solve(live & ~cover[required.bit_length() - 1], ban, k - 1, buckets)
        # Branch on a smallest available row.
        group = next(live & g for g in buckets[2:] if live & g)
        first = (group & -group).bit_length() - 1
        # A greedy collection of mutually disjoint original rows. More than
        # k of them cannot be hit, since each needs its own column.
        rest = live & ~overlap[first]
        for _ in range(k - 1):
            if not rest:
                break
            rest &= ~overlap[(rest & -rest).bit_length() - 1]
        if rest:
            return False
        choices = options[first] & ~ban
        while choices:
            bit = choices & -choices
            hit = cover[bit.bit_length() - 1]
            if solve(live & ~hit, ban, k - 1, buckets):
                return True
            # In all subsequent branches the preceding choice is forbidden.
            choices ^= bit
            ban |= bit
            if choices:
                # Rows containing bit move down one bucket. Other rows stay.
                buckets = tuple(
                    (u & ~hit) | (v & hit) for u, v in zip(buckets, buckets[1:] + (0,), strict=True)
                )
        return False

    possible = solve((1 << len(rows)) - 1, 0, limit, sizes)
    return possible, visits


def run(folder=TABLES):
    names, codes = direct_tests()
    selected = [names.index(t) for t in QUESTIONNAIRE]
    assert len(set(selected)) == len(selected) == 18
    words = ["".join(str((code >> i) & 1) for i in selected) for code in codes]
    assert len(set(words)) == 720
    save(
        folder,
        "fixed",
        "map " + " ".join(QUESTIONNAIRE),
        [(name(p), *word) for p, word in zip(MAPS, words, strict=True)],
    )
    obstacles = small_obstacles(codes)
    save(
        folder,
        "obstacles",
        "map1 map2 differences tests",
        [
            (name(MAPS[i]), name(MAPS[j]), m.bit_count(), " ".join(names[a] for a in positions(m)))
            for m, (i, j) in obstacles.items()
        ],
    )
    possible, visits = can_hit(obstacles, len(names), 17)
    assert not possible
    print(
        "Fixed questionnaire: 18 distinguishes every wiring; 17 excluded in", visits, "search nodes"
    )


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Keep Python assertions enabled")
    run()
