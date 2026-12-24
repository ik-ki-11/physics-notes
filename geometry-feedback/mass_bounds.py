"""Independent enclosures of the leading mass-dependent coefficients.

Evolve unphased KG moments with polynomial coefficients, rather than the
amplitude equation in masses.py. All Taylor truncations and the final
infinite interval are enclosed. Restricted to k=2 and the tabulated masses.
"""
import json
from pathlib import Path

from flint import arb as R, ctx

ROOT = Path(__file__).resolve().parent
TABLE = ('0.1','0.5','1','1.05','1.2','1.6')
BRACKET = ('1.509732','1.509734')
BITS = 896


def require(p):
    if not p:
        raise ArithmeticError('Coefficient enclosure failed.')


def peak(row):
    y = R(0)
    for x in row:
        y = y.max(abs(x).upper())
    return y.upper()


def inverse(n2,j,u,v,w):
    """Inverse of j I - the stationary moment generator."""
    p = (j*v+w-n2*u/2)/(j*j+2*n2)
    return (u+2*p)/j,p,(w-n2*p)/j


def at(points,h,radius):
    out = []
    for row in points:
        y = R(0)
        for a in reversed(row):
            y = y*h+a
        out.append(y+R(0,radius))
    return out


def step(mu,s,initial,h,N):
    """Taylor in w=1-s_new/s. T=s_new D=(1-alpha)(1-w) d/dw / 2."""
    K = 8
    n2 = K+mu*mu
    kappa = K/(2*n2)
    a = s*s
    al = [a,-2*a,a]
    be = [(1-a)/2,a,-a/2]            # (1-alpha)/2
    om = [(mu*mu-1+9*a)/2,-9*a,9*a/2]
    d = [be[0],be[1]-be[0],be[2]-be[1],-be[2]]
    al2 = [a*a*i for i in (1,-4,6,-4,1)]
    singular = initial is None
    if singular:
        c = K/(8*n2)
        initial = [R(1),R(0),n2/2,-c,R(0),4*c*c,R(0),-2*n2*c*c]
    rows = [[i] for i in initial]
    A,P,Q,B,V,C,U,W = rows
    ba,bp = [],[]
    for m in range(N-1):
        j = m+1
        l = j if singular else m
        def dot(seq,coef):
            return sum((coef[i]*seq[l-i] for i in range(int(singular),min(len(coef),l+1))),R(0))
        def remainder(row):
            return sum((d[i]*(l+1-i)*row[l+1-i]
                        for i in range(2 if singular else 1,min(l,3)+1)),R(0))
        def response(x,p,q):
            return [2*(p[l] if not singular else 0)-remainder(x),
                    (q[l] if not singular else 0)-dot(p,be)-dot(x,om)-remainder(p),
                    -2*(dot(q,be)+dot(p,om))-remainder(q)]
        def ordinary(values):
            return [b/(j*d[0]) for b in values]
        g = response(A,P,Q)
        for row,val in zip((A,P,Q),inverse(n2,j,*g) if singular else ordinary(g)):
            row.append(val)

        def source(seq,coef):
            return sum(coef[i]*seq[l-i] for i in range(min(len(coef),l+1)))
        q1 = (V[l] if not singular else 0)-remainder(B)
        q2 = -3*dot(V,be)-4*dot(B,al)-kappa*source(A,al2)-remainder(V)
        if singular:
            B.append((j*q1+q2)/(j*j+4))
            V.append((j*q2-4*q1)/(j*j+4))
        else:
            u,v = ordinary([q1,q2])
            B.append(u)
            V.append(v)
        def convolution(X,i):
            return sum((B[r]*X[i-r] for r in range(i+1)),R(0))
        if not ba and l:
            ba.append(B[0]*A[0])
            bp.append(B[0]*P[0])
        ba.append(convolution(A,l))
        bp.append(convolution(P,l))
        g = response(C,U,W)
        g[1] -= (K//2)*source(ba,al)
        g[2] -= K*source(bp,al)
        for row,val in zip((C,U,W),inverse(n2,j,*g) if singular else ordinary(g)):
            row.append(val)

    if singular:
        require(N==768 and h==R(1)/2)
        # Neumann tail estimate at weighted radius 4/5 from the manuscript.
        for row in rows:
            acc = R(0)
            for a0 in reversed(row):
                acc = acc*R(4)/5+abs(a0)
            require(acc<10**5)
        return at(rows,h,10**16*(R(5)/8)**N)
    # Cauchy bound on |w|<=1/2. Triangular forcing permits separate bounds.
    r = R(1)/2
    am = a*(1+r)**2
    bm = (1+am)/2
    lm = (abs(mu*mu-1)+9*am)/2
    scale = 2/((1-am)*(1-r))
    ma = scale*(2+2*bm+2*lm)
    mb = scale*(1+3*bm+4*am)
    Amax = peak(initial[:3])*(ma*r).exp()
    Bmax = (peak(initial[3:5])+r*scale*kappa*am**2*Amax)*(mb*r).exp()
    Cmax = (peak(initial[5:])+r*scale*K*am*Amax*Bmax)*(ma*r).exp()
    tail = peak([Amax,Bmax,Cmax])*(h/r)**N/(1-h/r)
    return at(rows,h,tail)


def endpoint(mu,s,data):
    """From scaled moments at finite s to the infinite future by Duhamel bounds."""
    n2 = 8+mu*mu
    light = 2*mu*mu<R(9)/4
    p = R(3)/2-(R(9)/4-2*mu*mu).sqrt() if light else R(3)/2
    om2 = 2*mu*mu-R(9)/4
    D = 3-2*p
    g = 2/(1-s*s)
    def rescale(X,P,Q):
        b = s**(2-2*p)
        t = p-1
        return [b*X,b*(t*X+g*P),b*(t*t*X+2*g*t*P+g*g*Q)]
    y = rescale(*data[:3])
    z = rescale(*data[5:])
    B,V = data[3],g*data[4]
    # Propagator norms and a uniform quadratic remainder estimate.
    k = (1+1/D)**2 if light else (1+om2.sqrt().max(1/om2.sqrt()))**2
    k = k.max(R(2)).upper()
    m = peak(y+z+[B,V,R(1)])
    err = (512*k**3*m*m*s*s).upper()
    require(err<k*m)
    def invariant(row):
        a,b,c = row
        return (a+2*b/D+c/D**2 if light else (a+c/om2)/2)+R(0,err)
    I,J = invariant(y),invariant(z)
    geom = 2*(B+V/3+R(0,err))**2
    factor = (3*p/4 if light else mu*mu)/n2
    field,direct = factor*J,factor*I
    require(field.rel_accuracy_bits()>30 and geom.rel_accuracy_bits()>30 and direct>0)
    return {'mass':mu,'exponent':2*p,'field':field,'direct':direct,
            'geometry':geom,'ratio':field/direct,'field_w':-1+2*p/3,'tail_error':err}


def enclose(mass,steps=112):
    if mass not in TABLE+BRACKET:
        raise ValueError('Proof settings are for the listed mass ratios.')
    with ctx.workprec(BITS):
        mu = R(mass)
        s = R(1)/2
        vals = step(mu,R(1),None,s,768)
        for i in range(steps):
            vals = step(mu,s,vals,R(1)/4,688 if i<3 else 480)
            s = s*3/4
        ans = endpoint(mu,s,vals)
        return {key:v.str(19,more=True) for key,v in ans.items()}


if __name__=='__main__':
    results = []
    for mass in TABLE:
        row = enclose(mass)
        print(row,flush=True)
        results.append(row)
    (ROOT/'data'/'mass_bounds.json').write_text(json.dumps(results,indent=2)+'\n')
    bracket = [enclose(m,steps=116) for m in BRACKET]
    with ctx.workprec(BITS):
        require(R(bracket[0]['field'])<0 and R(bracket[1]['field'])>0)
    print(bracket)
    (ROOT/'data'/'sign_change.json').write_text(json.dumps(bracket,indent=2)+'\n')
