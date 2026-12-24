"""Volume response on a radiation + Lambda branch, mR=1.

All channels are equal-energy number lines in the static past. The coefficients
of the two observable equations need only the first-order metric, the diagonal
k -> k matrix element of the induced Klein-Gordon field, and the integrated
entropy constraint. No homogeneous density or pressure is fitted at late times.
See the accompanying manuscript for the restricted matter prescription.

Dimensionless time derivative D = d/deta / sqrt(2) = (z-z^2/2)d/dz,
z=1-1/u, u=a/R. All arrays of contributions return u^2(E,P), including
u=infinity. No common factor zeta^2/(16 pi G R^2) is included.
"""
from dataclasses import dataclass

import numpy as np

# Low-degree polynomials, in ascending powers of z.
S = np.array([1.,-1.])
A = np.convolve(S,S)
B = np.convolve(S,np.array([0.,2.,-1.]))
C = np.convolve([0.,2.,-1.],[0.,2.,-1.])


def apply_poly(p, x):
    r = np.zeros_like(x)
    for j, v in enumerate(p):
        if v:
            r[j:] += v*x[:len(x)-j]
    return r


def linear_pair(a,b,c,forcing_x,forcing_y):
    """Solve D x = a x + b y + f, D y = c x - a y + g by regularity at z=0."""
    x = np.zeros_like(forcing_x)
    y = np.zeros_like(forcing_y)
    if np.any(a[0]) or np.any(b[0]*c[0]>=0):
        raise ValueError("Need a stable, nonzero past frequency.")
    freq2 = -b[0]*c[0]
    for j in range(len(x)):
        f,g = forcing_x[j].copy(),forcing_y[j].copy()
        if j:
            f += ((j-1)/2)*x[j-1]
            g += ((j-1)/2)*y[j-1]
        for m in range(1,min(len(a),j+1)):
            f += a[m]*x[j-m]+b[m]*y[j-m]
            g += c[m]*x[j-m]-a[m]*y[j-m]
        den = j*j + freq2
        x[j] = (j*f+b[0]*g)/den
        y[j] = (j*g+c[0]*f)/den
    return x,y


def oscillator(source,omega2):
    """Return y,Dy for D^2 y+omega2*y=source with no free past oscillation."""
    a = np.zeros((1,source.shape[1]))
    return linear_pair(a,a+1,a-omega2,np.zeros_like(source),source)


def scalar_coeff(n,ell,terms=144):
    """Regular power series for the coupled scalar/radiation and matter profiles."""
    ell = np.atleast_1d(np.asarray(ell,float))
    L = ell*(ell+2)
    d = L-3
    Q0 = 2*n-1/n
    slip = (n+(L/4-1)/n)/d
    q = np.zeros((terms,len(ell)))
    q[0],q[1],q[2] = Q0,1/n,-.5/n
    x = np.zeros((5,len(ell)))
    a,b,c = x.copy(),x.copy(),x.copy()
    a[:4] = 1.5*B[:,None]/d
    b[0] = L/2
    b[:3] -= 1.5*A[:,None]
    b -= 2.25*C[:,None]/d
    c[0] = -1/3
    c[:3] += A[:,None]/d
    r = q/d
    r[0] -= .5/n
    f,w = linear_pair(a,b,c,1.5*apply_poly(B,r),apply_poly(A,q)/d)
    # p = phi/s is regular at the future endpoint s=0.
    p = -(apply_poly(S,q+f)-1.5*apply_poly([0.,2.,-1.],w))/d
    psi = apply_poly(S,p)
    psi[:3] += A[:,None]*slip
    src = 4*n*n*psi+2*apply_poly(A,psi)+2*apply_poly(B,w)
    src[:5] += C[:,None]/n
    src[0] -= slip
    src[:3] += A[:,None]*(4-L/2)*slip
    src[:5] -= 3*np.convolve(A,A)[:,None]*slip
    response,dr = oscillator(src/2,2*n*n)
    return f,w,p,response,dr


def tensor_coeff(n,ell,terms=144):
    """Darboux transform removes the apparent pole in the tensor friction."""
    ell = np.atleast_1d(np.asarray(ell,float))
    L = ell*(ell+2)
    src = np.zeros((terms,len(ell)))
    src[:3] = A[:,None]/n
    src[0] -= 2/n
    z,dz = oscillator(src,L/2)
    h = -2*apply_poly(S,dz)-z
    h[:3] += 4*A[:,None]/n
    h /= L+.5
    r,dr = oscillator(h/2,2*n*n)
    return h,z,r,dr


def evaluate(coef,s):
    y = 1.-np.asarray(s,float)
    if y.ndim!=1 or np.any(y<0) or np.any(y>1):
        raise ValueError("Require one-dimensional s=1/u between 0 and 1.")
    v = y[:,None]**np.arange(len(coef[0]))
    return tuple(v@row for row in coef)


