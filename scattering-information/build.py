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
    def pick(name,cols):
        def cell(s):
            try:
                return float(Fraction(s))
            except ValueError:
                return s
        return [{k:cell(r[k]) for k in cols.split()} for r in read(name)]
    def series(name,cols):
        return [[float(r[k]) for k in cols.split()] for r in read(name)]
    # No estimates are digitised from a plot. Calculations shown in the
    # offline notebook use these archived numbers or the formulas in the text.
    lower=pick("interference","lower upper obs minimiser")
    seats=[{"bins":[int(v) for v in r["bins"].split()],"best":float(r["best"])}
           for r in read("sparse")]
    profile=pick("subsets","k best median scan_rows")
    fits=pick("reduced_fits","sample M dM chi2")
    for row in profile:
        row.update(next(r for r in fits if r["sample"]==f'best_{int(row["k"])}'))
        row["rows"]=list(map(int,row.pop("scan_rows").split()))
    # E[w^2 | X=+1,-1] for the interactive precision comparison (§50).
    from joint_spin import CUBIC
    from spin import intensity,integral,mul,flip
    limits=pick("joint_intervals","J lower upper centre halfwidth")[:8]
    for row in limits:
        p=intensity(int(row["J"]))
        row["second"]=[float(integral(mul(CUBIC,CUBIC,q))) for q in (p,flip(p))]
    cuts=pick("splits","bin split mixture_left coherent_left fraction")
    comparisons={(r["area"],int(r["bin"]),float(r["split"])):float(r["power_lower"])
                 for r in read("cut_power")}
    for x in cuts:
        for area in ("central","all"):
            x[area]=comparisons.get((area,int(x["bin"]),x["split"]))
    assert len(cuts)==190 and len(profile)==15
    return dict(bins=lower,angles=series("matched","z mixture coherent"),cuts=cuts,
        seats=seats,front=series("frontier","delta minimum intercept slope"),
        limits=limits,window=float(read("window")[0]["lower"]),
        pole={r["parameter"]:[float(r["value"]),float(r["sd"])] for r in read("effective")},
        observations=pick("points","row E observed stat energy spread lumi selection"),
        scan=series("curves","E kf bare"),profile=profile,
        fits=[r for r in pick("fits","model M G dM dG chi2") if r["model"] in ("main","bare")],
        check=pick("holdout","E incl incl_err tight tight_err kf_incl kf_tight bare_both"),
        costs=pick("joint_cost","method polarization n_precision n_spin"),
        branches=pick("branches","w1 w3 w5 spin7"),
        schemes=pick("level_design","scheme used n_10pct"))


def offline():
    dest=ROOT/"explore.html"
    start='<script id="data" type="application/json">'
    first,rest=dest.read_text(encoding="utf-8").split(start)
    _,last=rest.split("</script>",1)
    packed=json.dumps(payload(),separators=(",",":"),allow_nan=False).replace("<","\\u003c")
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
