"""Independent numerical and algebraic checks against the exported tables."""
from pathlib import Path
import argparse
import csv
import json
import re

import mpmath as mp
import numpy as np
from scipy.optimize import lsq_linear
from scipy.stats import norm
import sympy as sp

from observations import load, OUT
from build import HERE, rows, tables


def get(name, **match):
    return [row for row in rows(name) if all(row[k]==str(v) for k,v in match.items())]


def check_readings(d):
    # No cone routines are imported. Derive the simultaneous bound with a quadratic.
    i = d.index("DH")
    j = d.index("DV")[0]
    k = d.index("DM")[-1]
    t = np.log1p(d.z[j])
    scale = ((1+d.z[j])/(t*t*d.z[j]))**(1/3)
    V = scale*d.y[j]
    sv = scale*np.sqrt(d.C[j,j])
    g = d.y[i]*(1+d.z[i])
    sg = np.sqrt(np.diag(d.C)[i])*(1+d.z[i])
    assert np.max(abs(d.C[j,i]))==0
    cutoff = norm.ppf(1-.05/23)

    def lower(a,b,sa,sb):
        c2 = cutoff**2
        roots = np.roots([b*b-c2*sb*sb,-2*a*b,a*a-c2*sa*sa])
        assert np.isreal(roots).all()
        return min(roots)

    ratio = lower(g[2],V,sg[2],sv)
    slow = lower(g[2],g[-1],sg[2],sg[-1])
    r = t*(V+cutoff*sv)/(d.y[k]-cutoff*np.sqrt(d.C[k,k]))
    bound = np.log(ratio*(r/np.arcsin(r))**(2/3))
    data = get("robustness",input="release")[0]
    assert abs(float(data["min_accel"])-bound)<1e-11
    assert abs(float(data["min_decel"])-np.log(slow))<1e-11
    assert bound>.01427 and slow>1.13299

    z = d.z[i]
    x = np.log1p(z)
    D = np.eye(13)[d.index("DM")]
    G = np.eye(13)[i]*(1+z[:,None])
    tail = []
    for a in range(1,len(x)):
        tail += [(D[a]-D[a-1])/(x[a]-x[a-1]),G[a]]
    for first in [[D[0]/x[0],G[0]],[(D[0]-(x[0]-t)*G[0])/t,scale*np.eye(13)[j],G[0]]]:
        A = np.array(first+tail)
        n = len(A)
        W = np.linalg.inv(np.linalg.cholesky(A@d.C@A.T))
        for sign,tag in [(1,"no_accel"),(-1,"no_decel")]:
            # Fit a free intercept directly using a bounded-variable active set.
            design = np.triu(np.ones((n,n)))*sign
            ans = lsq_linear(W@design,W@A@d.y,bounds=(np.r_[np.zeros(n-1),-np.inf],np.inf),
                             method="bvls",tol=1e-12)
            assert ans.success and abs(2*ans.cost-float(get("order",n=n,null=tag)[0]["T"]))<1e-7
    print("Readings, confidence limits and alternate cone projections OK")


def validate_model(d):
    # Integrate directly over z in extended precision, without using logh or predict.
    with mp.workdps(38):
        y = mp.matrix(d.y.tolist())
        C = mp.matrix(d.C.tolist())
        for tag in ("all","curved"):
            for name in ("free","fixed23","n3","logH","logz","power"):
                row = get("models",sample=tag,model=name)[0]
                p,n,b,L,k = (mp.mpf(row[t]) for t in ("p","n","b","L","k"))
                def u(z):
                    g = b*(mp.expm1(n*mp.log1p(z))/n if n else mp.log1p(z))
                    return L*mp.exp(-mp.log1p(p*g)/p if p else -g)
                vals = []
                for z,typ in zip(d.z,d.kind):
                    if typ=="DH":
                        vals.append(u(z))
                        continue
                    path = mp.quad(u,[0,mp.mpf(z)])
                    if k>0:
                        path = L*mp.sin(mp.sqrt(k)*path/L)/mp.sqrt(k)
                    if k<0:
                        path = L*mp.sinh(mp.sqrt(-k)*path/L)/mp.sqrt(-k)
                    if typ=="DV":
                        path = mp.cbrt(z*path**2*u(z))
                    vals.append(path)
                diff = mp.matrix(vals)-y
                chi = mp.fdot(diff,mp.lu_solve(C,diff))
                assert abs(float(chi)-float(row["Q"]))<3e-7,(tag,name,chi)
    a = rows("quartets")
    assert len(a)==15 and len([r for r in a if r["status"]=="unique"])==9
    # Check each accepted quartet in its own pivot with independent transformed increments.
    for row in a:
        if row["status"]!="unique":
            continue
        ids = d.index("DH")[[int(n)-1 for n in row["nodes"]]]
        p,n,b = [float(row[k]) for k in ("p","n","b_local")]
        h = d.y[ids[0]]/d.y[ids]
        x = np.log1p(d.z[ids])-np.log1p(d.z[ids[0]])
        lhs = np.expm1(p*np.log(h))/p
        rhs = b*np.expm1(n*x)/n
        assert np.allclose(lhs,rhs,atol=1e-9,rtol=1e-9)
    # A parametrized null draw can have severe extrapolation. Count, do not trim, all draws.
    sims = rows("null_draws")
    assert len(sims)==4096
    for a,model in [("Qfree","free"),("Qn3","n3")]:
        r = get("null_check",alternative=model)[0]
        hits = sum(float(line["Q23"])-float(line[a])>=float(r["delta"]) for line in sims)
        assert hits==int(r["hits"])
    print("38-digit distance integrals, exact quartets and bootstrap counts OK")


