"""Evolution on the expanding radiation + Lambda branch with m R = 1.

u=a/R=(1+x)/(1-x), x=exp(sqrt(2)*eta). The analytic past boundary
condition eliminates free acoustic and gravitational oscillations. The
solver uses finite-band recurrences, not a sudden initial-time switch.
All complex amplitudes have the carrier exp(-i*nu*eta) factored out.
"""
import math
import numpy as np
import gravity as g
import transverse as tr

SQ2 = math.sqrt(2)


def bg(u):
    u = np.asarray(u, float)
    if np.any(u < 1):
        raise ValueError("Take the static limit u=1 or the expanding branch u>1.")
    alpha = u**-2
    H = (u-1/u)/SQ2
    Hp = (u*u-alpha)/2
    return alpha, H, Hp


def spectra(ell, j, k, sign):
    ell, j, sign = np.broadcast_arrays(np.asarray(ell, float), np.asarray(j, float),
                                      np.asarray(sign, float))
    L = ell*(ell+2)
    d = L-3
    nu, s = (j+1)-sign*(k+1), np.sqrt((j+1)*(k+1))
    D0 = ((j+1+sign*(k+1))**2-L)/(4*s)
    Q0 = (2*sign*s*s-1)/s
    slip = (Q0-D0-3*nu**2*D0/L)/d
    return L, d, nu, s, D0, Q0, slip


def fields(u, spec, f, v):
    """Return amplitudes for a scalar channel, with no carrier or zeta."""
    L,d,nu,s,D0,Q0,slip = spec
    alpha,H,Hp = bg(u)
    D = D0 + (H**2+1j*nu*H+u**2-1)/(2*s)
    Q = Q0 + (2*H**2+2j*nu*H-u**2+1)/s
    U = -1j*nu*D0/L+H/(2*s)
    psi = -alpha/d*(D+f-3*H*(U+v))
    phi = psi-alpha*slip
    G = -alpha*(U+v)
    dpsi = G-H*phi
    dphi = dpsi+(2*H+1j*nu)*alpha*slip
    return D,Q,U,psi,phi,G,dpsi,dphi


def polynomials(spec, spin):
    """P(x) multiplies the two ODEs, turning all coefficients into polynomials.
    Return P, P*M and P*r where (sqrt(2)*x*d/dx-i*nu) z = M z+r.
    """
    L,d,nu,s,D0,Q0,slip = spec
    def coeff(a,b,shift=0):
        # ascending coefficients of x^shift (1+x)^a (1-x)^b
        poly = np.polynomial.polynomial
        y = poly.polymul(poly.polypow([1.,1.],a),poly.polypow([1.,-1.],b))
        return np.pad(y,(shift,6-shift-len(y)))[:,None]
    if spin == 2:
        P = coeff(2,1)
        Z = np.zeros_like(P+L)
        HA = 2*SQ2*coeff(1,0,1)
        B = (Z, P+Z, -L*P, -2*HA+Z)
        src = (Z, 4*coeff(0,3)/s)
    elif spin == 0:
        P = coeff(5,0)
        alpha = coeff(3,2)
        ha = 2*SQ2*coeff(2,1,1)
        hha = 8*coeff(1,0,2)
        alpha2 = coeff(1,4)
        ha2 = 2*SQ2*coeff(0,3,1)
        B = (3*ha/d, L*P-3*alpha-9*hha/d, -P/3+alpha/d, -3*ha/d)
        c0 = Q0-3*nu**2*D0/L+1/(2*s)
        c1 = 1j*nu*(1/(2*s)+3*D0/L)
        src = (3j*nu*alpha*D0/L-3*ha/(2*s)+3*(ha*c0-ha2/(2*s)+hha*c1)/d,
               (alpha*c0-alpha2/(2*s)+ha*c1)/d)
    else:
        raise ValueError("Only the scalar and TT equations have dynamical variables.")
    return P[:,0], B, src


def series(spec, spin, terms=192):
    L,d,nu,s,D0,Q0,slip = spec
    if L.ndim != 1:
        raise ValueError("Use arrays of channel labels.")
    p,(a,b,c,e),(r1,r2) = polynomials(spec,spin)
    u = np.zeros((terms, L.size),complex)
    v = np.zeros_like(u)
    for n in range(terms):
        z = n*SQ2-1j*nu
        f,h = (r1[n],r2[n]) if n < len(p) else (0.,0.)
        for m in range(1,min(len(p),n+1)):
            z0 = p[m]*(z-m*SQ2)
            f = f+(a[m]-z0)*u[n-m]+b[m]*v[n-m]
            h = h+c[m]*u[n-m]+(e[m]-z0)*v[n-m]
        det = (z-a[0])*(z-e[0])-b[0]*c[0]
        if n == 0 and np.any(abs(det)<1e-10):
            raise ArithmeticError("Stationary initial condition would be resonant.")
        u[n] = ((z-e[0])*f+b[0]*h)/det
        v[n] = (c[0]*f+(z-a[0])*h)/det
    return u,v


