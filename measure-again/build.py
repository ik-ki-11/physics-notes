"""Build the two manuscripts and package the offline experiment."""

import json
import os
import re
import zipfile

from model import HERE, LEFT, RIGHT, read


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


def papers():
    for stem in ("paper", "questions"):
        edition(stem)


def lab_data():
    codes = {}
    routes = {}
    names = [r["map"] for r in read("echoes")]
    echo = [int(r["first"]) for r in read("echoes")]
    for r in read("frontier"):
        p = r["map"]
        codes[p] = codes.get(p, "") + "".join(
            "x" if r[f"k{k}"] == "-1" else r[f"k{k}"] for k in range(19)
        )
    profiles = sorted(set(codes.values()))
    assert len(profiles) == 124 and all(len(v) == 171 for v in profiles)
    for r in read("plans"):
        if r["map"] in (LEFT, RIGHT) and r["T"] == "5":
            routes.setdefault(r["map"], []).append([int(r["k"]), r["archive"], r["arms"]])
    trees = {}
    for row in read("trees"):
        nodes = trees.setdefault(row["mode"], [])
        assert int(row["node"]) == len(nodes)
        if row["leaf"]:
            nodes.append(names.index(row["leaf"]))
        else:
            assert int(row["yes"]) == len(nodes) + 1
            nodes.append(
                [
                    row["edges"],
                    int(row["T"]),
                    int(row["no"]),
                    int(row["yes_size"]),
                    int(row["no_size"]),
                ]
            )
    mail = {}
    batches = read("batches")
    for r in ("1", "2", "3", "6"):
        group = [row for row in batches if row["limit"] == r]
        internal = [row for row in group if not row["leaf"]]
        number = {row["node"]: i for i, row in enumerate(internal)}
        mail[r] = [[int(row["maps"]), row["tests"].split(), {}] for row in internal]
        for row in group[1:]:
            dest = -(names.index(row["leaf"]) + 1) if row["leaf"] else number[row["node"]]
            mail[r][number[row["parent"]]][2][row["reply"]] = dest
    return {
        "maps": names,
        "echo": echo,
        "mail": mail,
        "reliable": {r["rule"]: r["tests"].split() for r in read("reliable")},
        "trees": trees,
        "index": [profiles.index(codes[n]) for n in names],
        "profiles": profiles,
        "plans": routes,
        "gap": [int(r["coefficient"]) for r in read("gap_polynomial")],
    }


def offline():
    path = HERE / "lab.html"
    payload = json.dumps(lab_data(), separators=(",", ":"))
    html, n = re.subn(
        r"^const DATA = .*;$",
        "const DATA = " + payload + ";",
        path.read_text(encoding="utf-8"),
        flags=re.MULTILINE,
    )
    assert n == 1
    page = html.encode("utf-8")
    path.write_bytes(page)
    info = zipfile.ZipInfo("index.html", date_time=(2026, 1, 1, 0, 0, 0))
    with zipfile.ZipFile(HERE / "experiment.zip", "w") as z:
        z.writestr(info, page, compress_type=zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(HERE / "experiment.zip") as z:
        assert z.read("index.html") == page


if __name__ == "__main__":
    papers()
    offline()
