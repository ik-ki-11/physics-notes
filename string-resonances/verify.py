"""Independent checks on the shipped tables. No imports from the physics implementation.

Use --publication to check PDFs, figures and Markdown as well.
"""
from collections import Counter
import argparse
import csv
from fractions import Fraction as Q
import json
import math
from math import comb
from pathlib import Path
import re
import sys
import zipfile
from mpmath import mp

ROOT=Path(__file__).resolve().parent
DATA=ROOT/"data"


def read(name):
    with (DATA/(name+".csv")).open(encoding="utf-8") as f:
        rows=list(csv.DictReader(f))
    assert rows and all(None not in x and None not in x.values() for x in rows)
    return rows


def crosscheck():
    """Independent checks using binomials and the data only."""
    assert len(list(DATA.glob("*.csv")))==32
    for file in DATA.glob("*.csv"):
        read(file.stem)
    hit=Counter()
    for x in read("nodes"):
        n,k=int(x["n"]),int(x["k"])
        d=Q(k,n).denominator
        assert Q(x["x"])==Q(k,n) and Q(x["z"])==1-2*Q(k,n)
        assert int(x["first_level"])==d
        assert (int(x["accepted"])==1)==(d==n)==bool(int(x["primitive"]))
        if d==n:
            hit[n]+=1
    for r in read("levels"):
        n=int(r["n"])
        assert hit[n]==int(r["primitive_zeros"])
        assert Q(r["mean_L"])==sum((Q(n,k) for k in range(1,n)),Q())
    assert [int(r["n"]) for r in read("signs") if r["nonnegative"]=="0"]==[6,12,18,24,30,60]
    for r in read("identification"):
        n=int(r["n"])
        assert int(r["dimension"])==(n-1)//2-hit[n]//2
        a,b,c=map(Q,(r["low_example"],r["disk"],r["high_example"]))
        assert (a<b<c if int(r["dimension"]) else a==b==c)
    w={(int(t["n"]),t["channel"],int(t["J"])):Q(t["exact"]) for t in read("weights")}
    assert [w[6,"open00",j] for j in (1,3,5)]==[Q(41,140),Q(9,20),Q(9,35)]
    assert w[6,"primitive",0]==Q(-1,5) and w[6,"primitive",2]==Q(6,5)
    assert w[6,"open22",7]==Q(162,5005)
    assert [w[3,"open22",j] for j in (2,3,4)]==[Q(26,56),Q(21,56),Q(9,56)]
    for row in read("leading"):
        n=int(row["n"])
        # Lower the fully aligned product of n+1 spin-one states, n-1 times.
        # The squared projection of (+,+,0,...,0) is a ratio of binomial counts.
        overlap=Q(2**(n-1),comb(2*n+2,n-1))
        assert overlap==Q(row["overlap_sq"])
        strength=Q(n*n,math.factorial(n))*Q(n,2)**(n-1)*overlap
        assert strength==Q(row["vertex_ratio_sq"])==n*w[n,"open22",n+1]
        assert 2*strength==Q(row["F2_over_g2Ms2"])
        assert math.isclose(float(row["partial_width_over_g2M"]),
                            float(strength)/(n*8*math.pi*(2*n+3)),rel_tol=2e-15)
    for n in range(1,25):
        r=read("reach")[n-1]
        entries=[x for x in read("ranks") if int(x["n"])==n]
        rows=[int(x["gauge_rank"]) for x in entries]
        assert sum(rows)==n+2*((n+1)//2)
        for j,x in enumerate(entries):
            a,b,f=map(Q,(x["equal"],x["opposite"],x["flip"]))
            assert a==w.get((n,"open00",j),0) and b==w.get((n,"open22",j),0)
            assert f==(-1)**(n+j+1)*b
            assert rows[j]==2*(a>0)+(b>0)
            assert rows[j]<=int(x["multiplet_boson_copies"])<=int(x["free_copies"])
        for key,col in (("gauge_rank","gauge_states"),("multiplet_boson_copies","multiplet_bosons"),
                        ("free_copies","free_bosons")):
            assert sum((2*j+1)*int(x[key]) for j,x in enumerate(entries))==int(r[col])
        assert int(r["gauge_states"])==n*(2*n+5)
        assert int(r["multiplet_bosons"])==64*n*(n+1)
    r=read("reach")[5]
    assert (int(r["gauge_states"]),int(r["multiplet_bosons"]),int(r["free_bosons"]))==(102,2688,855552)
    assert all(Q(r["gap"])==0 for r in read("crossing") if r["h"]==r["u"]=="1")
    assert next(Q(r["gap"]) for r in read("crossing") if r["h"]=="1/5" and r["n"]=="3")==Q(-53,7920)
    print("Rational arithmetic, leading vertices and multiplicities checked.")
    return w


def quadrature(weights):
    """Gaussian integration of gamma-function residues, no production basis recurrence."""
    with mp.workdps(80):
        z,wt=mp.gauss_quadrature(24,"legendre")
        err=mp.zero
        for n in range(1,13):
            angles=[(1-a)/2 for a in z]
            f=[mp.gamma(n-n*x)*mp.rgamma(1-n*x)/mp.factorial(n-1) for x in angles]
            for name,m,top in (("open00",0,n-1),("open22",2,n+1),("closed00",0,2*n-2)):
                for j in range(m,top+1):
                    result=(2*j+1)*mp.fsum(weight*(v*v if name=="closed00" else v)
                        *(1-x)**(2*m)*mp.jacobi(j-m,0,2*m,t)
                        for t,x,v,weight in zip(z,angles,f,wt))/2
                    target=mp.mpf(str(weights.get((n,name,j),0)))
                    err=max(err,abs(result-target))
        assert err<mp.mpf("1e-67"),err
        print("Gauss-Legendre projections through n=12, largest absolute error",mp.nstr(err,6))


def recover_shipped():
    """Recover the pole as the zero of one interpolation coefficient."""
    with mp.workdps(105):
        samples=read("samples")
        old=[]
        total=0
        worst=mp.zero
        for row in read("ladder"):
            n=int(row["n"])
            obs=[(mp.mpf(r["b"]),mp.mpf(r["G"])) for r in samples if int(r["n"])==n]
            assert len(obs)==n+2
            total+=(n+2)*int(row["evaluations"])
            mu=mp.mpf(row["recovered_mu"])
            assert abs(mu/(n*mp.mpf("1.73"))-1)<mp.mpf("1e-65")
            q=mp.mpf(row["q"])
            # Verify tabulated inputs by means of the Euler beta integral.
            for b,value in obs:
                g=mp.mpf("0.37")*mp.beta(1+b/mp.mpf("1.73"),1+q/mp.mpf("1.73"))*(1+(b+q)/mp.mpf("1.73"))
                assert abs(value/g-1)<mp.mpf("1e-83")
            for skip in (-1,-3):
                pts=[pt for i,pt in enumerate(obs) if i!=len(obs)+skip]
                coeff=[v*mp.fprod(x+y for y in old)/mp.fprod(x-t for t,_ in pts if t!=x)
                       for x,v in pts]
                pole=-mp.fdot([x for x,_ in pts],coeff)/mp.fsum(coeff)
                worst=max(worst,abs(pole/mu-1))
            old.append(mu)
        assert total==44706 and worst<mp.mpf("1e-62")
        for name,field,limit in (("ladder","heldout_row_rel","2e-77"),
                                 ("recovered_spins","abs_error","2e-68"),
                                 ("angles","abs_error","3e-54")):
            assert max(mp.mpf(x[field]) for x in read(name))<mp.mpf(limit)
        assert any(x["kind"]=="nonlinear" and x["n"]=="4" and
                   abs(mp.mpf(x["q_found"])-mp.mpf("6.18"))<mp.mpf("1e-12") and
                   abs(mp.mpf(x["mu_found"])-mp.mpf("7.63"))<mp.mpf("1e-12") for x in read("controls"))
        cases=[row for row in read("inferred") if row["n"]=="6"]
        for r in cases:
            assert mp.mpf(r["rel_nodes"])<=mp.mpf(r["node_bound"])*(1+mp.mpf("1e-8"))
        t=next(r for r in cases if r["digits"]=="14")
        assert mp.mpf("3.07e-10")<mp.mpf(t["rel_nodes"])<mp.mpf("3.08e-10")
        assert mp.mpf("1.57e-3")<mp.mpf(t["rel_fit"])<mp.mpf("1.58e-3")
        stress=read("stress")
        for eps,lo,hi in [("1e-14",12,12),("1e-10",9,10),("1e-6",5,6),("1e-3",1,2)]:
            counts=[sum(x["status"]=="pass" for x in stress if x["kind"]=="ripple" and
                        x["epsilon"]==eps and int(x["phase_index"])==i) for i in range(8)]
            assert min(counts)==lo and max(counts)==hi
        print("Two pole estimates from 168 saved samples. Largest relative discrepancy",mp.nstr(worst,6))

def design_check():
    """Read the rounded unit-vector list and diagonalise its Gram matrix anew."""
    with mp.workdps(60):
        for row in read("design"):
            name=row["design"]
            vecs=[[mp.mpf(r[k]) for k in ("x","y","z")] for r in read("axes") if r["design"]==name]
            assert len(vecs)==21
            assert max(abs(mp.norm(v)-1) for v in vecs)<mp.mpf("1e-25")
            def gram_entry(i,j):
                z=mp.fdot(vecs[i],vecs[j])
                return (mp.mpf(41)/140*mp.legendre(1,z)+mp.mpf(9)/20*mp.legendre(3,z)
                        +mp.mpf(9)/35*mp.legendre(5,z))
            a=mp.matrix([[gram_entry(i,j) for j in range(21)] for i in range(21)])
            vals=list(mp.eigsy(a,eigvals_only=True))
            found=[mp.mpf(r["lambda"]) for r in read("eigenvalues") if r["design"]==name]
            assert len(found)==21 and max(abs(i-j) for i,j in zip(found,vals))<mp.mpf("1e-24")
            assert abs(vals[-1]/vals[0]/mp.mpf(row["condition"])-1)<mp.mpf("1e-18")
            if name=="icosahedron":
                assert vals[0]>mp.mpf(".21")
                assert mp.almosteq(sum(vals),mp.mpf(21),abs_eps=mp.mpf("1e-24"))
                c=[mp.mpf(x["coefficient"]) for x in read("characteristic")]
                for x in (0,mp.mpf(".341"),3):
                    poly=mp.polyval(c[::-1],x)
                    assert abs(mp.det(mp.eye(21)*x-a)/poly-1)<mp.mpf("1e-23")
            else:
                assert vals[0]/(1-vals[0])<mp.mpf("3e-7")
            print(name,"Gram condition",mp.nstr(vals[-1]/vals[0],9))


def standalone():
    """Test the portable interface against the stored numerical data."""
    html=(ROOT/"explore.html").read_text(encoding="utf-8")
    with zipfile.ZipFile(ROOT/"experiment.zip") as archive:
        assert archive.namelist()==["explore.html"]
        assert archive.read("explore.html")==html.encode("utf-8")
    text=html.split('<script id="data" type="application/json">')[1].split("</script>")[0]
    data=json.loads(text)
    assert not re.search(r"<(?:script|img|link|iframe)\b[^>]+(?:src|href)\s*=",html,re.I)
    assert "fetch(" not in html and "XMLHttpRequest" not in html
    assert len(data["series"])==12 and set(data["scans"])=={"1","2","3","6"}
    source=read("weights")
    for n,rows in data["series"].items():
        for lab in ("open00","open22","primitive","closed00"):
            ref=[r for r in source if r["n"]==n and r["channel"]==lab]
            assert rows[lab]==[[int(r["J"]),r["exact"],float(r["decimal"])] for r in ref]
        assert rows["reach"][1:]==[int(read("reach")[int(n)-1][k]) for k in
                                    ("gauge_states","multiplet_bosons","free_bosons")]
    for n,values in data["scans"].items():
        i=min(range(len(values)),key=lambda i:abs(values[i][3]))
        assert abs(values[i][0]-1.73*int(n))<1e-12
        assert values[i-1][3]>0>values[i+1][3] and abs(values[i][3])<1e-70
    for label,design in data["designs"].items():
        row=next(r for r in read("design") if r["design"]==label)
        assert float(row["minimum"])==min(design["eigen"])
        assert float(row["maximum"])==max(design["eigen"])
        assert len(design["coords"])==21 and float(row["singular_shift"])==design["shift"]
    assert len(data["rounded"])==6
    print("Offline tables and four probe scans checked.")


def publication():
    from PIL import Image
    import pymupdf
    from xml.etree import ElementTree as ET
    for markdown in ("README.md","README.en.md","DATA.md"):
        s=(ROOT/markdown).read_text(encoding="utf-8")
        for link in re.findall(r"\]\(([^)]+)\)",s):
            rel=link.split("#")[0]
            if rel and "://" not in rel:
                assert (ROOT/rel).is_file(),(markdown,link)
    stem=set()
    for lang in ("zh","en"):
        files=sorted((ROOT/"figures").glob("*-"+lang+".png"))
        assert len(files)==12
        current={p.stem[:-3] for p in files}
        if stem:
            assert stem==current
        stem=current
        for p in files:
            with Image.open(p) as im:
                assert im.width>=2000 and im.height>=850
                im.verify()
            assert ET.parse(p.with_suffix(".svg")).getroot().tag.endswith("svg")
        with pymupdf.open(ROOT/("paper-"+lang+".pdf")) as doc:
            assert len(doc)==42 and len(doc.get_toc())==41
            targets=set()
            for i,page in enumerate(doc):
                txt=page.get_text()
                assert len(txt)>110 and not any(ch in txt for ch in ("\ufffd","\x00"))
                if i:
                    assert str(i).zfill(2)+" " in txt[:90],(lang,i,txt[:90])
                for link in page.get_links():
                    if "uri" in link:
                        url=link["uri"]
                        assert url.startswith("https://")
                        if i>=39 and "physics-notes" not in url:
                            targets.add(url)
                        if "/blob/main/string-resonances/" in url:
                            dest=url.split("/blob/main/string-resonances/")[1].split("#")[0]
                            assert (ROOT/dest).is_file(),dest
                    elif "page" in link:
                        assert 0<=link["page"]<len(doc)
                spans=[s for b in page.get_text("dict",flags=pymupdf.TEXTFLAGS_TEXT)["blocks"]
                       for l in b.get("lines",[]) for s in l.get("spans",[])]
                assert all(s["bbox"][0]>5 and s["bbox"][2]<page.rect.width-5 for s in spans)
            assert len(targets)==18,len(targets)
            print(lang,len(doc),"pages,",len(targets),"literature targets,",len(files),"figure pairs")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--publication",action="store_true",help="also verify the document files")
    args=parser.parse_args()
    if not __debug__:
        sys.exit("Run without -O. Assertion checks must stay enabled.")
    quadrature(crosscheck())
    recover_shipped()
    design_check()
    standalone()
    if args.publication:
        publication()
    print("All selected checks passed.")


if __name__=="__main__":
    main()
