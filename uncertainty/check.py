"""Run from here or from another directory. All ordinary checks are offline."""

import argparse
import itertools as it
import os
import platform
import shutil
import subprocess
import sys
from fractions import Fraction as F
from math import isclose, sqrt
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile

import bets
import box
import intervals
import memory
import repeat
import repeat_check
import source
import worlds
from common import HERE, TABLES, read


def near(a, b, eps=1e-10):
    assert isclose(float(a), float(b), abs_tol=eps, rel_tol=0), (a, b)


def verify_source():
    assert source.one(1) == 1 and source.one(6) == F(8, 31)
    for m in range(1, 31):
        # Singular values of the overlap matrix for the two basis ensembles.
        tau = [F(2, 2**m)] * 2 if m % 2 else [F(4, 2**m), F(0)]
        k = 1 - sum(tau) / 2
        assert k == source.strength(m)
        assert (k == F(m, 4)) == (m in (2, 3))
        assert k <= F(m, 4)
    words = it.product("xy", repeat=6)
    hits = []
    for seq in words:
        waiting = set()
        h = 0
        for x in seq:
            waiting.add(x)
            if len(waiting) == 2:
                h += 1
                waiting.clear()
        hits.append(h)
    assert [hits.count(i) for i in range(4)] == source.greedy_count(6) == [2, 18, 36, 8]
    # Independent enumeration of the fixed-pair risk at each |theta| on a grid.
    for prob in ([1 / 8, 3 / 8, 3 / 8, 1 / 8], [1 / 32, 9 / 32, 18 / 32, 4 / 32]):
        shift, expected = source.random_tally(prob)
        for j in range(51):
            theta = j / 25 - 1
            risk = 0.0
            for k, w in enumerate(prob):
                for seq in it.product((-1, 1), repeat=k):
                    p = w
                    for z in seq:
                        p *= (1 + z * theta) / 2
                    risk += p * (sum(seq) / (k + shift) - theta) ** 2
            near(risk, expected)
    for n in (1, 2, 3, 6, 10, 50, 100, 500):
        _, value = source.pair_tally(n)
        assert 1 / (1 + sqrt(n / 2)) ** 2 <= value <= 2 / n
    # Invert the target 21/100 with rational endpoint calculations.
    assert source.greedy_count(5) == [2, 14, 16]
    assert sum(F(p, 64 * (i + 1)) for i, p in enumerate([2, 14, 16])) == F(43, 192) > F(21, 100)
    lam = F(23, 20)
    for z in [0, 1]:
        assert sum(
            F(p, 64) * (k * (1 - z) + z * lam**2) / (k + lam) ** 2
            for k, p in enumerate(source.greedy_count(6))
        ) < F(197, 1000)
    v = F(47, 100)
    value, slope = source.fixed_pair(3, 4, v)
    assert max(value + (z - v) * slope for z in [0, 1]) == F(6728461, 32928000) < F(205, 1000)
    route = source.block_routes()
    assert route["two_four_or_two_two"] == F(217, 960)
    assert min(route[k] for k in ("six", "two_four_or_two_two", "four_two", "three_three")) == F(
        7, 32
    )
    assert max(source.endpoints(*source.DEMO)) < F(218747, 10**6) < source.FIXED
    assert min(source.endpoints(F(1), F(1), F(1, 2))) == source.FIXED
    intervals.certify()
    # Independent formula for the best four-spin continuation on a blank.
    for v in (source.ROOT_LEFT, source.ROOT_RIGHT):
        p = source.parameters(float(v))
        q = p["q"]
        A = source.fixed_pair(2, 2, v)[0]
        H = source.fixed_pair(2, 2, v)[0] * 2 - source.fixed_pair(2, 1, v)[0]
        R = source.fixed_pair(4, 1, v)[0]
        assert H < R < A
        near(p["erasure"], (1 - q) * float(H) + q * (v - v * v + v * v / (8 * q * q)))
        near(p["L"] + p["M"], p["erasure"])
        near(p["lower"], p["upper_at_v"])
    print(
        "Source: decisions, fixed schedules, four-spin continuation and six-spin interval verified"
    )


