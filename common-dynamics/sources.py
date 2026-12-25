"""Optional input audit. Only the --fetch option contacts the public archives.

The two SLD panels are read as vector graphics, not as event files. Preserve
fractional ordinates and the full error-bar endpoints. Inspect the charts as
well as the path geometry before changing any edition or PDF reader.
"""
import argparse
import csv
import hashlib
from pathlib import Path
import re
import subprocess
import tempfile

import pymupdf

HERE = Path(__file__).resolve().parent
ORIGINALS = {
    "lep0609": ("hep-ex/0609051","ff826573f41dfea4de4f0a4108806b02aa25e2fa22cd1e940af6554b31ef498e"),
    "delphi": ("hep-ex/0512012","60aa04afd73906bd831556d6152e3603be5916c9c586eaf1c9df2bab45c667d7"),
    "comb": ("1302.3415", "a8da2ba468262912e8b314aa4d4d33315e020d9a750ce9ab5515f9f752af41ea"),
    "slm": ("hep-ex/0010015", "bca59bed52ee39fb7a98b8de9c01a79bc1bc25fd6e0521de47c09c37187b2c39"),
    "slea": ("hep-ex/9704012", "1b87f7c6b70f69121ef86eef0882ae328c44a480ca2de77ab3835e575a05fd4c"),
    "sle": ("hep-ex/0004026", "618e25bf49723dd87f43d3e6412e69f8c195eb9931296a0fec3b849e0c2aad20")
}


