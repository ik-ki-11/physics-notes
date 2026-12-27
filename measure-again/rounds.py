"""Bound the price of delaying replies to two-edge feasibility questions.

One batch is a list fixed before receiving any of its replies. Its size may
depend on earlier batches. All 69 distinct nonconstant columns are available.
"""

import os
import shlex
import subprocess
import sys
from collections import defaultdict
from functools import cache
from pathlib import Path
from tempfile import TemporaryDirectory

import fixed
from model import HERE, MAPS, TABLES, name, read, save

FULL = (1 << 720) - 1
LABELS, WORDS = fixed.direct_tests()
COLUMNS = tuple(sum(1 << a for a, v in enumerate(WORDS) if v >> j & 1) for j in range(len(LABELS)))
OPENING = {
    1: fixed.QUESTIONNAIRE,
    2: ["GH", "AJ", "DL", "CM", "FO", "FP", "IR"],
    3: ["IJ", "DL", "CM", "GO"],
    6: ["AJ"],
}
BUDGET = {1: 18, 2: 13, 3: 11, 6: 10}


def split(groups, j):
    y = COLUMNS[j]
    return [part for x in groups for part in (x & y, x & ~y) if part]


def batches(groups, options, depth, balanced=False):
    """All useful unordered batches respecting the leaf capacity at every prefix.

    Any member of a fixed batch could come next. A column failing the size
    bound therefore cannot appear later in this batch either. A column already
    constant on every group cannot become informative by refining the groups.
    """
    limit = 1 << (depth - 1)
    legal = []
    for j in options:
        parts = split(groups, j)
        # Optional stronger condition used only to construct a mean-optimal
        # six-round witness. Never enabled for a lower bound.
        if balanced and (
            len(parts) != 2 * len(groups) or min(map(int.bit_count, parts)) < limit // 2
        ):
            continue
        if len(parts) > len(groups) and max(map(int.bit_count, parts)) <= limit:
            legal.append((j, parts))
    for i, (j, parts) in enumerate(legal):
        yield (j,), parts
        if depth > 1:
            rest = [z for z, _ in legal[i + 1 :]]
            for suffix, leaves in batches(parts, rest, depth - 1, balanced):
                yield (j,) + suffix, leaves


def options_for(x):
    """One representative per proper split of the current candidates."""
    proper = {}
    for j, q in enumerate(COLUMNS):
        z = x & q
        if z and z != x and x ^ z not in proper:
            proper[z] = j
    return sorted(
        proper.values(), key=lambda j: abs(x.bit_count() - 2 * (x & COLUMNS[j]).bit_count())
    )


@cache
def solve(x, depth, rounds, balanced=False):
    """Return the first feasible batch, or None. Recurse on all its reply groups."""
    n = x.bit_count()
    if n <= 1:
        return ()
    if rounds == 0 or depth <= 0 or n > 1 << depth:
        return None
    for questions, groups in batches([x], options_for(x), depth, balanced):
        if rounds == 1:
            if len(groups) == n:
                return questions
            continue
        if all(
            solve(g, depth - len(questions), rounds - 1, balanced) is not None
            for g in sorted(groups, key=int.bit_count, reverse=True)
        ):
            return questions
    return None


def plans(r):
    """Explicit reconstruction of a feasible r-round protocol from its opening."""
    rows = []

    def visit(x, parent, reply, step, used):
        node = len(rows)
        n = x.bit_count()
        assert used <= BUDGET[r] and step <= r
        if n == 1:
            rows.append((r, node, parent, reply, step, used, n, "", name(MAPS[x.bit_length() - 1])))
            return
        questions = (
            tuple(map(LABELS.index, OPENING[r]))
            if step == 0
            else solve(x, BUDGET[r] - used, r - step, r == 6)
        )
        assert questions and step < r
        tests = " ".join(LABELS[j] for j in questions)
        rows.append((r, node, parent, reply, step, used, n, tests, ""))
        children = defaultdict(int)
        for i in fixed.positions(x):
            code = "".join(str((WORDS[i] >> j) & 1) for j in questions)
            children[code] |= 1 << i
        for code, child in sorted(children.items()):
            visit(child, node, code, step + 1, used + len(questions))

    visit(FULL, -1, "", 0, 0)
    assert len([row for row in rows if row[-1]]) == 720
    assert max(row[5] for row in rows) == BUDGET[r]
    if r == 6:
        assert sorted(row[5] for row in rows if row[-1]) == [9] * 304 + [10] * 416
    return rows


def replay(folder=TABLES):
    trees = defaultdict(dict)
    for row in read("batches", folder):
        r = int(row["limit"])
        assert int(row["node"]) == len(trees[r])
        trees[r][int(row["node"])] = row
    assert set(trees) == set(OPENING)
    for r, nodes in trees.items():
        children = {(int(w["parent"]), w["reply"]): i for i, w in nodes.items()}
        assert len(children) == len(nodes)
        hits = defaultdict(int)
        for i, p in enumerate(MAPS):
            node = step = cost = 0
            while True:
                a = nodes[node]
                hits[node] += 1
                assert step == int(a["rounds_used"]) <= r
                assert cost == int(a["bits_used"]) <= BUDGET[r]
                if a["leaf"]:
                    assert a["leaf"] == name(p)
                    break
                tests = [LABELS.index(z) for z in a["tests"].split()]
                code = "".join(str((WORDS[i] >> j) & 1) for j in tests)
                node = children[node, code]
                cost += len(code)
                step += 1
        assert all(int(w["maps"]) == hits[i] for i, w in nodes.items())
    print("Four batch protocols verified on all 720 wirings")


def verify_two():
    """Compile a small C++17 verifier in a temporary directory, leaving no build files."""
    compiler = shlex.split(os.environ.get("CXX", "c++"))
    flags = ["-std=c++17", "-O3"]
    if sys.platform == "darwin":
        # Xcode command-line tools can keep libc++ headers inside the active SDK.
        root = Path(subprocess.check_output(["xcrun", "--show-sdk-path"], text=True).strip())
        headers = root / "usr/include/c++/v1"
        if (headers / "algorithm").exists():
            flags += ["-isystem", str(headers)]
    data = "".join(
        " ".join(str((col >> (64 * i)) % 2**64) for i in range(12)) + "\n" for col in COLUMNS
    )
    with TemporaryDirectory() as folder:
        exe = Path(folder) / ("verify.exe" if os.name == "nt" else "verify")
        subprocess.run(
            compiler + flags + [str(HERE / "two_rounds.cpp"), "-o", str(exe)], check=True
        )
        print("Checking every first batch for a 12-question, two-round protocol", flush=True)
        subprocess.run([str(exe)], text=True, input=data, check=True)


def run(folder=TABLES):
    # Five rounds and ten bits fail even if the first batch is optimised.
    assert solve(FULL, 10, 5) is None
    print("Five batches cannot meet the ten-question bound", flush=True)
    rows = []
    for r in OPENING:
        rows.extend(plans(r))
    save(folder, "batches", "limit node parent reply rounds_used bits_used maps tests leaf", rows)
    replay(folder)
    solve.cache_clear()


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Keep Python assertions enabled")
    if sys.argv[1:] == ["--two"]:
        verify_two()
    elif len(sys.argv) == 1:
        run()
    else:
        raise SystemExit("Use python3 rounds.py [--two]")