def verify_box():
    a0 = (2 - sqrt(2)) / 8
    assert box.dimension(a0, a0, 0.25)[2]
    co = dict(box.stability_numbers())
    assert max(list(co.values())[:6]) < 23
    assert co["sqrt_coefficient"] < 2.25
    assert co["central_mass_at_0.01"] > 0
    assert co["max_missing_at_0.01"] < 0.49
    for i in range(51):
        for j in range(i, 51):
            a, b = i / 100, j / 100
            g = box.gmin(a, b)
            near(box.gmin(a, b, False), max(1 - a - b, (1 - a) / 2))
            assert g <= 1 - b + 1e-11
            if box.error_limit(a, b) <= 0.5:
                near(g, 1 - box.error_limit(a, b))
            if i == j:
                near(g, box.gmin_avg(1 - a))
            if (1 - 2 * a) ** 2 + (1 - 2 * b) ** 2 <= 1:
                low, high = box.pair_hidden(1 - 2 * a, 1 - 2 * b)
                assert g - 1e-10 <= low <= high + 1e-10 and high <= 1 - b + 1e-10
            for k in range(j, 51):
                c = k / 100
                row = box.triple_record(a, b, c)
                assert bool(row[4]) == (c <= box.error_limit(a, b) + 1e-13)
                if row[4]:
                    near(c * (1 - row[6]), a)
                    near(c * (1 - row[7]), b)
                    assert (row[6] + row[7] <= 1 + 1e-13) == bool(row[3])
    for i in range(101):
        p = i / 100
        vals = [memory.accuracy(d, p) for d in range(1, 7)]
        assert all(a <= b + 1e-14 for a, b in it.pairwise(vals))
        near(vals[5], p + (1 - p) * box.PSTAR)
    for d in (5, 6):
        low, high, base = memory.bracket(d)
        near(low / base, memory.accuracy(d, 0.5), 1e-15)
        near(high / base, memory.accuracy(d, 0.5), 1e-15)
    print("Memory: sharp dimension bounds and 4105 / 4106 integer tail comparisons verified")
    print("Box: all 23426 ordered triples on the 0.01 grid and both joint envelopes verified")


def verify_worlds():
    patterns = set()
    for a, b, c, d in it.product((1, -1), repeat=4):
        signs = (a * c, a * d, b * c, b * d)
        patterns.add(sum((v != worlds.sign(j)) << j for j, v in enumerate(signs)))
    assert patterns == set(worlds.ODD)
    # For every corner tilt the four minima have the predicted value.
    for t in [F(1, 6), F(1, 3), F(2, 5), F(1, 2)]:
        normal = worlds.weights(t)
        for w in normal:
            assert sum(w) == 1
            for z in range(4):
                costs = [q * x for q, x in zip(worlds.channel(t, z), w, strict=True)]
                assert min(costs) == t * t * w[z]
        # Derive the rays of the weight cone independently by assigning three edge ratios.
        r = (1 - t) / t
        rays = set()
        for p, q, s in it.product((r, 1 / r), repeat=3):
            vec = (1, p, q, p * s)
            if 1 / r <= vec[3] / vec[2] <= r:
                rays.add(tuple(F(z) / sum(vec) for z in vec))
        assert rays == set(normal)
    for tag, vals in worlds.samples().items():
        low, high = worlds.threshold(vals)
        assert high - low < 1e-15
        assert worlds.bottleneck(vals, low)[0] >= -1e-12
        if tag != "symmetric_spin" and low != high:
            assert worlds.bottleneck(vals, low)[0] >= 0 and worlds.bottleneck(vals, high)[0] < 0
        if tag == "flat":
            near(low, sqrt(0.2))
        if tag == "split":
            near(low, 0.4)
        left, right = worlds.intersection(vals)
        assert (left <= right + 1e-11) == (tag != "split")
        # Read the published certificate and compute joint probabilities from scratch.
        stats = [r for r in read("sources") if r["group"] == tag]
        assert len(stats) == 4
        for row in stats:
            q = [float(row["p" + v]) for v in worlds.CELLS]
            a = [float(row["lose" + v]) for v in worlds.CELLS]
            assert min(a + q) >= -1e-11
            near(sum(q), 1)
            near(sum(a), 1)
            near(q[0] * q[3], q[1] * q[2])
            near(min(q[0] + q[1], q[2] + q[3], q[0] + q[2], q[1] + q[3]), low)
        for l, key in zip(vals, worlds.CELLS, strict=True):
            near(sum(float(r["p" + key]) for r in stats), 1)
            near(sum(float(r["p" + key]) * float(r["lose" + key]) for r in stats), l)
    assert [v[1:3] for v in worlds.score_rows()] == [(245, 196), (300, 237), (545, 433)]
    for _, n, k, *_ in worlds.score_rows():
        near(worlds.exact_local(n, k), worlds.upper_tail(n, k, 0.75), 1e-14)
    bets.enclose()
    for n, k in ((10, 8), (20, 2), (20, 14)):
        x, y, b = bets.parts(n, k, 3, 4)
        assert F(x + y, b) == worlds.exact_local(n, k)
    print("Worlds: exact thresholds, local reconstructions, quantum fits and trial counts verified")


def verify_trace():
    rows = read("trace", HERE)
    assert len(rows) == 1281
    wins = diag = 0
    for n, r in zip(range(1281, 0, -1), rows, strict=True):
        die = int(r["diagonal_numerator"])
        assert n == int(r["remaining"]) and 0 <= die <= 2**22
        assert r["setting"] in worlds.CELLS and r["win"] in ("0", "1")
        if r["setting"] in ("00", "11"):
            assert die > 0 and r["win"] == "1"
            diag += 1
        else:
            assert die < 2**22
        wins += int(r["win"])
    assert (wins, diag) == (962, 452)
    print("Archived example: 452 diagonal settings, 962 wins out of 1281")


