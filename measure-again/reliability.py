"""Exact robustness costs of nonadaptive questions with one archive entry.

Each test is an equivalence class of pairs with the same 720 ideal answers.
Repeated transmissions count individually unless a whole class is corrupted.
An integer multicover gives a lower bound. The small lists supplied below
are witnesses only. Verification uses no optimisation library or tolerances.
"""

from collections import Counter
from itertools import combinations

from fixed import QUESTIONNAIRE, can_hit, direct_tests, positions, small_obstacles
from model import MAPS, TABLES, name, save

# Explicit lists found by integer optimisation, then checked against every pair.
QUESTION_TEXT = {
    "d2": ("AB BC DE EF GH HI AJ IJ JK CL DL KL CM DM EN MN FO NO GP HQ PQ AR IR QR"),
    "d3": (
        "AB AB BC DE EF GH GH HI AJ HJ IJ AK DK JK CL CL DL KL CM DM "
        "EM MN MN FO FO GO NO EP FP GP IQ PQ PQ AR IR IR QR"
    ),
    "d5": (
        "AB AB BC BC DE DE EF EF EF GH GH HI HI HI AJ AJ AJ IJ BK JK "
        "JK BL CL CL DL DL KL KL KL BM CM DM DM DM FN GN MN MN FO FO "
        "GO NO NO FP FP FP FP GP GP GP AQ IQ PQ PQ AR AR IR IR QR QR"
    ),
    "once": (
        "AB BC DE EF GH HI AJ BJ HJ IJ AK BK CK DK HK JK BL CL DL KL "
        "BM CM DM EM LM BN DN FN GN HN MN EO FO GO NO EP FP GP HP OP "
        "AQ GQ HQ IQ PQ AR HR IR QR"
    ),
}
LISTS = {"d1": QUESTIONNAIRE, **{key: row.split() for key, row in QUESTION_TEXT.items()}}
# Every possible question distinguishes at most two of these pairs.
PAIRS = """
051327648 052317648
024371658 042371658
015348672 025348671
018342675 081342675
027314658 027315648
041357628 041375628
014358627 015348627
017324685 017342685
072315648 082315647
042375618 042375681
015327684 015328674
014382657 014382675
045378612 045378621
045312678 045321678
045312678 054312678
012378645 012378654
012378645 012387645
078312645 087312645
021357684 041357682
017352648 017354628
015374628 017354628
051324687 071324685
021384657 028314657
024351687 024358617
""".splitlines()[1:]


def minimal(masks):
    """Hitting a smaller set implies hitting each of its supersets."""
    rows = []
    for a in sorted(set(masks), key=lambda m: (m.bit_count(), m)):
        if not any(b & a == b for b in rows):
            rows.append(a)
    return rows


def packing(labels, words, folder):
    """A two-fold packing giving the unconditional lower bound 12d."""
    by_name = {name(p): w for p, w in zip(MAPS, words, strict=True)}
    dual, rows = [], []
    for line in PAIRS:
        a, b = line.split()
        assert a < b
        m = by_name[a] ^ by_name[b]
        rows.append((a, b, m.bit_count(), " ".join(labels[i] for i in positions(m))))
        dual.append(m)
    assert len(set(dual)) == len(dual) == 24
    counts = [sum(m >> i & 1 for m in dual) for i in range(len(labels))]
    assert Counter(counts) == {0: 18, 2: 51}
    save(folder, "pairs24", "map1 map2 differences tests", rows)
    return dual


def excludes_36(dual, obstacles):
    """Equality at d=3 forces each packed row to have sum 3; other columns vanish."""
    kept = 0
    for m in dual:
        kept |= m
    lower = [tuple(positions(m)) for m in minimal(x & kept for x in obstacles)]
    upper = [tuple(positions(m)) for m in dual]
    assert len(lower) == 398
    score = Counter()
    for row in lower:
        for i in row:
            score[i] += 4 ** (9 - len(row))
    order = sorted(positions(kept), key=lambda i: (-score[i], i))
    nodes = 0

    def feasible(lo, hi):
        nonlocal nodes
        nodes += 1
        while True:
            changed = False
            for row in upper:
                # Sum at most 3. Give every other column its minimum.
                slack = 3 - sum(lo[i] for i in row)
                if slack < 0:
                    return False
                for i in row:
                    cap = lo[i] + slack
                    if hi[i] > cap:
                        hi[i] = cap
                        changed = True
            for row in lower:
                # Sum at least 3. Give every other column its maximum.
                slack = sum(hi[i] for i in row) - 3
                if slack < 0:
                    return False
                for i in row:
                    need = hi[i] - slack
                    if lo[i] < need:
                        lo[i] = need
                        changed = True
            if not changed:
                break
        i = next((j for j in order if lo[j] != hi[j]), None)
        if i is None:
            return True
        for value in range(lo[i], hi[i] + 1):
            new_lo, new_hi = lo.copy(), hi.copy()
            new_lo[i] = new_hi[i] = value
            if feasible(new_lo, new_hi):
                return True
        return False

    assert not feasible([0] * 69, [3 * ((kept >> j) & 1) for j in range(69)])
    return nodes


def excludes_48(obstacles):
    """No repeated class helps against a persistent wrong answer."""
    forced = 0
    for m in obstacles:
        if m.bit_count() == 3:
            forced |= m
    assert forced.bit_count() == 30
    rows = []
    for m in obstacles:
        more = 3 - (forced & m).bit_count()
        if more <= 0:
            continue
        rest = m & ~forced
        # At least r choices in a set iff it is still hit after any r-1 deletions.
        assert rest.bit_count() >= more
        for drop in combinations(positions(rest), more - 1):
            rows.append(rest ^ sum(1 << j for j in drop))
    rows = minimal(rows)
    assert len(rows) == 309
    possible, nodes = can_hit(rows, 69, 48 - forced.bit_count())
    assert not possible
    return nodes


def verify_lists(labels, words, folder):
    sizes = {"d1": (18, 1), "d2": (24, 2), "d3": (37, 3), "d5": (60, 5), "once": (49, 3)}
    rows = []
    for rule, (length, d) in sizes.items():
        tests = LISTS[rule]
        assert len(tests) == length
        if rule == "once":
            assert len(set(tests)) == length
        indexes = [labels.index(q) for q in tests]
        answers = [sum(((w >> i) & 1) << k for k, i in enumerate(indexes)) for w in words]
        gap, a, b = min(
            ((answers[i] ^ answers[j]).bit_count(), i, j) for i, j in combinations(range(720), 2)
        )
        assert gap == d
        rows.append((rule, length, d, name(MAPS[a]), name(MAPS[b]), " ".join(tests)))
    save(folder, "reliable", "rule length distance closest1 closest2 tests", rows)
    # D=2m uses m copies of d2. D=5+2m uses d5 followed by m copies of d2.
    # Every pair's differences add. The packing shows no shorter list can work.


def run(folder=TABLES):
    labels, words = direct_tests()
    verify_lists(labels, words, folder)
    dual = packing(labels, words, folder)
    obstacles = small_obstacles(words)
    n, m = excludes_36(dual, obstacles), excludes_48(obstacles)
    print(f"Robust questionnaires verified. Excluded 36 in {n} nodes and 48 distinct in {m}.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    run()