def densities(n,ell,s,spin,profiles):
    """Components (geometry, KG, radiation, static compensation), each u^2(E,P).

    Shapes [4,len(s),len(ell),2]. Scalar and tensor responses omit their
    angular overlaps. Spin one has no KG volume change and unperturbed fluid
    vorticity. The last row is an initial-data choice, kept separate.
    """
    L = ell*(ell+2.)
    d = L-3
    K = n*n-1
    Q0 = 2*n-1/n
    a = s*s
    b = s*(1-a)
    c = (1-a)**2
    zeros = np.zeros((s.size,L.size))
    phi = psi = h = r = dr = zeros
    er = zeros
    if spin==0:
        f,w,p,r,dr = profiles
        Q = Q0+(a-1)/n
        slip = (Q0-n+L/(4*n))/d
        phi = s*p
        psi = phi+a*slip
        g = a*w+b/(2*n)
        eg = -2*d*psi**2+6*(1-a)*p*g-3*g**2
        ag = 4*(2*a*phi*(Q+2*f)+(d+3*a)*phi**2-1.5*g**2-3*b*slip*g)
        er = a*(2*f*f/3+L*w*w)
    elif spin==1:
        eg = 8*a*a/d
        ag = 4*eg
    elif spin==2:
        h,z,r,dr = profiles
        hp2 = a*(2*z+h)**2/2
        eg = (L*h**2+hp2)/4
        ag = hp2
    else:
        raise ValueError("spin must be 0, 1 or 2.")
    kinetic = ((c-2*n*n*a)*r-2*b*dr+(.5*c-a*n*n)*(-3*psi-phi)
               -(.5*c+a*n*n)*phi)
    gradient = a*(2*K*r-psi*(K-L/2)-h)
    mass = 2*r-3*psi
    em = 2*(kinetic+gradient+mass)/n
    pm = 2*(kinetic-gradient/3-mass)/n
    pg = (ag-eg)/3
    if s[0,0]!=1:
        raise ValueError("First row must be the static limit s=1.")
    ec = -a*(eg[0]+em[0]+er[0])
    return np.stack([np.stack([e,p],axis=-1) for e,p in
                     [(eg,pg),(em,pm),(er,er/3),(ec,ec/3)]])


def modes(k,spin):
    return np.arange(3 if spin==1 else 2,2*k-spin+1,2)


def weights(k,ell,spin,N=1,selection="single",mix=0.,cosine=0.):
    """Return the overlap weights divided by N*(k+1)^2."""
    x = float((k+1)**2)
    if selection=="phase":
        if (k,N)!=(2,2) or abs(cosine)>1:
            raise ValueError("The phase test uses k=N=2 and |cosine|<=1.")
        base = ([6,52/5],[40],[320/3])[spin]
        extra = ([.5,11/10],[-14/3],[32/3])[spin]
        return (np.array(base)+cosine*np.array(extra))/(N*x)
    if spin==0:
        if selection=="restored":
            return (ell+N)/x
        if selection=="tuned":
            # The two axes are at angle (k//2)*pi/(k+1) for even k.
            angle = k//2*np.pi/(k+1)
            g = np.sin((ell+1)*angle)/((ell+1)*np.sin(angle))
            return (ell+mix*(1-g))/x
        if selection!="single":
            raise ValueError("Unknown prescription for the angular covariance.")
        return ell/x
    if spin==1:
        a = (ell+1)/2
        return 2*a*(1-a*a/x)
    a = ell/2
    return 2*a*(a+1)*(x-a*a)*(x-(a+1)**2)/((2*a+1)*x)


@dataclass
class Kernel:
    k: int
    terms: int = 144

    def __post_init__(self):
        self.n = self.k+1
        if int(self.k)!=self.k or self.k<2 or self.terms<10:
            raise ValueError("Use k>=2 and at least 10 series terms.")
        self.ell = [modes(self.k,j) for j in range(3)]
        self.coeff = [scalar_coeff(self.n,self.ell[0],self.terms),[],
                      tensor_coeff(self.n,self.ell[2],self.terms)]

    def lines(self,u):
        s = 1./np.asarray(u,float)
        if s.ndim!=1 or s[0]!=1 or np.any(~np.isfinite(s)):
            raise ValueError("Include u=1 first. Positive infinity is allowed.")
        return [densities(self.n,ell,s[:,None],spin,evaluate(self.coeff[spin],s) if spin!=1 else [])
                for spin,ell in enumerate(self.ell)]

    def sum(self,u,N=1,selection="single",mix=0.,cosine=0.,by_spin=False):
        sectors = []
        for j,data in enumerate(self.lines(u)):
            wt = weights(self.k,self.ell[j],j,N,selection,mix,cosine)
            sectors.append(np.einsum("tuli,l->tui",data,wt))
        return np.stack(sectors) if by_spin else np.sum(sectors,axis=0)

    def previous_tuning(self):
        """Recompute the old density/pressure match using the geometric part alone."""
        u = [1.]
        g = self.sum(u)[0,0]
        v = self.sum(u,3,"tuned",1.)[0,0]-g
        return -(g[0]+g[1])/(v[0]+v[1])