def evaluate(curve, scales, derivative=False):
    x = (np.asarray(scales)-1)/(np.asarray(scales)+1)
    n = np.arange(len(curve[0]))
    mat = x[:,None]**n
    if derivative:
        mat *= n*SQ2
    return tuple(mat@row for row in curve)


def prod(a,b):
    return (a*b.conjugate()).real


def diag(E, A):
    return np.stack([E, (A-E)/3, A], -1)


def branch(scales, ell, j, k, sign, spin, terms=192, details=False):
    """For every u and input line return (E,P,A) times 16*pi*G*R^2 / zeta_R^2.
    No angular multiplicity yet. Normalize the lapse by its spatial mean.
    """
    u = np.asarray(scales,float)[:,None]
    if np.any(u>8):
        raise ValueError("The supplied series tolerances are tested up to u=8.")
    alpha,H,Hp = bg(u)
    spec = spectra(ell,j,k,sign)
    L,d,nu,s,D0,Q0,slip = spec
    aux = {}
    if spin == 0:
        curve = series(spec,0,terms)
        f,v = evaluate(curve,scales)
        D,Q,U,psi,phi,G,psip,phip = fields(u,spec,f,v)
        E = -2*d*abs(psi)**2-12*H*prod(phi,G)-6*abs(G)**2
        amp = alpha*(Q+2*f)
        A = 4*(2*prod(phi,amp)+(L-3*Hp)*abs(phi)**2-6*abs(psip)**2
               -9*H*prod(phi,G)+9*H**2*abs(phi)**2+3*prod(phip,G))
        if details:
            aux.update(f=f,v=v,D=D,Q=Q,U=U,psi=psi,phi=phi,G=G,psip=psip,phip=phip,
                       curve=curve)
    elif spin == 1:
        other = (j+1)+sign*(k+1)
        E = alpha**2*2*other**2/(d*s**2)
        A = 4*E
    elif spin == 2:
        curve = series(spec,2,terms)
        h,hp = evaluate(curve,scales)
        E = (L*abs(h)**2+abs(hp)**2)/4
        A = abs(hp)**2
        if details:
            aux.update(h=h,hp=hp,curve=curve)
    else:
        raise ValueError("Invalid spin.")
    out = diag(alpha*E,alpha*A)
    return (out,aux) if details else out


def channels(k, spin, low, high, only_equal=False):
    """The full number + stimulated-pair contribution is a difference of
    two connected covariances, one quantum minus the reference vacuum.
    only_equal=True is a filter on the past source, not a late-time average.
    """
    if low < 2 or high < low:
        raise ValueError("Use a finite ell range beginning at 2 or above.")
    if only_equal:
        ell = np.arange(low,high+1)
        ell = ell[tr.rules(k,k,ell,spin)]
        j, sig = np.full_like(ell,k), np.ones_like(ell)
    else:
        group = [(l,j,sgn) for l in range(low,high+1) for j in range(k+l+1)
                 if tr.rules(k,j,l,spin) for sgn in (1,-1)]
        if not group:
            return tuple(np.empty(0) for _ in range(4))
        ell,j,sig = np.asarray(group).T
    if spin == 0:
        w = (ell+1.)*(j+1.)/(k+1) - ((j==k)&(sig==1))
    else:
        w = tr.angular(k,j,ell,spin)/(k+1)**2
    return ell,j,sig,w


def sum_sectors(scales,k,low,high,only_equal=False,terms=192):
    rows = []
    for spin in range(3):
        ell,j,sign,weight = channels(k,spin,low,high,only_equal)
        if not len(ell):
            rows.append(np.zeros((len(scales),3)))
            continue
        raw = branch(scales,ell,j,k,sign,spin,terms)
        rows.append(np.einsum("tjq,j->tq",raw,weight))
    return np.stack(rows)


def selected_line(scales,terms=192):
    """The particular j=8, k=4, ell=6 TT number line."""
    return branch(scales,np.array([6]),np.array([8]),4,np.array([1]),2,terms)[:,0]*tr.angular(4,8,6,2)/25


