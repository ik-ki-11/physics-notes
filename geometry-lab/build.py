"""Refresh the offline experiment and build the two PDF editions.

The distributed plots have outlined lettering. To regenerate them, run figures.py.
Set NOTES_CJK_SANS, NOTES_CJK_SERIF, NOTES_LATIN_SANS and NOTES_MONO if needed.
"""
import argparse
import csv
import json
import os
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent


def update_lab():
    lab = HERE/"explore.html"
    summary = json.loads((HERE/"data/summary.json").read_text(encoding="utf-8"))
    cols = ["u","tuned_E","tuned_P","single_E","single_P","restored_E","restored_P"]
    with (HERE/"data/expansion.csv").open(encoding="utf-8") as file:
        rows = [[float(row[n]) for n in cols] for row in csv.DictReader(file)]
    if not {1.,2.,4.,8.} <= {r[0] for r in rows}:
        raise ValueError("Missing a reference radius.")
    fields = ["r","T2","T4","rms4","C_fraction"]
    with (HERE/"data/aperture.csv").open(encoding="utf-8") as file:
        aperture = [[float(row[n]) for n in fields] for row in csv.DictReader(file)]
    blind = [i for i,row in enumerate(aperture)
             if abs(row[0]-summary["degree_four_blind_radius"]) < 1.e-12 and abs(row[2]) < 1.e-12]
    if len(blind) != 1:
        raise ValueError("Missing the degree-four zero.")
    payload = json.dumps({"probability":summary["cat_probability"],"rows":rows,
                          "aperture":aperture,"blind":blind[0]},
                         separators=(",",":"),allow_nan=False)
    old = lab.read_text(encoding="utf-8")
    text, count = re.subn(r'(?<=<script id="values" type="application/json">).*?(?=</script>)',
                          payload, old, flags=re.S)
    if count != 1:
        raise ValueError("Invalid experiment data tag.")
    if text != old:
        lab.write_text(text,encoding="utf-8")
    print("Offline experiment:",len(rows),"expansion and",len(aperture),"cross samples")


def papers():
    import typst
    env = {"cjk":"NOTES_CJK_SANS","serif":"NOTES_CJK_SERIF","sans":"NOTES_LATIN_SANS",
           "mono":"NOTES_MONO"}
    opt = {k:os.environ[v] for k,v in env.items() if os.getenv(v)}
    for lang in ("zh","en"):
        dest = HERE/f"paper-{lang}.pdf"
        pdf = typst.compile(str(HERE/"paper.typ"),root=str(HERE),sys_inputs={"lang":lang,**opt},
                            timestamp=0)
        dest.write_bytes(pdf)
        print(dest.name,len(pdf),"bytes")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--lab-only",action="store_true",help="Update the HTML from CSV with stdlib only.")
    args = cli.parse_args()
    update_lab()
    if not args.lab_only:
        papers()
