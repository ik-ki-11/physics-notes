"""Ball-arithmetic calculation of the angular sum and its real roots.

No import of response.py. Recurrence, analytic polynomial composition, initial
tuning and angular factors are evaluated using Arb. See the accompanying
tail argument. This is a numerical certificate for the specified equations,
not an error estimate for their physical interpretation.
"""
import json
from pathlib import Path

from flint import ctx,arb as R,arb_poly as Poly

DEG = 288                    # keep powers 0..287
PREC = 448                   # binary bits
Z = Poly([0,1])
S = 1-Z
A = S*S
B = S*(1-A)
C = (1-A)**2
BUDGET = '1e-28'            # scalar error radius incl. derivatives up to order 3
ROOT = Path(__file__).resolve().parent


def check(test,msg):
    if not test:
        raise ArithmeticError(msg)


def scalar_series(n,L):
    """D f, D w on the acoustic channel. w=sqrt(2) times the velocity."""
    d = L-3
    Q = 2*n-1/n+(1-A)*(1/(2*n))
    slip = (n+(R(L)/4-1)/n)/d
    ax = (3*B)*(R(1)/(2*d))
    ay = L*R(1)/2-3*A*(R(1)/2)-9*C*(R(1)/(4*d))
    bx = A*(R(1)/d)-R(1)/3
    rx = 3*B*(Q*(R(1)/d)-1/(2*n))*(R(1)/2)
    ry = A*Q*(R(1)/d)
    x,y = [],[]
    for j in range(DEG):
        f,g = rx[j],ry[j]
        if j:
            f += x[-1]*(j-1)/2
            g += y[-1]*(j-1)/2
        for m in range(1,min(j,4)+1):
            f += ax[m]*x[-m]+ay[m]*y[-m]
            g += bx[m]*x[-m]-ax[m]*y[-m]
        den = j*j-ay[0]*bx[0]
        x.append((j*f+ay[0]*g)/den)
        y.append((j*g+bx[0]*f)/den)
    f,w = Poly(x),Poly(y)
    p = (3*(1-A)*w*(R(1)/2)-S*(Q+f))*(R(1)/d)
    psi = S*p+A*slip
    J = ((4*n*n+2*A)*psi+2*B*w+C*(1/n)+
         ((4-R(L)/2)*A-3*A*A-1)*slip)
    r,dr = oscillate(J*(R(1)/2),2*n*n)
    return f,w,p,r,dr


def oscillate(src,om2):
    x,y = [],[]
    for j in range(DEG):
        fx,fy = R(0),src[j]
        if j:
            fx += (j-1)*x[-1]/2
            fy += (j-1)*y[-1]/2
        den = j*j+om2
        x.append((j*fx+fy)/den)
        y.append((j*fy-om2*fx)/den)
    return Poly(x),Poly(y)


def tensor_series(n,L):
    t,dt = oscillate((A-2)*(1/n),R(L)/2)
    h = (4*A*(1/n)-2*S*dt-t)*(1/(L+R(1)/2))
    r,dr = oscillate(h*(R(1)/2),2*n*n)
    return t,dt,h,r,dr


def check_sizes(rows,radii):
    for row in rows:
        check(row.degree()<=DEG+2,'Unexpected degree')
        check(all(abs(v)<R('1e-80') for v in row.coeffs()[DEG-8:]),'Tail test')
        check(sum(abs(v)*a for v,a in zip(row.coeffs(),radii))<R(1e6),'Profile norm')


