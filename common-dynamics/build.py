"""Compile both editions and refresh the self-contained experiment."""
from pathlib import Path
import os
import json
import csv
import argparse
import zipfile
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
    import blind
    def items(table,cols):
        return [[float(t[k]) for k in cols.split()] for t in read(table)]
    def data_angles(k):
        return [[float(t[s]) for s in ("measured","error","vector","alternate")]
                for t in read("aperture_bins") if t["block"]=="lep" and int(t["row"])==k]
    # Store the construction, not a moving crop of one fixed high-wave curve.
    def pack(z):
        return [[round(v.real,14),round(v.imag,14)] for v in z.ravel()]
    points=[]
    for i in range(800,971):
        a=i/1000
        state=blind.aperture(a,blind.LOCKED)
        points.append([a,state.K,state.spare,pack(state.direction),pack(state.residual),
                       [list(blind.edge_moments(a,t)) for t in (1,-1)]])
    u,v,eta=blind.gauge(*blind.LOCKED[:2])
    import study
    return dict(angular=[data_angles(j) for j in range(1,9)],
                restore=items("restore","E bin template_gap data_gap"),
                bit=items("bit_cost","p0 p1 n"), folded=items("folded","fraction sd mix wave"),
                poles=[u,v,eta.real,eta.imag,study.C0*1000],X=pack(state.X),
                aperture=points,photon=items("photon_summary","score diagonal cap"),
                groups=[list(map(float,[v[k] for k in ("levels","best_high","observed_z")]))
                    for v in read("groups") if v["scope"]=="any" or v["levels"]=="10"],
                phase=items("phase_path","E switch full_J1_ratio"),
                modes=items("phase_spectrum","J fraction")[:11],
                flag=items("flag","centre error_cap tolerance true_bin_floor")[0],
                reply=items("flag_reply","measurement error")[0],
                boundary=items("flag_curve","error low high ceiling"),
                counts=items("count_design","calibration extra_bg cut min_exposure random_exposure"))


def offline():
    dest=ROOT/"explore.html"
    start='<script id="data" type="application/json">'
    first,rest=dest.read_text(encoding="utf-8").split(start)
    _,last=rest.split("</script>",1)
    packed=json.dumps(payload(),separators=(",",":"),allow_nan=False).replace("<","\\u003c")
    dest.write_bytes((first+start+packed+"</script>"+last).encode("utf-8"))
    # A single downloadable page that GitHub will not display as source text.
    info=zipfile.ZipInfo(dest.name,(2026,12,1,0,0,0))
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
