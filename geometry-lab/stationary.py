"""Zero frequency of a one-particle zonal state, ALL scalar/vector/TT outputs ell>=2.

The clock limit is taken first at finite angular bandwidth. After that the support
is finite. Work with b=lambda_k^2/x, x=(k+1)^2 and divide both E and A by x.
The certificate uses only integer division and exact rational arithmetic.
"""
from fractions import Fraction
from math import sqrt
import numpy as np

# k, target p/rho, lower b in hundredths, upper b in hundredths
WINDOWS = [(1024, -1, 127, 128), (524288, 0, 113, 114), (524288, 0, 190, 192)]


def coefficients(k, blur=0.):
    if not isinstance(k, (int, np.integer)) or k < 1 or blur < 0:
        raise ValueError("Use k>=1 integer and nonnegative dimensionless spatial blur.")
    x = float((k+1)**2)
    a = np.arange(1, k+1, dtype=float)
    L = 4*a*(a+1)
    d, h = L-3, L-6
    even = np.exp(-blur**2*L)
    odd = np.exp(-blur**2*(4*a[1:]**2-1))
    p = d/h
    q = 3*(1-1/x)/h - a*(a+1)/x
    weight = even*4*a/d
    U = np.sum(weight*p*p)
    Z = np.sum(weight*2*p*q)
    Y = np.sum(weight*q*q)
    W = np.sum(even*8*a*L/h**2)
    T = np.sum(even*2*(1-a*a/x)*(1-(a+1)**2/x)/(2*a+1))
    V = np.sum(odd*4*a[1:]*(1-a[1:]**2/x)/(a[1:]**2-1))
    return np.array([U, Z, Y, W, T, V])


def separated(k, b, blur=0., coeff=None):
    """Sector rows (S,V,T), columns E/x, P/x, A/x. A = E+3P."""
    if b < 1:
        raise ValueError("This test uses mu>=1.")
    if coeff is None:
        coeff = coefficients(k, blur)
    U, Z, Y, W, T, V = coeff
    h = 1-1/(k+1)**2
    E = np.array([-U*b-Z-Y/b, V, T/b])
    A = np.array([-W*(b+h)**2/b, 4*V, 0.])
    return np.stack([E, (A-E)/3, A], -1)


def root_record(k, target, lo, hi, coeff=None):
    """Numerical location within a certified bracket. Slope is along static spheres."""
    from scipy.optimize import brentq
    if coeff is None:
        coeff = coefficients(k)
    U, Z, Y, W, T, V = coeff
    def measure(b):
        return separated(k, b, coeff=coeff).sum(0)
    def residual(b):
        E, _, A = measure(b)
        return A-(1+3*target)*E
    b = brentq(residual, lo/100, hi/100, xtol=1e-14)
    E, P, A = measure(b)
    x = (k+1)**2
    mu = sqrt(1+x*(b-1))
    slope = 6 + 2*(b-1+1/x)*(U+(T-Y)/b**2)/E
    mass_factor = (k+1)*E/(4*sqrt(b))
    return dict(k=k, target=target, lower=lo/100, upper=hi/100, b=b, mu=mu,
                energy_over_x=E, pressure_over_x=P, active_over_x=A,
                slope=slope, rho_ratio_over_zeta=mass_factor)


def floors(k, scale=10**24):
    """Six lower bounds for sums, with each error < k/scale.
    Even Z, which can have negative summands, uses floor division toward -infinity.
    """
    x = (k+1)**2
    U = Z = Y = W = T = V = 0
    for a in range(1, k+1):
        L = 4*a*(a+1)
        h, d = L-6, L-3
        num = 3*(x-1)-a*(a+1)*h
        U += (scale*4*a*d)//(h*h)
        Z += (scale*8*a*num)//(x*h*h)
        Y += (scale*4*a*num*num)//(d*x*x*h*h)
        W += (scale*8*a*L)//(h*h)
        T += (scale*2*(x-a*a)*(x-(a+1)**2))//(x*x*(2*a+1))
        if a >= 2:
            V += (scale*4*a*(x-a*a))//(x*(a*a-1))
    return tuple(Fraction(v, scale) for v in (U, Z, Y, W, T, V)), Fraction(k, scale)