def calculate(n,ell,spin,radii):
    L = ell*(ell+2)
    d = L-3
    K = n*n-1
    psi = phi = h = er = Poly([])
    if spin==1:
        eg = 8*A*A*(R(1)/d)
        return eg-A*eg[0],eg,eg[0]*2
    if spin==0:
        seq = scalar_series(n,L)
        f,w,p,r,dr = seq
        slip = (n+(R(L)/4-1)/n)/d
        phi = S*p
        psi = phi+A*slip
        g = A*w+B*(1/(2*n))
        eg = -2*d*psi*psi+6*(1-A)*p*g-3*g*g
        er = A*(2*f*f*(R(1)/3)+L*w*w)
        ag0 = 4*(2*phi[0]*(2*n-1/n+2*f[0])+(d+3)*phi[0]**2)
    else:
        seq = tensor_series(n,L)
        t,dt,h,r,dr = seq
        eg = (L*h*h+A*(2*t+h)**2*(R(1)/2))*(R(1)/4)
        ag0 = R(0)
    check_sizes(seq,radii)
    # Sum kinetic, gradient and mass terms analytically before evaluation.
    kinetic = (C-2*n*n*A)*r-2*B*dr-3*(C*(R(1)/2)-n*n*A)*psi-C*phi
    gradient = A*(2*K*r-(K-R(L)/2)*psi-h)
    mass = 2*r-3*psi
    em = 2*(kinetic+gradient+mass)*(1/n)
    e = eg+em+er
    return e-A*e[0],eg,(2*eg[0]+ag0)/3


def weighted(k,case='tuned',N=3,cosine=0):
    """Assemble polynomials of u^2 E using outward-rounded weights."""
    check(k in (2,4,1024),'Certified parameters require k=2, 4 or 1024.')
    check(case in ('tuned','single','phase'),'Unknown weights')
    check(case!='tuned' or k==1024,'The tuning requires k=1024.')
    check(case!='phase' or (k==N==2 and cosine in [-1,0,1]),'Phase check uses k=N=2.')
    n = R(k+1)
    x = n*n
    theta = k*R.pi()/(2*n)
    radii = [(R(21)/20)**j for j in range(DEG+5)]
    E0,E1,G0,G1 = [Poly([]) for _ in range(4)]
    W0,W1 = R(0),R(0)
    ws = R(0)
    per_sector = []
    minima = []
    for spin in (0,1,2):
        start = E0
        lowest = R("1e50")
        for ell in range((2,3,2)[spin],2*k-spin+1,2):
            e,g,w = calculate(n,ell,spin,radii)
            if spin!=1:
                lead = inflate(e(1))
                check(lead>0,"Nonpositive individual late coefficient")
                lowest = lowest.min(lead)
            a = R(ell+(spin==1))/2
            if case=='phase':
                base = ([R(6),R(52)/5],[R(40)],[R(320)/3])[spin]
                extra = ([R(1)/2,R(11)/10],[-R(14)/3],[R(32)/3])[spin]
                ix = (ell-2)//2
                wt = (base[ix]+cosine*extra[ix])/(N*x)
            elif spin==0:
                wt = ell/x
            elif spin==1:
                wt = 2*a*(1-a*a/x)
            else:
                wt = 2*a*(a+1)*(x-a*a)*(x-(a+1)**2)/((2*a+1)*x)
            if spin==0 and case=='tuned':
                v = (1-((ell+1)*theta).sin()/((ell+1)*theta.sin()))/x
                E1 += v*e
                G1 += v*g
                W1 += v*w
                ws += abs(v)
            ws += abs(wt)
            E0 += wt*e
            G0 += wt*g
            W0 += wt*w
        per_sector.append(E0-start)
        if spin!=1:
            minima.append(lowest)
    check(ws<R('1e13'),'Weight sum')
    mix = -W0/W1 if case=='tuned' else R(0)
    if case=='tuned':
        check(0<mix and mix<1,'Tuning')
    E = E0+mix*E1
    G = G0+mix*G1
    per_sector[0] += mix*E1
    return E,G,mix,per_sector,minima


def inflate(v):
    return v+R(0,BUDGET)


def sign(x):
    return int(x>0)-int(x<0)


def compact(v,digits=24):
    return v.str(digits,more=True)


