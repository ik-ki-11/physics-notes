"""Assemble the bilingual lab and compile two editions from one Typst source."""

import argparse
import json
import os
import zipfile
from fractions import Fraction as Q
from math import sqrt

from apparatus import HERE, NAMES, SIMPLE, design, dot, points, read, rows
from gain import BASE, HIGH, LOW, bin_index
from settings import BELOW, PAIRWISE, TRI


def calibration(den):
    examples = []
    for sample in ("0.716", "0.896940"):
        choices = []
        for row in read("code"):
            if int(row["five"]) != 0:
                continue
            length = Q(-int(row["six"]), den)
            gain = Q(sample) / length
            if LOW <= gain <= HIGH:
                k = bin_index(gain)
                assert LOW * BASE**k <= gain < LOW * BASE ** (k + 1)
                choices.append([row["pairing"], float(length), float(gain), k])
        choices.sort(key=lambda c: c[1])
        assert len(choices) in (2, 4)
        assert len({row[3] % 8 for row in choices}) == len(choices)
        examples.append([sample, choices])
    return examples


def payload():
    integer, trial, truth = read("integer"), read("reports"), read("answers")
    assert [r["pairing"] for r in integer] == list(NAMES)
    # Use ranks of exact integers, including at the closest single-port gaps.
    ranks = []
    for k in range(1, 13):
        vectors, _ = rows(k, 2)
        values = [dot(r, SIMPLE) for r in vectors]
        dictionary = {x: i for i, x in enumerate(sorted(set(values)))}
        assert len(dictionary) == int(read("alphabet")[k - 1]["symbols"])
        ranks.append([dictionary[v] for v in values])
    m, h = design()
    samples = points(m, PAIRWISE)
    factor = sqrt(BELOW / (1.0064 * dot(PAIRWISE, PAIRWISE))) / h
    xy = [[round(x * factor, 12), round(y * factor, 12)] for x, y in samples]
    return {
        "labels": NAMES,
        "calibration": calibration(h),
        "ranks": ranks,
        "demo": [[float(r["five"]), float(r["six"])] for r in integer],
        "trials": [
            [int(t["adc5"]), int(t["adc6"]), NAMES.index(y["truth"])]
            for t, y in zip(trial, truth, strict=True)
        ],
        "tri": TRI,
        "coin": [[float(r["heads"]), float(r["tails"])] for r in read("coin")],
        "line": [
            [
                int(r["amplitude"]),
                *[float(r[k]) for k in ("gap_sigma", "binary", "equal_prior", "centre")],
            ]
            for r in read("line")
        ],
        "xy": xy,
        "history": [
            [int(r["full_frames"]), float(r["e12"]), float(r["e21"])] for r in read("memory")
        ],
        "gain": [float(r["gain"]) for r in read("echo")],
    }


def offline():
    page = HERE / "explore.html"
    marker = '<script id="data" type="application/json">'
    a, s = page.read_text(encoding="utf-8").split(marker)
    b = s.split("</script>", 1)[1]
    val = json.dumps(payload(), separators=(",", ":"), ensure_ascii=True, allow_nan=False)
    content = (a + marker + val.replace("<", "\\u003c") + "</script>" + b).encode()
    page.write_bytes(content)
    info = zipfile.ZipInfo("explore.html", (2026, 12, 26, 0, 0, 0))
    info.compress_type = zipfile.ZIP_DEFLATED
    info.create_system = 3
    info.external_attr = 0o100644 << 16
    with zipfile.ZipFile(HERE / "experiment.zip", "w") as z:
        z.writestr(info, content)
    print("Lab", len(content), "bytes")


def papers():
    import typst

    keys = {
        "sans": "NOTES_LATIN_SANS",
        "cjk": "NOTES_CJK_SANS",
        "serif": "NOTES_CJK_SERIF",
        "mono": "NOTES_MONO",
    }
    fonts = {k: os.environ[v] for k, v in keys.items() if v in os.environ}
    for lang in ("zh", "en"):
        try:
            data, warnings = typst.compile_with_warnings(
                str(HERE / "paper.typ"),
                root=str(HERE),
                sys_inputs=dict(lang=lang, **fonts),
                timestamp=0,
            )
        except typst.TypstError as ex:
            raise SystemExit(getattr(ex, "diagnostic", str(ex)))
        for w in warnings[:10]:
            print(getattr(w, "diagnostic", str(w)))
        if warnings:
            raise SystemExit("Check warnings and font names")
        (HERE / ("paper-" + lang + ".pdf")).write_bytes(data)
        print(lang, len(data), "bytes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only", choices=["papers", "offline", "both"], default="both")
    args = parser.parse_args()
    if args.only != "papers":
        offline()
    if args.only != "offline":
        papers()
