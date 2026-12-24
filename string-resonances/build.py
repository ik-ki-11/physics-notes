"""Compile both editions and refresh the self-contained experiment."""
from pathlib import Path
import os
import json
import csv
import argparse
import zipfile
from fractions import Fraction
import sys

ROOT=Path(__file__).resolve().parent


def papers():
    import typst
    names={"sans":"NOTES_LATIN_SANS","cjk":"NOTES_CJK_SANS","serif":"NOTES_CJK_SERIF",
           "mono":"NOTES_MONO"}
    opt={k:os.environ[v] for k,v in names.items() if v in os.environ}
    for lang in ("zh","en"):
        try:
            pdf,warnings=typst.compile_with_warnings(str(ROOT/"paper.typ"),
                        root=str(ROOT),sys_inputs={"lang":lang,**opt},timestamp=0)
        except typst.TypstError as err:
            sys.exit(getattr(err,"diagnostic",str(err)))
        if warnings:
            for warn in warnings[:8]:
                print(getattr(warn,"diagnostic",str(warn)))
            sys.exit("Typst warning, check fonts and syntax")
        (ROOT/("paper-"+lang+".pdf")).write_bytes(pdf)
        print(lang,len(pdf),"bytes")


def read(name):
    with (ROOT/"data"/(name+".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def payload():
    series={}
    keep=12
    reach=read("reach")
    weights=read("weights")
    by_spin=read("multiplicity")
    means=read("levels")
    leading=read("leading")
    for k in range(1,keep+1):
        rows=[x for x in weights if int(x["n"])==k]
        series[str(k)]={chan:[[int(x["J"]),str(x["exact"]),float(Fraction(x["exact"]))]
                              for x in rows if x["channel"]==chan]
                        for chan in ("open00","open22","closed00","primitive")}
        series[str(k)]["copies"]=[int(x["copies"]) for x in by_spin
                                  if int(x["n"])==k]
        series[str(k)]["mean"]=means[k-1]["mean_L"]
        series[str(k)]["coupling"]=float(leading[k-1]["F_over_gMs"])
        series[str(k)]["reach"]=[int(reach[k-1][field]) for field in (
            "directions","gauge_states","multiplet_bosons","free_bosons")]
    scans={str(k):[[float(x[key]) for key in ("transfer","mu_left","mu_right","difference")]
                    for x in read("scan") if int(x["n"])==k] for k in (1,2,3,6)}
    designs={}
    for name in ("grid","icosahedron"):
        designs[name]={"coords":[[float(r[f]) for f in ("x","y","z")] for r in read("axes")
                                      if r["design"]==name],
                       "eigen":[float(r["lambda"]) for r in read("eigenvalues")
                                      if r["design"]==name],
                       "shift":float(next(r["singular_shift"] for r in read("design")
                                      if r["design"]==name))}
    rounded=[[int(r["digits"]),float(r["rel_nodes"]),
              None if r["rel_fit"]=="-" else float(r["rel_fit"])]
              for r in read("inferred") if r["n"]=="6" and r["digits"]!="full"]
    return {"series":series,"scans":scans,"designs":designs,"rounded":rounded}


def offline():
    dest=ROOT/"explore.html"
    start='<script id="data" type="application/json">'
    first,rest=dest.read_text(encoding="utf-8").split(start)
    _,last=rest.split("</script>",1)
    packed=json.dumps(payload(),separators=(",",":"),allow_nan=False)
    dest.write_bytes((first+start+packed+"</script>"+last).encode("utf-8"))
    # A single downloadable page that GitHub will not display as source text.
    info=zipfile.ZipInfo(dest.name,(2026,1,1,0,0,0))
    info.compress_type=zipfile.ZIP_DEFLATED
    info.create_system=3
    info.external_attr=0o100644<<16
    with zipfile.ZipFile(ROOT/"experiment.zip","w") as z:
        z.writestr(info,dest.read_bytes())


if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--only",choices=("papers","offline","both"),default="both")
    args=p.parse_args()
    if args.only!="papers":
        offline()
    if args.only!="offline":
        papers()