def validate_hidden():
    s = sp.symbols("s")
    f = s*(1-s**2)**4*(1-16*s**2+35*s**4)
    assert sp.diff(f,s).subs(s,0)==1
    for k in (0,1):
        for left,right in [(-1,0),(0,1)]:
            assert sp.integrate(f*s**k,(s,left,right))==0
    z = get("hidden",z="0.706")[0]
    assert float(z["q_minus"])==-.2 and float(z["q_plus"])==.2
    assert all(float(v["max_distance_error"])<2e-11 for v in rows("twins"))
    assert max(float(v["abs_error"]) for v in rows("integrated"))<2e-8
    dr = get("drift",years="20")[0]
    assert abs(float(dr["delta_z2"])-.4*float(dr["E"])**2/1.706)<1e-10
    assert 1.04e-10 < float(dr["delta_v_ms"]) < 1.05e-10
    assert all(float(v["relative_correction"])<1e-6 for v in rows("drift"))
    assert float(get("superposition",sample=12,a="0.1")[0]["gap"])<1e-20
    assert abs(float(get("superposition",sample=13,a="0.1")[0]["gap_root"])-.221859)<1e-5
    print("Two half-window moments, density evolution, light rays and superposition OK")


def verify_metric(d):
    # Reconstruct raw-coordinate derivatives and check projection by direct GLS.
    for test,ix in [("fixed_n",[0,2,3]),("free_n",[0,1,2,3])]:
        values = get("contrasts",anchor="fixed23",test=test)
        def column(k):
            return np.array([float(row[k]) for row in values])
        D = np.column_stack([column(k) for k in ("d_p","d_n","d_T","d_logL")])[:,ix]
        covariance = np.linalg.inv(D.T@np.linalg.solve(d.C,D))
        uncertainty = covariance[0,0]**.5
        w = np.linalg.solve(d.C,D) @ covariance[:,0]/uncertainty
        reported = get("metric",anchor="fixed23")[0]
        assert np.max(abs(w-column("weight")))<2e-8
        assert abs(uncertainty-float(reported["sigma_"+test]))<1e-7
        assert abs(w@(d.y-column("mu"))-float(reported["Z_"+test]))<1e-7
    print("Signed combinations and generalized least-squares metric OK")


def verify_certificate():
    # Rebuild every entry from the CSV row labels. No use of directions.py.
    cert = rows("certificate")
    assert len(cert)==39
    names = list(cert[0])[4:]
    assert len(names)==41 and len(set(names))==41
    matrix = []
    for row in cert:
        x,y,z = (int(row[k]) for k in ("x","y","z"))
        assert (y==z)==(row["family"]=="isotropic")
        line = []
        for key in names:
            i,j,k = map(int,key[1:].split("_"))
            assert i+2*j+3*k<=8
            def moment(t):
                a,b,c = 2*x+t*(y-x),2*x+t*(z-x),2*x
                return (a+b+c)**i*(a*b+b*c+c*a)**j*(a*b*c)**k
            value = moment(2)+moment(0)-2*moment(1)
            assert int(row[key])==value
            line.append(value)
        assert line[:2]==[0,0]
        matrix.append(line[2:])
    # Exact rational independence with a second modulus and an independent eliminator.
    m = 1000033
    assert sp.isprime(m)
    n = len(matrix)
    for j in range(n):
        k = next(i for i in range(j,n) if matrix[i][j]%m)
        matrix[j],matrix[k] = matrix[k],matrix[j]
        factor = pow(matrix[j][j],-1,m)
        for i in range(j+1,n):
            c = matrix[i][j]*factor % m
            matrix[i] = [(x-c*y)%m for x,y in zip(matrix[i],matrix[j])]
    design = np.loadtxt(OUT/"observers.csv",delimiter=",",skiprows=1)
    assert np.linalg.matrix_rank(design)==10
    print("Every entry of the degree-eight matrix, an independent prime and ten observers OK")


