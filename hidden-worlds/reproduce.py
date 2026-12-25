"""Build or audit all tables locally. No external data or network needed."""
from pathlib import Path
import argparse
import csv
import math
import json
from tempfile import TemporaryDirectory
import numpy as np

from world import INPUT, DATA, records
import memory
import maps
import weaving
import clocks
import joint
import audit
import relations
import natural


def writer(folder):
    folder.mkdir(parents=True, exist_ok=True)

    def item(x):
        if isinstance(x, (float, np.floating)):
            assert math.isfinite(x)
            return f"{x:.13g}"
        return x

    def emit(name, header, rows):
        keys = header.split()
        assert len(set(keys)) == len(keys)
        with (folder / (name + ".csv")).open("w", newline="", encoding="utf-8") as f:
            w = csv.writer(f, lineterminator=chr(10))
            w.writerow(keys)
            for row in rows:
                assert len(row) == len(keys), (name, row, len(keys))
                w.writerow([item(v) for v in row])
        print(name, len(rows), flush=True)

    return emit


def compute(folder, inputs):
    out = writer(folder)
    records(inputs)
    memory.produce(inputs, out)
    maps.produce(inputs, out)
    weaving.produce(inputs, out)
    clocks.produce(out)
    audit.independent_checks(out)
    joint.produce(inputs, out)
    relations.produce(inputs, out)
    natural.produce(out)


def compare(folder, inputs):
    assert {p.name for p in inputs.glob("*.json")} == {p.name for p in INPUT.glob("*.json")}
    for p in inputs.glob("*.json"):
        if p.name == "copper.json":
            a, b = [json.loads(q.read_text()) for q in (p, INPUT / p.name)]
            assert a.keys() == b.keys() and a["ports"] == b["ports"]
            assert np.allclose(a["echo"], b["echo"], rtol=0, atol=3.0e-14)
        else:
            assert p.read_bytes() == (INPUT / p.name).read_bytes(), p.name
    names = sorted(p.name for p in folder.glob("*.csv"))
    assert names == sorted(p.name for p in DATA.glob("*.csv"))
    # Round-off in ill-conditioned reverse fits and long binary powers
    # is platform-dependent. Relax only the diagnostic columns, never ranks,
    # discrete codes, probe counts, clocks or the decoder's decisions.
    diagnostics = {
        "rollout.csv": {"rmse", "largest"},
        "rounding.csv": {"one_rms", "peak_rms", "rollout_rms", "largest_sample"},
        "power_check.csv": {"max_error", "norm_error"},
    }
    # These are canonical integer or rational-centre records. Even a change
    # within floating-point tolerances could alter a certified comparison.
    exact = {
        "adaptive_limits.csv",
        "adaptive_samples.csv",
        "two_queries.csv",
        "oracle_masks.csv",
        "oracle_time.csv",
        "oracle_limit.csv",
        "four_samples.csv",
        "sample_limit.csv",
        "readout_sets.csv",
        "readout_noise.csv",
    }
    n = 0
    for name in names:
        with (folder / name).open(encoding="utf-8") as f, (DATA / name).open(
            encoding="utf-8"
        ) as g:
            for i, (a, b) in enumerate(zip(csv.reader(f), csv.reader(g), strict=True)):
                if not i:
                    assert a == b, name
                    keys = a
                for j, (v, w) in enumerate(zip(a, b, strict=True)):
                    n += 1
                    if v != w:
                        assert name not in exact, (name, i, j, v, w)
                        if keys[j] in diagnostics.get(name, ()):
                            rt, at = 1.0e-4, 5.0e-7
                        else:
                            rt, at = 3.0e-8, 1.0e-9
                        assert any(c in v + w for c in ".eE"), (name, i, j, v, w)
                        assert math.isclose(float(v), float(w), rel_tol=rt, abs_tol=at), (
                            name,
                            i,
                            j,
                            v,
                            w,
                        )
    print("Verified", len(names), "tables with", n, "fields and all observer records.")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O, assertions are part of the audit.")
    parser = argparse.ArgumentParser(description=__doc__)
    g = parser.add_mutually_exclusive_group()
    g.add_argument("--check", action="store_true")
    g.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if args.write:
        compute(DATA, INPUT)
    else:
        with TemporaryDirectory() as path:
            a, b = Path(path) / "data", Path(path) / "inputs"
            compute(a, b)
            compare(a, b)
