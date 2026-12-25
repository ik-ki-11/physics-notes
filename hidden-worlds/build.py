"""Compile both editions and refresh the self-contained experiment."""
from pathlib import Path
import os
import json
import csv
import argparse
import zipfile
import sys

ROOT = Path(__file__).resolve().parent


def papers():
    import typst

    names = {
        "sans": "NOTES_LATIN_SANS",
        "cjk": "NOTES_CJK_SANS",
        "serif": "NOTES_CJK_SERIF",
        "mono": "NOTES_MONO",
    }
    opt = {k: os.environ[v] for k, v in names.items() if v in os.environ}
    for lang in ("zh", "en"):
        try:
            pdf, warnings = typst.compile_with_warnings(
                str(ROOT / "paper.typ"),
                root=str(ROOT),
                sys_inputs={"lang": lang, **opt},
                timestamp=0,
            )
        except typst.TypstError as err:
            sys.exit(getattr(err, "diagnostic", str(err)))
        if warnings:
            for warn in warnings[:8]:
                print(getattr(warn, "diagnostic", str(warn)))
            sys.exit("Typst warning, check fonts and syntax")
        (ROOT / ("paper-" + lang + ".pdf")).write_bytes(pdf)
        print(lang, len(pdf), "bytes")


def read(name):
    with (ROOT / "data" / (name + ".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def payload():
    import math
    import joint_reader as obs

    folder = ROOT / "inputs"

    def array(name):
        return json.loads((folder / (name + ".json")).read_text())

    choices = []
    for code, seq, p, g in obs.candidates(folder):
        predicted = None
        if p is not None:
            predicted = obs.predict(seq, p, math.pi / 36)[:, 5, 0].round(14).tolist()
        choices.append(
            {"order": code, "prediction": predicted, "true": g and p is not None}
        )
    recs = {}
    for name in ("amber", "plum", "jade", "blue"):
        recs[name] = array(name)["echo"]

    def col(key, filter_value, col):
        return [float(r[col]) for r in read(key) if r["world"] == filter_value]

    candidates = [
        [r["pairing"], *[float(r[k]) for k in ("t3_P0", "t3_P1", "t4_P0", "t5_P0")]]
        for r in read("four_samples")
    ]
    adaptive = read("adaptive_samples")
    assert [a[0] for a in candidates] == [r["pairing"] for r in adaptive]
    return dict(
        adaptive=[
            [int(r[k]) for k in ("t3_P0", "t3_P1", "t4_P0", "t5_P0")] for r in adaptive
        ],
        choices=choices,
        echo=recs,
        nine=candidates,
        pairs=[int(r["slot_B"]) for r in read("joint_pairing")],
        twins=[
            [float(r[k]) for k in ("at_ports", "observed_norm2", *"ABCDEFGHIJKL")]
            for r in read("twins")
        ],
        volume=[col("balls", s, "median") for s in ("equal", "shortcut", "shuffled")],
        periods=[
            [int(r[k]) for k in ("divisor", "first_fast", "first_slow")]
            for r in read("periods")
        ],
        forecast=[
            [float(r["actual_A"]) for r in read("forecast") if r["receiver"] == x]
            for x in "ABCDEFGHIJKL"
        ],
        raw=array("joint")["extra"],
    )


def offline():
    dest = ROOT / "explore.html"
    start = '<script id="data" type="application/json">'
    first, rest = dest.read_text(encoding="utf-8").split(start)
    _, last = rest.split("</script>", 1)
    packed = json.dumps(payload(), separators=(",", ":"), allow_nan=False).replace(
        "<", "\\u003c"
    )
    dest.write_bytes((first + start + packed + "</script>" + last).encode("utf-8"))
    # A single downloadable page that GitHub will not display as source text.
    info = zipfile.ZipInfo(dest.name, (2026, 12, 24, 0, 0, 0))
    info.compress_type = zipfile.ZIP_DEFLATED
    info.create_system = 3
    info.external_attr = 0o100644 << 16
    with zipfile.ZipFile(ROOT / "experiment.zip", "w") as z:
        z.writestr(info, dest.read_bytes())


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--only", choices=("papers", "offline", "both"), default="both")
    args = p.parse_args()
    if args.only != "papers":
        offline()
    if args.only != "offline":
        papers()