def verify_angular():
    """Recover each spectrum by trace/determinant and check exact duality with fractions."""
    from itertools import combinations_with_replacement
    from fractions import Fraction as F
    from math import comb
    grid = list(combinations_with_replacement(range(4), 3))
    columns = ["f%d%d%d" % q for q in grid]
    tests = rows("angular")
    assert len(tests) == 28
    mat = []
    for k, row in enumerate(tests, 1):
        assert int(row["row"]) == k
        a, b, c, d, e, f = (F(row[key]) for key in "ABCDEF")
        cells = []
        for h, key in enumerate(("axis_2", "diagonal", "axis_1")):
            p = F(h, 2)
            single = 3*a+2*((1-p)*d+p*e)
            trace = 3*(p*b+(1-p)*c)+2*f+(1-p)*b+p*c
            determinant = 3*b*c+2*f*((1-p)*b+p*c)
            roots = [(i, j) for i, j in combinations_with_replacement(range(4), 2)
                     if i+j == trace and i*j == determinant]
            assert len(roots) == 1
            point = tuple(sorted((*roots[0], single)))
            cells.append(grid.index(point))
            assert columns[cells[-1]] == row[key]
        v = [0]*20
        for i, weight in zip(cells, (1, -2, 1)):
            v[i] += weight
        assert v == [int(row[key]) for key in columns]
        assert sum(v) == 0 and sum(x*sum(p) for x, p in zip(v, grid)) == 0
        mat.append(v)
    M = sp.Matrix(mat)
    assert M[:20, :].rank() == 16 and M.rank() == 18
    for count, limit in ((22, F(29, 2)), (28, F(13, 2))):
        active = list(range(20))+[21, 27] if count == 22 else list(range(28))
        assert M[active, :].rank() == 18
        certs = get("stability", tests=count)
        assert [row["target"] for row in certs] == columns[1:-1]
        assert max(F(row["factor"]) for row in certs) == limit
        for i, row in enumerate(certs, 1):
            w = [F(row[key]) for key in columns]
            l = [F(row[f"L{j:02d}"]) for j in range(1, 29)]
            assert w[0] == w[-1] == 0
            assert all(not l[j] for j in range(28) if j not in active)
            assert max(abs(sum(x*y for x, y in zip(w, mat[j]))) for j in active) == 1
            assert w[i] == F(row["factor"]) == sum(map(abs, l))
            # Apply the full matrix, retaining both calibration columns.
            for h in range(20):
                expected = F(int(h == i))
                if h == 0:
                    expected -= 1-F(sum(grid[i]), 9)
                elif h == 19:
                    expected -= F(sum(grid[i]), 9)
                assert sum(mat[j][h]*l[j] for j in active) == expected
    mesh = rows("refinement")
    assert [int(row["m"]) for row in mesh] == [1, 2, 3, 4, 8, 16]
    for row in mesh:
        m = int(row["m"])
        n = comb(3*m+3, 3)
        assert [int(row[i]) for i in ("levels", "states", "tests", "rank")] == [
            3*m+1, n, n+8, n-2]
        assert int(row["depth"]) == (3 if m > 1 else 0)
        assert F(row["factor_upper"]) == (8 if m > 1 else F(13, 2))
    print("28 same-speed angular tests, 36 exact extremal pairs and all refinements OK")


def documents():
    import pymupdf
    for lang in ("zh","en"):
        paper = pymupdf.open(HERE/f"paper-{lang}.pdf")
        assert len(paper)==58 and [p for _,_,p in paper.get_toc()]==list(range(2,59))
        urns = set()
        internal = 0
        for page in paper:
            assert "\ufffd" not in page.get_text()
            for link in page.get_links():
                if "uri" in link:
                    urns.add(link["uri"])
                if "page" in link:
                    assert 0<=link["page"]<len(paper)
                    internal += 1
        assert internal>30 and len(urns)>30
        print(lang,len(paper),"pages,",len(urns),"distinct URIs,",internal,"internal links")
    for path in (HERE/"README.md",HERE/"README.en.md",HERE/"DATA.md"):
        links = re.findall(r"\]\(([^)]+)\)",path.read_text(encoding="utf-8"))
        for loc in links:
            if not loc.startswith(("https://","#")):
                assert (HERE/loc.split("#")[0]).exists(), (path,loc)
        if path.name=="DATA.md":
            assert {str(v.relative_to(HERE)) for v in OUT.glob("*.csv")}<=set(links)


def run():
    d = load()
    check_readings(d)
    validate_model(d)
    validate_hidden()
    verify_certificate()
    verify_metric(d)
    verify_angular()
    page = (HERE/"explore.html").read_text(encoding="utf-8")
    chart = json.loads(page.split('<script id="tables" type="application/json">')[1].split("</script>")[0])
    assert chart==tables()
    assert len(chart["slices"])==121
    print("Offline experiment data OK")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--documents",action="store_true")
    opts=parser.parse_args()
    if not __debug__:
        raise RuntimeError("Checks require Python without -O.")
    run()
    if opts.documents:
        documents()
