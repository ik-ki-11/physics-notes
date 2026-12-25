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
    with (ROOT / "tables" / (name + ".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def payload():
    def numbers(row):
        def value(k, v):
            if not v or k == "candidate":
                return v
            try:
                return float(v)
            except ValueError:
                return v

        return {k: value(k, v) for k, v in row.items()}

    codes = sorted({r["truth"] for r in read("two_trials")})
    assert len(codes) == 720
    idx = {code: i for i, code in enumerate(codes)}
    # Keep codes as strings. Leading zeroes identify sites.
    bank = {n: [] for n in ("4096", "65536")}
    for r in read("two_trials"):
        values = [
            idx[r["selected"]],
            float(r["ratio"]),
            float(r["degrees"]),
            float(r["retention"]),
            len(r["options"].split()),
        ]
        assert codes[len(bank[r["frames"]])] == r["truth"]
        bank[r["frames"]].append(values)
    lookup = {
        r["pairing"]: (float(r["lower"]) + float(r["upper"])) / 2 for r in read("two_ports")
    }
    for n, q in bank.items():
        nearest = [min(range(720), key=lambda j: abs(lookup[codes[j]] - x[1])) for x in q]
        assert [codes[i] for i in nearest] == [
            r["nearest"] for r in read("two_trials") if r["frames"] == n
        ]

    payload = dict(codes=codes, rec=bank, values=[lookup[v] for v in codes])
    for k in (
        "mistake",
        "length",
        "watch",
        "vary_score",
        "nearby",
        "tri_score",
        "survey_fits",
        "free_fits",
        "p4_points",
        "p4",
        "survey_pred",
    ):
        payload[k] = [numbers(r) for r in read(k)]
    return payload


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
    info = zipfile.ZipInfo(dest.name, (2026, 12, 25, 0, 0, 0))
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
