"""Independent interval proof for the radius-doubling example at k=1024.

Uses only python-flint Arb ball arithmetic, the closed scalar trace equation,
and an exact Green kernel. No imports from any of the simulation modules.
Uncertainties enclose the infinite series remainder, including all retained
angular degrees. A second independent test brackets a finite cross zero. They do not bound the error of the physical model.
"""
from flint import arb as R, ctx
import json
from pathlib import Path

K, N, P, TERMS = 1024, 3, 1025, 120


def green(omega2, initial, slip=None):
    """Return Y and Y'/sqrt(2) at u=2, y=1/3. Y=u^2 psi or Y=u h.
    Coefficients of the decaying source are f_n. g_n is the nth
    coefficient of (c/sqrt(2))*f, summed by parity for the scalar.
    """
    scalar = slip is not None
    p = R(P)
    y = R(1)/3
    j = R(5)/4 if scalar else R(1)
    const = R(2) if scalar else R(1)/2
    cp = 2*j*j-const
    a = initial
    b = R(0)
    sums = [R(0),R(0)]
    power = R(1)
    for n in range(1,TERMS+1):
        power *= y
        if scalar:
            Hsq = 0 if n % 2 else 4*n
            f = (Hsq-8*n)/(3*p)+8*n*(n%2)*slip+2*Hsq*initial
            g = f+2*sums[n%2]
            sums[n%2] += f
        else:
            f = 8*(-1)**n/p+4*n*initial
            g = f/2+sums[0]
            sums[0] += f
        num = 2*(j+n)*g+(omega2-2*n*j)*f
        pref = power/((omega2+const)*(2*n*n+omega2))
        a += pref*num
        b += pref*(n*num+cp*(g-n*f))
    h = TERMS+1
    tail = 200*p*h*h*y**h/(1-y*(R(h+1)/h)**2)
    if not tail < R("1e-45"):
        raise ArithmeticError("Recheck cutoff.")
    err = R(0,"1e-45")
    return a+err,b+err


def scalar(a):
    """Unit angular weight. All rates divided by sqrt(2) before squaring."""
    p = R(P)
    L = R(4*a*(a+1))
    d = L-3
    D,Q = p-L/(4*p),2*p-1/p
    psi0 = -(D+3*Q/(L-6))/d
    phi0 = -Q/(L-6)
    slip = psi0-phi0
    E0,A0 = -2*d*psi0**2,-4*L*phi0**2
    y,v = green((L-6)/3,psi0,slip)
    H,Hp = R(3)/4,R(15)/8
    psi,dp = y/4,(v-2*H*y)/4
    phi,dphi = psi-slip/4,dp+H*slip/2
    g = dp+H*phi
    active = (Q-2*D+(2*H*H-6)/p)/4-2*d*psi-12*H*g
    E = (-2*d*psi**2-24*H*phi*g-12*g**2)/4
    A = 2*phi*active+(L-3*Hp)*phi**2-12*dp**2-18*H*phi*g+18*H**2*phi**2+6*dphi*g
    return [E0,A0,E,A]


def transverse(a):
    """Return V(ell=2a-1) plus TT(ell=2a), already angularly summed."""
    p = R(P)
    x = p*p
    L = R(4*a*(a+1))
    w = 2*a*(a+1)*(x-a*a)*(x-(a+1)**2)/(2*a+1)
    h0 = 4/(L*p)
    EV = 4*a*(x-a*a)/(a*a-1) if a>=2 else R(0)
    y,v = green(L,h0)
    h = y/2
    dh = (v-3*y/4)/2
    return [EV+w*L*h0*h0/4,4*EV,EV/64+w*(L*h*h+2*dh*dh)/16,EV/16+w*dh*dh/2]


def calculate():
    zero,delta,mean = [[R(0) for _ in range(4)] for _ in range(3)]
    frac = R(K//2)/P
    denom = frac.sin_pi()
    for a in range(1,K+1):
        c = scalar(a)
        trans = transverse(a)
        q = ((2*a+1)*frac).sin_pi()/((2*a+1)*denom)
        for i in range(4):
            zero[i] += 2*a*c[i]+trans[i]
            delta[i] += (1-q)*c[i]
            mean[i] += c[i]
    b = -(zero[1]+2*zero[0])/(delta[1]+2*delta[0])
    prob = (1-(1-2*b/N).sqrt())/2
    E0,A0,E,A = [(u+b*v)/P**2 for u,v in zip(zero,delta)]
    Efull = (zero[0]+N*mean[0])/P**2
    ratio = E/E0
    w = (A-E)/(3*E)
    if not (0<prob and prob<R("0.5") and E0>0 and Efull<0 and E>0 and
            R("0.03307029226626")<ratio and ratio<R("0.03307029226627") and
            R("-0.088048650552")<w and w<R("-0.088048650550")):
        raise ArithmeticError(f"Interval verification failed. {prob=} {E0=} {E=} {ratio=} {w=}")
    return {"probability":prob,"B":b,"initial_E":E0,"initial_A":A0,
            "initial_E_restored":Efull,"at_two_E":E,"at_two_A":A,
            "density_ratio":ratio,"w_at_two":w}


def cross_zero():
    """Bracket a zero of the degree-four finite cross, using trigonometry only."""
    def response(r):
        c = r.cos()
        s = (c*c).acos()
        ds = 2*c/(1+c*c).sqrt()
        a = c/(s/2).cos()
        radial = (r+(2*r).sin()+(4*r).sin()/2)/5
        side = ((6*a**4-6*a**2+1)*s+(8*a**4-6*a**2)*s.sin()+a**4*(2*s).sin())/5
        return (side-ds*radial)/(7*(r*ds-s))
    left,right = "1.376689376359501","1.376689376359502"
    lo,hi = response(R(left)),response(R(right))
    if not lo > 0 or not hi < 0:
        raise ArithmeticError("Cannot certify a sign change.")
    return {"precision_bits":ctx.prec, "ell":4, "left":left, "right":right,
            "transfer_left":lo.str(24), "transfer_right":hi.str(24)}


def certificate():
    previous = ctx.prec
    try:
        ctx.prec = 200
        vals = calculate()
        return {"precision_bits":ctx.prec,"terms":TERMS,**{k:v.str(24) for k,v in vals.items()}}
    finally:
        ctx.prec = previous


if __name__ == "__main__":
    output = json.dumps(certificate(),indent=2,sort_keys=True)+"\n"
    print(output,end="")
    path = Path(__file__).resolve().parent/"data"
    path.mkdir(exist_ok=True)
    (path/"doubling.json").write_text(output,encoding="utf-8")
    with ctx.workprec(200):
        blind = json.dumps(cross_zero(),indent=2,sort_keys=True)+"\n"
    print(blind,end="")
    (path/"blind.json").write_text(blind,encoding="utf-8")
    from late import save as save_late
    print(save_late(),end="")
