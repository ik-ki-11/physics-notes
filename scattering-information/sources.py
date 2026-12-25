"""Optional provenance check for the small tables in inputs/.

Use --local DIR with the public files indexed by SOURCE, or --fetch to get
them with curl in a temporary directory. Never fetch on import.
Default is to compare, --write deliberately refreshes the inputs.
"""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

import pymupdf as pdf

HERE = Path(__file__).resolve().parent
SOURCE = {
    "op2.pdf": ("https://arxiv.org/pdf/hep-ex/0309053",
                "8e2066bfd146e971d24d358277bb16d17b54a2f639cf80ef355dd7588b6aa7cf"),
    "opal.pdf": ("https://arxiv.org/pdf/hep-ex/0012018",
                 "7979823567e8bfa15834b99ecbfaabbeaa5fe9442b1ae77968911d0be625b09f"),
    "mu.json": ("https://www.hepdata.net/record/data/49855/42921/1", None),
    "sle.pdf": ("https://arxiv.org/pdf/hep-ex/0004026",
                "618e25bf49723dd87f43d3e6412e69f8c195eb9931296a0fec3b849e0c2aad20"),
    "slm.pdf": ("https://arxiv.org/pdf/hep-ex/0010015",
                "bca59bed52ee39fb7a98b8de9c01a79bc1bc25fd6e0521de47c09c37187b2c39"),
}
for t, key in ((1,37055),(3,37057),(8,37069),(13,37079),(14,37080)):
    SOURCE[f"lep2t{t}.json"] = (f"https://www.hepdata.net/record/data/43174/{key}/1",None)


def take(page, left, right, top, bottom, count):
    # MuPDF coordinates in pt, origin at top left. Word order is the one saved
    # by the authors, not the result of sorting text fragments by y.
    cells = [r[4].replace("−", "-") for r in page.get_text("words")
             if left < r[0] < right and top < r[1] < bottom]
    assert len(cells) == count, (page.number+1, len(cells), cells[:8], cells[-8:])
    return cells


