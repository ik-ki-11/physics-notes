"""Package the self-contained numerical lab and build the eight reading editions."""

import argparse
import json
import os
import re
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from common import HERE, read

STEMS = ("paper", "box", "world", "repeat")


def edition(stem):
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
                str(HERE / (stem + ".typ")),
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
        (HERE / (stem + "-" + lang + ".pdf")).write_bytes(data)
        print(stem, lang, len(data), "bytes")


def embedded_lab():
    # Keep the controls and the print editions tied to the same data.
    archive = [
        [int(r["diagonal_numerator"]), int(r["setting"], 2), int(r["win"])]
        for r in read("trace", HERE)
    ]
    data = {
        "trace": archive,
        "counts": [[int(r["same"]), int(r["opposite"])] for r in read("readings", HERE)],
        "records": [
            [r["run"], int(r["n"]), int(r["wins"]), float(r["ideal_p"]), float(r["t_upper_95"])]
            for r in read("trials")
        ],
        "groups": [r["group"] for r in read("models")],
        "tests": read("horizon"),
        "repeats": read("repeats"),
        "meter": read("meter"),
    }
    source = (HERE / "lab.html").read_text(encoding="utf-8")
    replacement = "const DATA = " + json.dumps(data, separators=(",", ":")) + "; // embedded"
    page, count = re.subn(
        r"^const DATA = .*?; // embedded$", lambda m: replacement, source, flags=re.MULTILINE
    )
    assert count == 1
    return page.encode()


def lab():
    page = embedded_lab()
    (HERE / "lab.html").write_bytes(page)
    entry = ZipInfo("index.html", date_time=(2025, 1, 1, 0, 0, 0))
    entry.external_attr = 0o100644 << 16
    entry.create_system = 3
    with ZipFile(HERE / "experiment.zip", "w") as bundle:
        bundle.writestr(entry, page, compress_type=ZIP_DEFLATED, compresslevel=9)
    print("experiment.zip with index.html")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "parts",
        nargs="*",
        default=["lab", *STEMS],
        help="lab, paper, box, world and/or repeat (default all five)",
    )
    for part in parser.parse_args().parts:
        if part == "lab":
            lab()
        elif part in STEMS:
            edition(part)
        else:
            parser.error(f"unknown part {part}")