def verify_print():
    """Keep the printed tables tied to the same input counts as the offline lab."""
    pages = {
        s: (HERE / (s + ".typ")).read_text(encoding="utf-8")
        for s in ("paper", "box", "world", "repeat")
    }
    story = pages["world"]
    for tag in worlds.TAGS:
        name = tag[:4] + " $" + ("+" if tag.endswith("plus") else "-") + "$"
        title = f"[{name}],"
        records = [v for v in read("losses") if v["group"] == tag]
        assert len(records) == 4
        wins = ",".join(f"[{v['wins']}/{v['n']}]" for v in records)
        assert title + wins in story
        m = next(a for a in read("models") if a["group"] == tag)
        bands = ",".join(
            f"[$[{float(m['low' + i]):.4f},{float(m['high' + i]):.4f}]$]" for i in "01"
        )
        assert title + bands in story
        nums = ",".join(f"[{float(m[c]):.6f}]" for c in ("avg_bound", "t_star"))
        assert title + nums + ",[" + m["tight"] + "]" in story
    for v in read("trials"):
        assert (
            f"[{v['wins']}/{v['n']}],[{float(v['ideal_p']):.5f}],[{float(v['t_upper_95']):.5f}]"
        ) in story

    six = next(r for r in read("source") if r["budget"] == "6")
    for c in ("shrink", "paired_risk"):
        assert f"{float(six[c]):.10f}" in pages["paper"]
    assert "0.49855" in pages["box"] and 0.49855 < box.gmin_avg(0.851929) < 0.49856
    times = read("repeats")
    for rank in ("1", "2", "8/3", "6"):
        values = ",".join("[" + v["n"] + "]" for v in times if v["r"] == rank)
        assert values in pages["repeat"]
    for rank in ("2", "8/3", "6"):
        v = next(r for r in times if r["r"] == rank and r["s"] == "0")
        assert v["tie_num_1e8"] in pages["repeat"]
    print("Printed numerical tables agree with the source counts and calculated thresholds")


def bell_run():
    # Compile into a temporary directory. No system modification is needed.
    compiler = os.environ.get("CXX") or shutil.which("c++")
    if not compiler:
        raise RuntimeError("A GCC or Clang C++17 compiler with 128-bit integers is required")
    additional = []
    if platform.system() == "Darwin" and shutil.which("xcrun"):
        sdk = subprocess.check_output(["xcrun", "--show-sdk-path"], text=True).strip()
        headers = Path(sdk) / "usr/include/c++/v1"
        if headers.is_dir() and ("clang" in compiler or compiler == "/usr/bin/c++"):
            additional = ["-isystem", str(headers)]
    with TemporaryDirectory() as t:
        exe = Path(t) / "bell"
        subprocess.run(
            [
                compiler,
                *additional,
                "-std=c++17",
                "-O3",
                "-Wall",
                "-Wextra",
                str(HERE / "bell.cpp"),
                "-o",
                str(exe),
            ],
            check=True,
        )
        lower = subprocess.check_output([exe, "lower"], text=True)
        upper = subprocess.check_output([exe, "trace"], text=True)
        print(lower.rstrip().splitlines()[-1], flush=True)
        ending = lower.rstrip().splitlines()[-1].split()
        assert ending[0] == "L" and F(ending[1]) * 32 / 81 > F(1, 20)
        replay = upper.split("remaining,")[0].splitlines()[-1]
        print(replay, flush=True)
        assert replay.startswith("Replayed")
        a, b, _, s = replay.split()[-4:]
        assert 20 * max(int(a), int(b)) < int(s)
        print("Exact fixed-horizon separation verified at 1280 and 1281 rounds")


def create(folder):
    for module in (source, intervals, box, memory, worlds, bets, repeat):
        module.run(folder)


def run():
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--full",
        action="store_true",
        help="also check matrices, linear programmes and exact multinomial counts",
    )
    parser.add_argument(
        "--bell", action="store_true", help="also compile and check both integer witnesses"
    )
    parser.add_argument("--write", action="store_true", help="regenerate CSVs in place")
    args = parser.parse_args()
    if args.write:
        create(TABLES)
    with TemporaryDirectory() as tmp:
        folder = Path(tmp)
        create(folder)
        files = {p.name for p in folder.glob("*.csv")}
        assert files == {p.name for p in TABLES.glob("*.csv")}
        for f in files:
            assert (folder / f).read_bytes() == (TABLES / f).read_bytes(), f
        print(len(files), "tables reproduced byte for byte")
    verify_source()
    verify_box()
    verify_worlds()
    verify_trace()
    repeat_check.small()
    if not args.write:
        from build import embedded_lab

        verify_print()
        assert embedded_lab() == (HERE / "lab.html").read_bytes()
        with ZipFile(HERE / "experiment.zip") as z:
            assert z.namelist() == ["index.html"]
            assert z.read("index.html") == (HERE / "lab.html").read_bytes()
    if args.full:
        import matrix_check

        matrix_check.run()
        repeat_check.exhaustive()
    if args.bell:
        bell_run()
    print("All checks passed", sys.version.split()[0])


if __name__ == "__main__":
    run()