def extract(src, out):
    def write(name, header, rows):
        with (out/(name+".csv")).open("w", newline="", encoding="utf-8") as f:
            w = csv.writer(f, lineterminator="\n")
            w.writerow(header.split())
            w.writerows(rows)
    for f, (_, sha) in SOURCE.items():
        if sha and hashlib.sha256((src/f).read_bytes()).hexdigest() != sha:
            raise ValueError(f+" changed. Recheck the source edition and coordinates.")
    op = pdf.open(src/"opal.pdf")
    h = json.loads((src/"mu.json").read_bytes())
    assert h["doi"] == "10.17182/hepdata.49855.v1/t3" and len(h["values"]) == 25
    pdfrows = take(op[68], 192, 500, 198, 544, 25*7)
    rows = []
    groups = [0]*7+[1]*8+[2,3,4,5,6,6,6,7,8,9]
    labels = ["minus3", "minus2", "minus1", "peak", "plus1", "plus2", "plus3"]
    names = labels+["pre"]+labels+["peak","minus2","peak","plus2","ab","c","d",
                                  "minus2","peak","plus2"]
    for i, v in enumerate(h["values"]):
        year, energy, spread = [float(x["value"]) for x in v["x"]]
        obs = v["y"][0]
        hep = [energy, spread, float(obs["value"]), float(obs["errors"][0]["symerror"]),
               float(v["y"][1]["value"])]
        c = pdfrows[7*i:7*i+7]
        assert c.pop(3) == "±"
        assert list(map(float,c[:5])) == hep, (i,c,hep)
        rows.append([int(year), names[i], groups[i]]+c)
    write("scan", "year period group E rms measured stat corrected opal_fit", rows)

    for tab, page, left, top, bottom, n in [
        (13,72,100,145,345,15), (14,72,200,559,665,7),
        (15,73,130,152,290,10), (16,73,130,496,630,10),
        (19,75,130,145,285,10), (31,84,144,174,303,9)]:
        vals = take(op[page-1], left, 544 if tab != 31 else 488, top, bottom, n*n)
        mat = [vals[n*j:n*j+n] for j in range(n)]
        assert all(mat[i][j] == mat[j][i] for i in range(n) for j in range(n))
        write("opal"+str(tab), " ".join("c"+str(j) for j in range(n)), mat)
    obs = take(op[82], 190, 296, 284, 470, 27)
    labs = "M G sh Re Rmu Rtau FBe FBmu FBtau".split()
    rows = [[lab,obs[3*i],obs[3*i+2]] for i,lab in enumerate(labs)]
    for key, f, pair in [("Ae","sle.pdf",["0.15138","0.00216"]),
                         ("Amu","slm.pdf",["0.142","0.015"])]:
        t = " ".join(pdf.open(src/f)[8].get_text().split())
        assert " ± ".join(pair) in t
        rows.append([key]+pair)
    write("pole", "name estimate error",rows)

    # OPAL Fig. 15. No curves, legend entries or inferred statistical errors.
    draws = op[104].get_drawings()
    x0, y0, x1, y1 = draws[0]["rect"]
    pts = []
    for i, el in enumerate(draws):
        a,b,c,d = el["rect"]
        if not (5.2 < c-a < 5.6 and 5.2 < d-b < 5.6):
            continue
        if len(el["items"]) == 4:
            which = "peak" if el["type"]=="f" else "low"
        else:
            assert len(el["items"]) == 5
            which = "high"
        x = (a+c-2*x0)/(x1-x0)-1
        y = 1.2*(y1-(b+d)/2)/(y1-y0)
        assert abs(x-round(x,1))<.0015 and 0<y<1.2
        pts.append([which, i, f"{round(x,1)+0.:.1f}", f"{x:.6f}", f"{y:.6f}"])
    for k in ("low","peak","high"):
        assert [int(round(float(r[2])*10)) for r in pts if r[0]==k] == list(range(-9,10))
    write("figure15","band path z z_drawn dsigma_dz",pts)

    def lep2(t):
        data = json.loads((src/f"lep2t{t}.json").read_bytes())
        assert data["doi"] == f"10.17182/hepdata.43174.v1/t{t}"
        assert data["table_license"]["name"]=="CC0"
        return data

    def normal(row):
        return [row["value"]]+[err["symerror"] for err in row["errors"]]

    def tags(d):
        return [r["value"] for r in d["qualifiers"]["SPRIME/S"]]

    totals, afb = lep2(3), lep2(8)
    assert tags(totals)==tags(afb)==["> 0.01","> 0.7225"]
    far = []
    for energy,cr,asym in zip(lep2(1)["values"], totals["values"], afb["values"], strict=True):
        label = energy["x"][0]["value"]
        assert label==cr["x"][0]["value"]==asym["x"][0]["value"]
        far.append([int(float(label))]+normal(energy["y"][0])+
                   sum([normal(v) for v in cr["y"]+asym["y"]],[]))
    write("high","nominal E dE incl i_stat i_sys tight t_stat t_sys "
                 "AFB_i ai_stat ai_sys AFB_t at_stat at_sys",far)
    # The two charge assignments were averaged. Half counts really are printed.
    op2=pdf.open(src/"op2.pdf")
    def muons(i):
        return [part.split("τ +τ −")[0].strip().splitlines() for j in (i-1,i)
                for part in op2[j].get_text().split("µ+µ−\n")[1:]]
    counts=[]
    for values,t,a in zip(far,muons(41),muons(43),strict=True):
        assert t[0]==a[0]=="s′/s > 0.01" and t[5]==a[5]=="s′/s > 0.7225"
        source=[float(x) for cols in (t[3],t[7],a[3],a[8]) for x in cols.split("±")]
        assert source==list(map(float,values[3:]))
        assert float(a[1])+float(a[2])==int(t[2])
        assert float(a[6])+float(a[7])==int(t[6])
        counts.append([values[0],t[1],t[2],t[6],a[1],a[2],a[6],a[7],t[4],t[8]])
    write("counts","nominal lumi n_i n_t f_i b_i f_t b_t reference_i reference_t",counts)
    angles = []
    for t in (13,14):
        data = lep2(t)
        assert tags(data)==["> 0.7225"]
        energies = [int(float(v["value"].split()[0])) for v in data["qualifiers"]["SQRT(S)"]]
        for row in data["values"]:
            x = row["x"][0]
            for e,v in zip(energies,row["y"],strict=True):
                stat,sys,lum = v["errors"]
                pair = stat.get("asymerror")
                if pair:
                    lo,hi = pair["minus"].lstrip("-"),pair["plus"]
                else:
                    lo=hi=stat["symerror"]
                angles.append([e,x["low"],x["high"],v["value"],lo,hi,
                               sys["symerror"].rstrip("%"),lum["symerror"].rstrip("%")])
    assert len(angles)==70
    write("angles","nominal low high value down up sys_percent lumi_percent",
          sorted(angles,key=lambda row:(row[0],float(row[1]))))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--fetch", action="store_true")
    g.add_argument("--local", type=Path)
    ap.add_argument("--write", action="store_true")
    args = ap.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        src = args.local or Path(tmp)
        if args.fetch:
            for name,(url,_) in SOURCE.items():
                subprocess.run(["curl","-fsSL","--max-time","100","--retry","2",
                                "-o",str(src/name),url],check=True)
        out = Path(tmp)/"csv"
        out.mkdir()
        extract(src,out)
        dest = HERE/"inputs"
        for f in sorted(out.iterdir()):
            other = dest/f.name
            if args.write:
                other.write_bytes(f.read_bytes())
            if other.read_bytes()!=f.read_bytes():
                raise ValueError("Mismatch: "+f.name)
            print(f.name,len(f.read_text().splitlines())-1)
        print("Public tables and digitised markers checked.")


if __name__ == "__main__":
    main()