def interval_roots(poly,bits=84):
    """Exhaust [0,1] by signed or monotone intervals. Only simple roots allowed."""
    der = poly.derivative()
    out = []
    stack = [(R(0),R(1))]
    while stack:
        l,h = stack.pop()
        c = (l+h)/2
        ball = l.union(h)
        # Centering the derivative test avoids excessive Horner interval inflation.
        if sign(inflate(poly(c))+inflate(der(ball))*(ball-c)):
            continue
        if sign(inflate(der(ball))):
            sl,sh = sign(inflate(poly(l))),sign(inflate(poly(h)))
            check(sl*sh!=0,'Undecidable endpoint')
            if sl!=sh:
                while h-l>R(2)**(-bits):
                    mid = (l+h)/2
                    sm = sign(inflate(poly(mid)))
                    check(sm!=0,'Refine the truncation budget')
                    if sm==sl:
                        l = mid
                    else:
                        h = mid
                out.append(l.union(h))
        else:
            check(h-l>R(2)**(-60),'Multiple or undecidable root')
            stack.extend([(c,h),(l,c)])
    return out


def amplitudes(k,N,E,roots):
    """Sharp suprema on 1 <= u < infinity, factored by X=n*ell_P/R.

    E(z) = u^2 e.  The uncompensated one-body energy is eps*s^2*W.
    The derivative sign of E/W is the sign of W*E'-W'*E.
    Use the pressure windows from the same root isolation, not a sample grid.
    """
    n = R(k+1)
    W = (3+4*(n*n-1)*A+A*A)*(1/(4*n*n))
    d = E.derivative()
    M = W*d-W.derivative()*E
    check(inflate(M(0))>0 and not interval_roots(M),'Monotone occupation ratio')
    def ratio(z):
        return inflate(E(z))/(2*R.pi()*n*W(z))
    peak = interval_roots(S*d-2*E)
    check(len(peak)==1,'Density maximum')
    z = peak[0]
    height = A(z)*inflate(E(z))
    active = interval_roots(3*d-S*d.derivative())
    extrema = [(-S(z)**3)*inflate(d(z)) for z in [R(0),*active,R(1)]]
    check(all(abs(t)<-extrema[0] for t in extrema[1:]),'Acceleration magnitude')
    factor = 2*N/(3*R.pi()**2*n*n)
    dust = max(roots['-0.05']+roots['0.05'])
    vacuum = max(roots['-1.05']+roots['-0.95'])
    # Subtract the matching first-order radiation change: W - s^2.
    # Both numerator and denominator vanish at z=0. Divide them by z.
    red = Poly(E.coeffs()[1:])
    denominator = (1+S)*(3-A)
    slope = denominator*red.derivative()-denominator.derivative()*red
    stationary = interval_roots(slope)
    check(len(stationary)==1 and inflate(slope(0))<0 and inflate(slope(1))>0,
          'Matched-denominator ratio')
    def matched(z):
        return (2*n/R.pi())*inflate(red(z))/denominator(z)
    check(matched(R(0))>matched(R(1)),'Maximum at static endpoint')
    return {'u_at_max_e':compact(1/(1-z),16),'max_e':compact(height,16),
            'active_extrema_u':[compact(1/(1-v),16) for v in active],
            'active_values':[compact(v,16) for v in extrema],
            'monotone_ratio':True,'direct_X2':compact(ratio(R(1)),16),
            'dust_window_X2':compact(ratio(dust),16),
            'vacuum_window_X2':compact(ratio(vacuum),16),
            'density_Lambda_X4':compact(2*factor*height,16),
            'acceleration_Lambda_X4':compact(-factor*extrema[0],16),
            'matched_X2':compact(matched(R(0)),16),
            'matched_X2_at_2':compact(matched(R(1)/2),16),
            'matched_minimum_u':compact(1/(1-stationary[0]),16),
            'X_for_matched_parity':compact(1/matched(R(0)).sqrt(),16),
            'X_for_parity':compact(1/ratio(R(1)).sqrt(),16)}


