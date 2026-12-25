"""Regenerate numerical results in an isolated directory.

Default: compare a moderate set of core checks with the release. --full
reruns all long certificates and simulations. --write installs recomputed
synthetic inputs and results. The survey downloads are entirely optional.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse, math, shutil, csv, gzip
from store import RAW, TAB, read
import numpy as np


def agree(a, b, name):
    if a == b:
        return True
    # Keep exact identities of labels, counts, and integral certificates.
    if a.isdigit() and b.isdigit():
        return False
    try:
        return math.isclose(float(a), float(b), rel_tol=5.0e-6, abs_tol=5.0e-8)
    except ValueError:
        return False


def compare(f, g):
    if f.read_bytes() == g.read_bytes():
        return
    if f.name.endswith(".gz"):
        assert gzip.decompress(f.read_bytes()) == gzip.decompress(g.read_bytes())
        return
    if f.name in {
        "two_ports.csv",
        "counts.csv",
        "minors.csv",
        "minor_factors.csv",
        "exceptional.csv",
        "three_lags.csv",
        "families.csv",
        "prefix.csv",
        "two_ties.csv",
        "couplings.csv",
        "common_mode.csv",
        "minimax.csv",
        "contrast_weights.csv",
    }:
        raise ValueError("Mismatch in exact " + f.name)
    with f.open(encoding="utf-8") as a, g.open(encoding="utf-8") as b:
        for i, (w, x) in enumerate(zip(csv.reader(a), csv.reader(b), strict=True)):
            for j, (u, v) in enumerate(zip(w, x, strict=True)):
                if not agree(u, v, f.name):
                    raise ValueError(
                        f"{f.name} differs at row {i+1}, col {j+1}: {u} vs {v}"
                    )


def require(out):
    def pick(k, **keys):
        found = [r for r in read(out, k) if all(r[j] == v for j, v in keys.items())]
        assert len(found) == 1, (k, keys)
        return found[0]

    assert pick("prefix", frames="11")["compatible"] == "522"
    assert pick("prefix", frames="12")["compatible"] == "1"
    assert pick("exceptional", compatible="1")["pairing"] == "071384625"
    assert pick("lag_counts", max_lag="6")["two_ports"] == "700"
    bound = pick("length", cap="0.17")
    assert (bound["necessary"], bound["sufficient"]) == ("3965", "16145095")
    w = pick("vary_score", frames="65536", cell="-1")
    assert int(w["right"]) == 634 and int(w["trials"]) == 720
    assert float(pick("common_mode", quantity="ratio")["decimal"]) > max(
        float(r["upper"]) for r in read(out, "two_ports")
    )
    s = pick("two_score", frames="65536")
    assert int(s["right"]) == 719 and int(s["nearest_right"]) == 13
    for z, ap, f in (("0.38", 0.42143, 0.4385), ("0.61", 0.72504, 0.39088)):
        base = pick("survey_fits", z=z, run="base")
        assert (
            abs(float(base["AP"]) - ap) < 0.0001 and abs(float(base["growth"]) - f) < 0.0001
        )
    assert (
        abs(float(pick("tri_combined", training="0", null="common")["amplitude"]) - 0.55803)
        < 0.0001
    )


def main():
    if not __debug__:
        raise RuntimeError("Do not disable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    m = parser.add_mutually_exclusive_group()
    m.add_argument(
        "--check", action="store_true", help="Compare to released values (default)"
    )
    m.add_argument(
        "--write",
        action="store_true",
        help="Run all stages and install fresh numerical outputs",
    )
    parser.add_argument(
        "--full", action="store_true", help="Include every long exact and Monte Carlo pass"
    )
    parser.add_argument(
        "--workers", type=int, default=3, help="Processes during the long passes"
    )
    a = parser.parse_args()
    if a.workers < 1:
        parser.error("workers must be positive")
    full = a.full or a.write
    import source, lab, certificate, joint12, exclude, risk, statistics9, third, two_ports, lag_certificate
    import challenge, lift, failure, survey_test, free_shape, triangles, dependence, vary, minimax, finite

    with TemporaryDirectory() as temp:
        out = Path(temp) / "tables"
        folder = Path(temp) / "inputs"
        for f in (out, folder):
            f.mkdir()

        def progress(s):
            print(s, flush=True)

        def released(*names):
            for name in names:
                shutil.copyfile(TAB / (name + ".csv"), out / (name + ".csv"))

        progress("Generating the two time series and checking forecasts")
        episode = source.episode(folder)
        np.testing.assert_allclose(
            episode[:12], source.counts(folder), rtol=1e-13, atol=2e-14
        )
        source.stream(folder)
        lab.episode(folder, out)
        lab.equivalence(out)
        certificate.certify(out)
        if full:
            progress("Exact twelve-frame polynomial sweep")
            joint12.sweep(folder, out, a.workers)
        else:
            progress("Reading released minor factors. Use --full to recompute them.")
            released("minors", "minor_factors")
        assert exclude.audit(folder, out) == [("071384625", [-1, 10])]
        assert abs(risk.risk(out) - 0.23964762171778) < 1.0e-11
        progress("Noisy single-record inference and covariance checks")
        y = statistics9.fit_stream(folder, out)
        statistics9.finite_pair(out, y)
        third.certify(out)
        lag_certificate.produce(out)
        dependence.produce(out)
        minimax.produce(out)
        finite.produce(out)
        if full:
            statistics9.validate_variance(out)
            statistics9.validation(out)
            third.simulate(out)
            two_ports.prove(out, a.workers)
            challenge.produce(folder, out, a.workers)
            vary.produce(out, a.workers)
            finite.watch(out)
            failure.produce(out)
            lift.produce(folder, out)
        else:
            progress(
                "Using released ratio intervals and two-port scores. Use --full for both challenges."
            )
            released("two_score", "two_ports", "vary_score")
            lift.produce(RAW, out)
        progress("BOSS multipoles, mock draws, free shape, and triangle contrasts")
        survey_test.produce(out)
        free_shape.produce(out)
        triangles.produce(out)
        require(out)
        if full and not a.write:
            assert {f.name for f in TAB.glob("*.csv")} == {
                f.name for f in out.glob("*.csv")
            }
        for here, there in [(folder, RAW), (out, TAB)]:
            for f in sorted(here.iterdir()):
                target = there / f.name
                if a.write:
                    shutil.copyfile(f, target)
                else:
                    compare(f, target)
        print(
            "Installed" if a.write else "Compared",
            len(list(out.iterdir())),
            "tables and",
            len(list(folder.iterdir())),
            "synthetic input files.",
            "Full run." if full else "Core run.",
        )


if __name__ == "__main__":
    main()