def cat_track(scales, k=1024, N=3, terms=192):
    """Tune the occupation probability of two orthogonal equal-energy condensates.
    Only the degenerate number part of the past source is followed. The returned
    balances are per particle, normalized by (k+1)^2. The mixing parameter is
    fixed once in the static past and held constant during evolution.
    """
    if N < 3 or k < 2:
        raise ValueError("Two-branch moment identity needs N>=3 and k>=2.")
    x = float((k+1)**2)
    angle = (k//2)*np.pi/(k+1)
    ell = 2*np.arange(1,k+1)
    data = branch(scales,ell,0*ell+k,k,np.ones_like(ell),0,terms)
    overlap = np.sin((ell+1)*angle)/((ell+1)*np.sin(angle))
    change = np.einsum("tjq,j->tq",data,1-overlap)/x
    single = np.einsum("tjq,j->tq",data,ell)/x
    mean = np.sum(data,axis=1)/x
    for spin in (1,2):
        l,j,sig,w = channels(k,spin,2,2*k,True)
        single += np.einsum("tjq,j->tq",branch(scales,l,j,k,sig,spin,terms),w)/x
    if scales[0] != 1:
        raise ValueError("First scale must be 1 to fit in the static past.")
    b = -(single[0,2]+2*single[0,0])/(change[0,2]+2*change[0,0])
    if not 0 < b < N/2:
        raise ValueError("No probability in this case achieves the target.")
    prob = (1-np.sqrt(1-2*b/N))/2
    connected = single+b*change
    full = single+N*mean
    return connected, single, full, prob, b


def direct_future(scales, ell, j, k, sign, spin, initial_eta=-24.):
    """Independent direct integration, with the carrier and without Taylor series.

    Return u^2 times E, P, A per angular overlap. The independent variable is
    eta. Expanding in powers of 1/u here is unnecessary. Cancellations between
    the growing terms have been performed algebraically before evaluation.
    """
    from scipy.integrate import solve_ivp
    scales = np.asarray(scales,float)
    if scales.ndim != 1 or np.any(scales <= 1) or np.any(np.diff(scales)<=0):
        raise ValueError("Use strictly increasing radii above one.")
    eta = -SQ2*np.arctanh(1/scales)
    L,d,nu,s,D0,Q0,slip = spectra(ell,j,k,sign)
    phase0 = np.exp(-1j*nu*initial_eta)
    if spin==1:
        E = scales[:,None]**(-4)*(2*((j+1)+sign*(k+1))**2/(d*s*s))
        return diag(E,4*E), None

    def scalar(t, f, v):
        a = np.tanh(t/SQ2)**2
        H = (1-a)/np.sqrt(2*a)
        phase = np.exp(-1j*nu*t)
        matter = (D0+(1-a)/(2*s))*phase
        speed = 1j*nu*(1/(2*s)+3*D0/L)*phase-3*v
        psi = -a*(matter+f+H*speed)/d
        G = -a*(v+(H/(2*s)-1j*nu*D0/L)*phase)
        phi = psi-a*slip*phase
        Q = (Q0+(a-1+2j*nu*H)/s)*phase
        return a,H,psi,phi,G,Q,phase

    if spin==0:
        f0 = Q0/((L-6)/3-nu**2)
        psi0 = -(D0+f0)/d
        start = np.stack([f0,-1j*nu*(f0-3*psi0)/L])*phase0
    elif spin==2:
        h0 = 4/(s*(L-nu**2))
        start = np.stack([h0,-1j*nu*h0])*phase0
    else:
        raise ValueError("Invalid spin.")

    def derivative(t,state):
        q,r = state.reshape(2,-1)
        if spin==0:
            _,H,_,phi,G,_,_ = scalar(t,q,r)
            return np.r_[3*(G-H*phi)+L*r,-q/3-phi]
        v = -np.tanh(t/SQ2)
        H = (1-v*v)/(SQ2*v)
        return np.r_[r,-2*H*r-L*q+4*v*v*np.exp(-1j*nu*t)/s]

    sol = solve_ivp(derivative,(initial_eta,eta[-1]),start.ravel(),t_eval=eta,
                    method="DOP853",rtol=1e-12,atol=3e-15)
    if not sol.success:
        raise ArithmeticError(sol.message)
    q,r = np.split(sol.y.T,2,axis=1)
    if spin==0:
        a,H,psi,phi,G,Q,phase = scalar(eta[:,None],q,r)
        E = -2*d*abs(psi)**2-12*H*prod(phi,G)-6*abs(G)**2
        A = 4*(2*a*prod(phi,Q+2*q)+(d+3*a)*abs(phi)**2-3*abs(G)**2
               +3*prod((2*H+1j*nu)*a*slip*phase,G))
    else:
        E = (L*abs(q)**2+abs(r)**2)/4
        A = abs(r)**2
    return diag(E,A), q


def future_sample(scales, only_equal=True):
    """k=4, all ell from 2 to 8. The answer includes all three sectors."""
    rows = []
    for spin in range(3):
        l,j,sign,w = channels(4,spin,2,8,only_equal)
        raw,_ = direct_future(scales,l,j,4,sign,spin)
        rows.append(np.einsum("tjq,j->tq",raw,w))
    return np.stack(rows)


def two_bosons(scales, cosine):
    """k=2, mR=1, a.b=1/2, equal occupation probabilities and N=2.

    The phase enters via cos(theta). The incoherent mixture has the same
    sector traces as cosine=0. The four rows are S2, S4, V3, TT2, divided
    by 2*(k+1)^2. The selected channels conserve particle number in the past.
    """
    if abs(cosine)>1:
        raise ValueError("Use a cosine in [-1,1].")
    weights = np.array([6.,52/5,40.,320/3])+cosine*np.array([1/2,11/10,-14/3,32/3])
    result = []
    for (ell,spin),w in zip([(2,0),(4,0),(3,1),(2,2)],weights):
        x = branch(scales,np.array([ell]),np.array([2]),2,np.array([1]),spin)
        result.append(x[:,0,:]*w/18)
    return np.stack(result)