def extract(folder, out):
    def document(name):
        path = folder / (name+".pdf")
        if hashlib.sha256(path.read_bytes()).hexdigest() != ORIGINALS[name][1]:
            raise ValueError(f"Check the source version before extracting {name}.")
        return pymupdf.open(path)

    def put(name, header, rows):
        path = out / (name+".csv")
        with path.open("w", encoding="utf-8", newline="") as f:
            writer = csv.writer(f, lineterminator="\n")
            writer.writerow(header.split())
            writer.writerows(rows)
        print(path.name, len(rows))

    doc = document("comb")
    e = doc[39].get_text().split("Table 3.1")[0]
    energies = dict(re.findall(r"^(\d{3})\n(\d{3}\.\d)$", e, re.M))
    assert len(energies) == 12
    table = doc[48].get_text().splitlines()[11:291]
    rows = []
    for i in range(40):
        parts = table[7*i:7*i+7]
        lo, hi = parts[0][1:-1].replace("−", "-").split(", ")
        assert abs(float(lo)+1-.2*(i % 10)) < 1.e-10
        for j in (1, 4):
            n = parts[j]
            rows.append([n, energies[n], lo, hi] + parts[j+1].split("±")+[parts[j+2]])
    assert all(len(r)==7 for r in rows)
    rows.sort(key=lambda x: (int(x[0]), float(x[2])))
    assert len(rows)==80 and len(set(r[0] for r in rows))==8
    put("lep", "nominal E low high y sd zfitter", rows)
    low = doc[43].get_text().splitlines()
    rows = []
    for i, key in enumerate(low):
        if key != "σ(µ+µ−)" or int(low[i+1]) >= 180:
            continue
        n = low[i+1]
        j = low.index("Afb(µ+µ−)", i)
        assert low[j+1]==n
        rows.append([n, energies[n]]+low[i+2].split("±")+[low[i+3]]+
                    low[j+2].split("±")+[low[j+3]])
    assert len(rows)==4 and all(len(r)==10 for r in rows)
    put("lower", "nominal E sigma stat sys prediction afb afb_stat afb_sys predicted_afb", rows)

    # Non-extrapolated LEP2 ranges. Print precision and expected errors matter.
    aleph,delphi=document("lep0609"),document("delphi")
    en=re.findall(r"(\d{3}\.\d\d)\n[\d.]+\s*± [\d.]+\n(\d{3})\n",aleph[18].get_text())
    assert len(en)==7
    lines=aleph[22].get_text().split("cos θ\n189")[1].split("Table 9")[0]
    slices=re.split(r"\[([^\]]+)\]",lines.replace("−","-"))[1:]
    rows=[]
    for i in range(10):
        lo,hi=slices[2*i].replace("\n","").replace(" ","").split(",")
        prob=re.findall(r"(-?[\d.]+) ± ([\d.]+)",slices[2*i+1])
        for (e,n),(y,sd) in zip(en,prob,strict=True):
            rows.append([n,e,lo,hi,y,sd])
    rows.sort(key=lambda x:(int(x[0]),float(x[2])))
    total=aleph[21].get_text().split("Table 6")[1].split("\n0.85\n")[-1]
    tab=re.findall(r"(\d{3})\n(\d+)\n([\d.]+) ± ([\d.]+) ± ([\d.]+)\n([\d.]+)", total)
    assert len(tab)==7
    for n,_,v,*_ in tab:
        val=sum((float(r[3])-float(r[2]))*float(r[4]) for r in rows if r[0]==n)
        assert abs(val-float(v))<.10,(val,v)
    put("aleph","nominal E low high y sd",rows)
    put("aleph_total","nominal events y stat sys zfitter",tab)
    en=delphi[27].get_text().split("Energy (GeV)\n")[1].splitlines()[0].split()
    table=delphi[29].get_text().replace("−","-")
    parts=re.split(r"√s ∼(\d+)",table)
    rows=[]
    for i,e in enumerate(en):
        n=parts[1+2*i]
        values=re.findall(r"\[\s*(-?[\d.]+),\s*(-?[\d.]+)\]\s+([\d.]+)\s+"
                          r"(-?[\d.]+)±([\d.]+)\(([\d.]+)\)±([\d.]+)",parts[2+2*i])
        assert len(values)==10,(n,len(values))
        for row in values:
            rows.append([n,e,*row])
    assert len(rows)==80
    put("delphi","nominal E low high sm y stat expected sys",rows)

    late, early, cal = document("slm"), document("slea"), document("sle")
    txt = lambda pdf, page: " ".join(pdf[page-1].get_text().split())
    assert "91.237 ± 0.029" in txt(cal, 4)
    assert "72.92 ± 0.38" in txt(late, 5) and "11431" in txt(late, 12)
    assert "91.28" in txt(early, 2) and "77.23 ± 0.52" in txt(early, 3)
    assert "2603" in txt(early, 7)
    put("beams", "run E absP dP zmax selected efficiency background",
        [["9495",91.28,.7723,.0052,.7,2603,.96,.004],
         ["9798",91.237,.7292,.0038,.9,11431,.77,.002]])

    rows, ticks = [], []
    for run, pdf, page, frame, nt, delta, count, left, right in [
        ("9495", early, 8, 305, 7, 20, 14, 441, 516),
        ("9798", late, 13, 218, 6, 100, 18, 306, 396)
    ]:
        d = pdf[page-1].get_drawings()
        x0, _, x1, base = d[frame]["rect"]
        # A tick every 20 events (early), or every 100 (late).
        step = 4 if run=="9495" else 5
        idx = [frame+2+step*k for k in range(nt+1)]
        points = [d[i]["rect"].y0 for i in idx]
        assert abs(points[0]-base)<.001
        scale = sum(k*(base-y) for k,y in enumerate(points)) / (
                delta*sum(k*k for k in range(nt+1)))
        for k,i in enumerate(idx):
            assert abs(base-points[k]-scale*delta*k)<.18
            ticks.append([run,i,delta*k,f"{points[k]:.5f}",f"{scale:.8f}"])
        for tag, start in (("L", left), ("R", right)):
            for k in range(count):
                idx = start + k*5
                marker = d[idx]
                assert marker["type"]==("s" if tag=="L" else "f")
                assert len(marker["items"])==4
                box = marker["rect"]
                x, y = (box.x0+box.x1)/2, (box.y0+box.y1)/2
                a,b = d[idx-4]["rect"], d[idx-3]["rect"]
                assert abs(a.x0-b.x1)<.002 and abs(a.x0-x)<.13
                assert a.y1>y>b.y0 and abs((a.y1+b.y0)/2-y)<.18
                lo = -.05*count+.1*k
                xdraw = (x-x0)/(x1-x0)*(.1*count)-.05*count
                # Two beam settings are slightly displaced horizontally for display.
                assert abs(xdraw-(lo+.05))<.026
                coords = [xdraw, y, b.y0, a.y1]
                numbers = [(base-y)/scale, (a.y1-b.y0)/(2*scale)]
                rows.append([run,tag,idx,f"{lo:.1f}" if lo<-.001 else f"{max(0,lo):.1f}",
                             f"{0 if abs(lo+.1)<.001 else lo+.1:.1f}"]+
                            [f"{v:.5f}" for v in coords+numbers])
    put("polar", "run beam path low high z_drawn y_pt top_pt bottom_pt events error", rows)
    put("ticks", "run path events y_pt pt_per_event", ticks)


if __name__=="__main__":
    p = argparse.ArgumentParser(description=__doc__)
    group = p.add_mutually_exclusive_group(required=True)
    group.add_argument("--fetch", action="store_true")
    group.add_argument("--local", type=Path)
    p.add_argument("--write", action="store_true")
    args = p.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp)
        src = args.local or home
        if args.fetch:
            for k, (arxiv, _) in ORIGINALS.items():
                subprocess.run(["curl","-fsSL","--retry","3","--max-time","180",
                                "https://arxiv.org/pdf/"+arxiv,"-o",str(home/(k+".pdf"))],
                               check=True)
        out = HERE/"inputs" if args.write else home
        extract(src,out)
        if not args.write:
            for f in out.glob("*.csv"):
                if f.read_bytes()!=(HERE/"inputs"/f.name).read_bytes():
                    raise ValueError("Input mismatch "+f.name)
            print("Public input extracts match.")