def axial_focusing():
    """The two pressure zeros and focusing ratios for the k=2 axial contrast."""
    with ctx.workprec(PREC):
        n=R(3)
        rad=[(R(21)/20)**j for j in range(DEG+5)]
        y,_,_=calculate(n,2,2,rad)
        y*=R(4)/9
        p=-(y+S*y.derivative())*(R(1)/3)
        t,_,h,_,_=tensor_series(n,8)
        gap=(A*(2*t+h)**2*(R(1)/4)+4*h*h*(R(1)/3))*(R(4)/9)
        red=Poly(y.coeffs()[1:])
        check(y[0].contains(0) and red[0]>0 and not interval_roots(red),
              'Axial density positivity')
        roots=interval_roots(p,bits=72)
        check(len(roots)==2,'Axial zeros')
        rows=[]
        shifts,weights=[],[]
        for z in roots:
            density,deficit=inflate(y(z)),inflate(gap(z))
            fraction=1-deficit/density
            check(0<fraction<1,'Null focusing differs from dust')
            # The polynomials hold u^2 times the quadratic coefficients.
            # At a pressure zero the actual Ricci increment is F2 - deficit/u^2.
            gamma=3*deficit/2
            weight=3*(density-deficit)/2
            shifts.append(gamma)
            weights.append(weight)
            rows.append(dict(u=compact(1/(1-z),16),F2=compact(A(z)*density,16),
                             focusing_over_dust=compact(fraction,16),
                             gamma=compact(gamma,16),weight=compact(weight,16)))
        # Match the entire volume history, allow one free constant curvature.
        # Two closed error intervals first meet at the minimax solution.
        g1,g2=shifts
        w1,w2=weights
        check(g1>g2>0 and w1>0 and w2>0,'Two distinct curvature shifts')
        bound=(g1-g2)/(w1+w2)
        optimal=(g1*w2+g2*w1)/(w1+w2)
        check(R('0.64335')<bound<R('0.64336'),'Refit error bound')
        return dict(zeros=rows,late=compact(R(2)/3-inflate(gap(1))/inflate(y(1)),16),
                    curvature_fit=dict(gamma=compact(optimal,16),
                                       min_max_relative_error=compact(bound,16)))


def certificate(k=1024,case='tuned',N=3,cosine=0,roots=True):
    with ctx.workprec(PREC):
        E,G,mix,sectors,minima = weighted(k,case,N,cosine)
        e = inflate(E(R(1)/2))
        ep = E.derivative()
        p = -(E+S*ep)*(R(1)/3)
        check(E[0].contains(0) and 0 not in ep[0],'Origin')
        w2 = inflate(p(R(1)/2))/e
        c2,c3,c4 = inflate(E(1)),inflate(-ep(1)),inflate(ep.derivative()(1))/2
        ans = {'k':k,'case':case,'mix':compact(mix),'cosine':cosine,'E_at_2':compact(e/4),
               'w_at_2':compact(w2),'pressure_at_1':compact(inflate(p(0))),
               'C2':compact(c2),'C2_geom':compact(inflate(G(1))),
               'C3':compact(c3),'C4':compact(c4),
               'min_C2_scalar_tensor':[compact(z) for z in minima],
               'C3_by_sector':[compact(inflate(-g.derivative()(1))) for g in sectors]}
        if roots:
            # E(0) is exactly zero. E(z)/z is positive if its value at 0
            # is positive and its zero set is empty.
            red = Poly(E.coeffs()[1:])
            check(red[0]>0 and not interval_roots(red),'Positive energy on 0<z<=1')
            ans['roots_in_u'] = {}
            root_z = {}
            for target in ['-1.05','-1','-0.95','-0.05','0','0.05']:
                r = interval_roots(p-R(target)*E)
                root_z[target] = r
                ans['roots_in_u'][target] = [compact(1/(1-v),16) for v in r]
            rootsA = interval_roots(ep)
            ans['roots_in_u']['active'] = [compact(1/(1-v),16) for v in rootsA]
            if case=='tuned':
                ans['amplitudes'] = amplitudes(k,N,E,root_z)
        return ans


if __name__=='__main__':
    rows = [certificate(),certificate(2,'single',1,roots=False),
            certificate(4,'single',1,roots=False)]
    for c in (-1,0,1):
        rows.append(certificate(2,'phase',2,c,roots=False))
    raw = json.dumps(rows,indent=2)+'\n'
    (ROOT/'data'/'intervals.json').write_text(raw)
    print(raw)
    proof = json.dumps(axial_focusing(),indent=2)+'\n'
    (ROOT/'data'/'focusing.json').write_text(proof)
    print(proof)
