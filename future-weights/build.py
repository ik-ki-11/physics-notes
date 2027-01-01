"""Build the two manuscripts and package the offline experiment."""

import os
import zipfile

from pathlib import Path
HERE = Path(__file__).resolve().parent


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


def offline():
    page = (HERE / "lab.html").read_bytes()
    info = zipfile.ZipInfo("index.html", date_time=(2026, 1, 1, 0, 0, 0))
    with zipfile.ZipFile(HERE / "experiment.zip", "w") as z:
        z.writestr(info, page, compress_type=zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(HERE / "experiment.zip") as z:
        assert z.read("index.html") == page


if __name__ == "__main__":
    papers()
    if (HERE/"lab.html").exists(): offline()