def linear_interval(weights, bounds):
    base, delta = bounds
    low = sum(c*(b+delta if c < 0 else b) for c,b in zip(weights, base))
    high = sum(c*(b if c < 0 else b+delta) for c,b in zip(weights, base))
    return low, high


def certificate(k, target, lo, hi, bounds=None):
    """Prove positive energy and opposite signs at endpoints by interval inclusion."""
    if bounds is None:
        bounds = floors(k)
    h = 1-Fraction(1, (k+1)**2)
    signs, records = [], []
    for b in (Fraction(lo, 100), Fraction(hi, 100)):
        E = [-b, -1, -1/b, 0, 1/b, 1]
        A = [0, 0, 0, -(b+h)**2/b, 0, 4]
        R = [a-(1+3*target)*e for a,e in zip(A,E)]
        low, high = linear_interval(E, bounds)
        left, right = linear_interval(R, bounds)
        if not (low > 0 and (left > 0 or right < 0)):
            raise ArithmeticError("Intervals do not certify this bracket.")
        signs.append(1 if left > 0 else -1)
        records.append((k, target, str(b), str(low), str(high), str(left), str(right)))
    if signs[0]*signs[1] != -1:
        raise ArithmeticError("The target residual needs opposite signs.")
    return records


def all_certificates():
    data = []
    for k in sorted(set(w[0] for w in WINDOWS)):
        bounds = floors(k)
        for window in WINDOWS:
            if k == window[0]:
                data.extend(certificate(*window, bounds=bounds))
    return data


def modular_witness(k, target, prime):
    """Nonsquare discriminant of b*[A-(1+3*w)E] modulo a small prime.
    Keep a common denominator in the finite field. No floating point.
    A nonresidue proves the rational discriminant is not a rational square.
    """
    from math import isqrt
    if prime <= 2 or any(prime % n == 0 for n in range(2, isqrt(prime)+1)):
        raise ValueError("Need an odd prime.")
    x = (k+1)**2
    if x % prime == 0:
        raise ValueError("Bad prime.")
    u = z = y = w = t = v = 0
    for a in range(1, k+1):
        L = 4*a*(a+1)
        h, d = L-6, L-3
        num = 3*(x-1)-a*(a+1)*h
        # A common modular inverse gives 1/h^2, 1/d, 1/(2a+1), 1/(a^2-1).
        den = a*a-1 if a > 1 else 1
        h2 = (h*h) % prime
        other = (2*a+1)*den % prime
        inv = pow(h2*d*other, -1, prime)
        base = inv*other % prime
        ih = base*d % prime
        u = (u + 4*a*d*ih) % prime
        z = (z + 8*a*num*ih) % prime
        y = (y + 4*a*num*num*base) % prime
        w = (w + 8*a*L*ih) % prime
        inv_rest = inv*h2*d % prime
        t = (t + 2*(x-a*a)*(x-(a+1)**2)*inv_rest*den) % prime
        if a >= 2:
            v = (v + 4*a*(x-a*a)*inv_rest*(2*a+1)) % prime
    ix = pow(x, -1, prime)
    z, y, t, v = (z*ix)%prime, (y*ix**2)%prime, (t*ix**2)%prime, (v*ix)%prime
    beta, f = (1-ix)%prime, 1+3*target
    a = (f*u-w) % prime
    b = (4*v-2*w*beta-f*(v-z)) % prime
    c = (-w*beta**2-f*(t-y)) % prime
    disc = (b*b-4*a*c) % prime
    symbol = pow(disc, (prime-1)//2, prime)
    return (k, target, prime, a, b, c, disc, -1 if symbol == prime-1 else symbol)
