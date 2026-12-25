"""A small, offline arithmetic check. Only the Python standard library is used.

The high-dimensional optimisation and coverage are checked by reproduce.py.
"""
from csv import DictReader
from math import comb,exp,fsum,hypot,sqrt
from pathlib import Path

ROOT=Path(__file__).resolve().parent


def table(name,source="data"):
    with (ROOT/source/(name+".csv")).open(encoding="utf-8") as f:
        return list(DictReader(f))


def number(row,*keys):
    return tuple(float(row[k]) for k in keys)


def tail(n,p,k):
    return fsum(comb(n,i)*p**i*(1-p)**(n-i) for i in range(k,n+1))


def best_power(n,p,q):
    # With q > p, the most powerful test rejects for large marked counts.
    for k in range(n,-1,-1):
        a=tail(n,p,k+1)
        if tail(n,p,k)>=.05:
            coin=(.05-a)/(tail(n,p,k)-a)
            return tail(n,q,k+1)+coin*comb(n,k)*q**k*(1-q)**(n-k)
    raise ArithmeticError()


def main():
    lep=table("lep","inputs")
    first=lep[10]
    E,low,high,y,s=number(first,"E","low","high","y","sd")
    assert (E,low,high)==(188.6,-1.,-.8)
    x,sd=(high-low)*y,(high-low)*s
    r=[z for z in table("aperture_bins") if z["block"]=="lep" and z["row"]=="2"]
    a,b=number(r[0],"vector","alternate")
    assert all(abs(float(z["alternate"])-float(z["vector"]))<1.e-10 for z in r[1:-1])
    assert abs(sum(float(z["alternate"])-float(z["vector"]) for z in r))<1.e-10
    print("1  LEP 后向一格 / backward bin at 188.6 GeV")
    print(f"   ({high:g} − ({low:g})) × ({y:.3f} ± {s:.3f}) = {x:.4f} ± {sd:.4f} pb")
    print(f"   Vector / higher waves = {a:.6f} / {b:.6f} pb")
    print(f"   |Δ| / error = {abs(a-x)/sd:.3f} / {abs(b-x)/sd:.3f}")
    print("2  SLD 两条带 / two SLD bands")
    pol=table("polar","inputs")
    for run in ("9495","9798"):
        pts=[(abs((u+v)/2),r) for row in pol if row["run"]==run
             for u,v,r in [number(row,"low","high","events")]]
        den=sum(x for z,x in pts if z<.7)
        num=sum(x for z,x in pts if .1<z<.2 or .4<z<.5)
        print(f"   {run}    {num:.2f} / {den:.2f} = {100*num/den:.3f}%")
    print("3  二项判别 / binomial decision")
    p,q=number(table("bit_cost")[1],"p0","p1")
    false,power=tail(27,p,24),tail(27,q,24)
    entries=[]
    for r in table("bit_masks"):
        if r["case"]!="corners":
            continue
        aa,bb=number(r,"null_upper","alt_lower")
        entries.append((best_power(26,aa-2.e-6,bb+2.e-6) if bb>aa else .05,r["mask"]))
    best,mask=max(entries)
    assert len(entries)==126 and best<.80 and false<.05 and power>.80
    print(f"   26  upper bound among 126 orientations = {best:.6f}   {mask}")
    print(f"   27  size ≤ {false:.8f} (rounded)   power ≥ {power:.8f} (rounded)")
    print("4  光子投影 / photon projection")
    chart=table("filter")
    d=[fsum(float(z[key])/float(z["k"]) for z in chart) for key in ("plus","minus")]
    H=fsum(.25/x for x in d)
    vals=[]
    err=[]
    energies=table("energies")
    for i,r in enumerate(lep):
        w=number(energies[i//10],"weight")[0]
        k=number(chart[i%10],"k")[0]
        low,high,y,s=number(r,"low","high","y","sd")
        vals.append(w*k*(high-low)*y)
        err.append(w*k*(high-low)*s)
    x=fsum(vals)
    sd=sqrt(.98*fsum(v*v for v in err)+.02*fsum(err)**2)
    print(f"   H = {H:.8f}   LEP = {x:.8f} ± {sd:.8f}   gap = {(H-x)/sd:.4f}")
    assert abs(H-1)<1.e-10 and 3.46<(H-x)/sd<3.47
    print("5  偏差预算 / calibration allowance")
    rows=[r for r in table("linear") if r["case"]=="one_more"]
    wr=next(float(r["wr"]) for r in table("common") if r["case"]=="one_more")
    se=next(float(r["error"]) for r in table("common") if r["case"]=="one_more")
    shifts=[]
    for src in ("lep","9495","9798"):
        t=[number(r,"data","sd","coefficient") for r in rows if r["source"]==src]
        v=[s*a for y,s,a in t]
        den=(sqrt((wr*se)**2+.98*fsum(y*y for y in v)+.02*fsum(abs(y) for y in v)**2)
             if src=="lep" else hypot(*v))
        eps=.03 if src=="lep" else .005
        shifts.append(eps*fsum(abs(y*a) for y,s,a in t)/den)
    print(f"   LEP / SLD / SLD = {shifts[0]:.4f}, {shifts[1]:.4f}, {shifts[2]:.4f}")
    print(f"   Joint displacement ≤ {hypot(*shifts):.6f} (rounded)")
    assert hypot(*shifts)<1.
    print("6  一个比特 / one binary reply")
    y0,k,t,lo,core,aug,b=number(table("flag")[0],"anchor","k","trial",
        "reference_se_min","core_se_max","augmented_se_max","other_bias_max")
    # Use the saved support bounds. certificate.py rebuilds those bounds.
    val,err=.2*float(first["y"]),.2*float(first["sd"])
    lower=y0+(t*lo-4*core-b)/k
    diff=t*lo-4*aug-b-k*(1.03*(a+2*.017)-y0)
    passed=0<err<=.017 and abs(val-a)<=2*err
    assert lower>.176 and diff>.035 and passed
    print(f"   Backward floor = {lower:.7f} pb    margin = {diff:.7f}")
    print(f"   {a-2*err:.6f} ≤ {val:.6f} ≤ {a+2*err:.6f}    answer = {int(passed)}")
    print("7  新计数器 / new counter, hypothetical")
    def cdf(k,mu):
        term=exp(-mu)
        value=term
        for j in range(1,k+1):
            term*=mu/j
            value+=term
        return value
    def invert(k,p):
        lo,hi=0.,120.
        for _ in range(60):
            mid=(lo+hi)/2
            if cdf(k,mid)>p:
                lo=mid
            else:
                hi=mid
        return hi
    u,v=.176*.97,.1124*1.03
    for j in range(40):
        f0=invert(j,.05)/u
        f1=invert(j,.80)/v
        if f0<=f1:
            break
    assert j==39 and f0<=298.5<=f1
    print(f"   k = {j}    {f0:.6f} ≤ L ≤ {f1:.6f}  (inverse pb)")
    print(f"   L = 298.5    size = {cdf(j,298.5*u):.6f}    power = {cdf(j,298.5*v):.6f}")
    print("8  留数中自旋 1 的份额 / spin 1 share of the pole residue")
    for item in table("witness"):
        if item["designed"]!=item["evaluated"]:
            continue
        label=item["recipe"]
        z=[r for r in table("witness_waves") if r["recipe"]==label]
        assert int(z[0]["J"])==1
        keys=[u+t for u in ["LL","LR","RL","RR"] for t in ["_re","_im"]]
        norm2=[fsum(c*c for c in number(r,*keys)) for r in z]
        f=norm2[0]/fsum(norm2)
        assert abs(f-float(item["share"]))<1.e-10
        assert float(item["T"])<4 and float(item["scan_norm"])<8
        print(f"   {label:10s}   {f:.6%}    T = {float(item['T']):.5f}")
    print("OK   完整复算 / full check   python reproduce.py --check")


if __name__=="__main__":
    main()
