"""Rebuild the scientific tables offline, preserving the release by default."""

import argparse
import gzip
import math
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

import adc
import atlas
import calibrate
import coin
import correlated
import cover
import demonstration
import gain
import gaussian
import memory
import practical
import twins
from apparatus import TABLES, read


def build(path, renew):
    covered = atlas.run(path)
    assert covered == cover.MASKS
    cover.run(path, renew=renew)
    cover.run(path, renew=renew, coin=True)
    coin.run(path)
    gain.run(path)
    calibrate.check(path)
    gaussian.run(path)
    practical.run(path)
    adc.run(path)
    demonstration.run(path)
    twins.run(path)
    memory.run(path)
    correlated.run(path)


def check(path, renew):
    # Some searches (clipping/projection in correlated.py and the dyadic
    # witness search) may select a different valid witness on other machines.
    # Check the constraints, not just the hashes of these artifacts.
    ours = sorted(p.name for p in path.glob("*.csv"))
    expected = sorted(p.name for p in TABLES.glob("*.csv"))
    assert ours == expected, (ours, expected)
    if renew:
        for name, file, toss in (
            ("cover", cover.FILE, False),
            ("coin_cover", cover.FLIP_FILE, True),
        ):
            report = cover.replay(gzip.decompress((TABLES / file).read_bytes()), coin=toss)
            published = read(name)
            assert list(published[0]) == [
                "switch",
                "other",
                "axis",
                "pair_leaves",
                "triangle_leaves",
                "depth",
            ]
            assert report == [list(map(int, r.values())) for r in published]
    # Even if a new feasible right inverse is found, check the stored maxima
    # separately against all the strict bounds used in the published proof.
    rows = read("extra_noise")
    assert list(rows[0]) == [
        "switch",
        "other",
        "h2",
        "w2",
        "max_entry",
        "square_norm",
        "inverse_res",
        "target_res",
    ]
    assert [(int(r["switch"]), int(r["other"])) for r in rows] == cover.MASKS
    for r in rows:
        assert 0 < int(r["h2"]) < (130 * 10**5) ** 2
        assert 0 < int(r["w2"]) < (2 * 10**7) ** 2
        assert 0 < int(r["max_entry"]) <= 1_770_000
        assert 0 < int(r["square_norm"]) < 81 * 10**12
        assert 0 <= int(r["inverse_res"]) < 10**9
        assert 0 <= int(r["target_res"]) < 10**9
    for item in ours:
        if (path / item).read_bytes() == (TABLES / item).read_bytes():
            continue
        if item in ("cover.csv", "coin_cover.csv") and renew:
            print("Valid alternative subdivision")
            continue
        if item == "extra_noise.csv":
            print("Different verified covariance witnesses")
            continue
        if item in (
            "coin_cover.csv",
            "alphabet.csv",
            "code.csv",
            "gain.csv",
            "cover.csv",
            "masks.csv",
            "ties.csv",
            "prefix.csv",
            "reports.csv",
        ):
            raise ValueError("Unexpected difference in " + item)
        a, b = read(Path(item).stem, path), read(Path(item).stem)
        for x, y in zip(a, b, strict=True):
            assert x.keys() == y.keys()
            for k, v in x.items():
                if v == y[k]:
                    continue
                if not any(t in v for t in (".", "e")) or not math.isclose(
                    float(v), float(y[k]), rel_tol=2e-11, abs_tol=1e-18
                ):
                    raise ValueError((item, k, v, y[k]))
        print("Rounding only", item)
    print("Verified", len(ours), "tables and both direction covers")


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Keep assertions enabled")
    cli = argparse.ArgumentParser(description=__doc__)
    group = cli.add_mutually_exclusive_group()
    group.add_argument(
        "--check", action="store_true", help="default, compare in a temporary folder"
    )
    group.add_argument("--write", action="store_true", help="regenerate and replace all tables")
    cli.add_argument("--renew", action="store_true", help="search for new direction covers as well")
    args = cli.parse_args()
    with TemporaryDirectory() as tmp:
        path = Path(tmp)
        build(path, args.renew or args.write)
        if args.write:
            TABLES.mkdir(exist_ok=True)
            for p in path.iterdir():
                (TABLES / p.name).write_bytes(p.read_bytes())
        else:
            check(path, args.renew)
