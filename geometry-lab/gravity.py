"""Connected, scalar, symmetrized response on a radiation-supported Einstein sphere.

Use dimensionless conformal time t/R. All response vectors omit zeta = 2G/(pi R^2).
Only the scalar output ell >= 2 is defined here. Every finite-time vacuum sum uses
a strictly positive Gaussian clock width. No stochastic sample histories required.
"""
import math
import numpy as np
from scipy.special import eval_chebyu, eval_gegenbauer, eval_legendre, roots_chebyu, roots_legendre

NAMES = ("D", "Q", "P", "slip", "F", "psi", "phi", "R3", "R4", "W", "active")
D, Q, P, SLIP, F, PSI, PHI, R3, R4, W, ACTIVE = range(len(NAMES))


def shell(n, mu):
    return np.hypot(np.sqrt(np.asarray(n, dtype=float) * (np.asarray(n) + 2)), mu)


def spectrum(ell):
    if int(ell) != ell or ell < 2:
        raise ValueError("Only scalar multipoles ell >= 2 are physical in this model.")
    L = ell * (ell + 2)
    return L, L - 3, (L - 6) / 3


def allowed(i, j, ell):
    return abs(i-j) <= ell <= i+j and (i+j+ell) % 2 == 0


def transition(ell, i, j, mu, sign=1):
    """Return (signed frequency, amplitude vector), vectorized on shell indices.

    +1 denotes a^dagger a. -1 denotes the coefficient of (aa + h.c.)/2.
    slip stores Psi-Phi=2Pi. W includes the norm of the trace-free Hessian.
    The stationary particular integral is undefined on a sound pole.
    """
    L, d, omega2 = spectrum(ell)
    if sign not in (-1, 1) or mu <= 0:
        raise ValueError("Invalid mass or transition.")
    u, v = shell(i, mu), shell(j, mu)
    norm = np.sqrt(u * v)
    # Rationalize u-v to avoid loss of precision for large mass or large indices.
    delta = (np.asarray(i, float) - np.asarray(j, float)) * (np.asarray(i, float) + j + 2) / (u + v)
    nu, other = (delta, u + v) if sign == 1 else (u + v, delta)
    q = (2*sign*u*v - mu**2) / norm
    density = (other**2 - L) / (4*norm)
    pressure = (q - density)/3
    slip = (q - density - 3*nu**2*density/L)/d
    den = omega2 - nu**2
    if np.any(np.abs(den) <= 1e-12 * (omega2 + nu**2)):
        raise ArithmeticError("Sound resonance: use a finite retarded response.")
    fluid = q / den
    psi = -(density + fluid)/d
    phi = psi - slip
    spatial = 4*(density + fluid)
    spacetime = (nu**2 - L + 2*mu**2)/norm
    weyl = np.sqrt(2*L*d/3) * (psi + phi)/2
    active = q + 2*fluid
    return nu, np.stack([density, q, pressure, slip, fluid, psi, phi, spatial, spacetime,
                         weyl, active], axis=-1)


def axis_power(k, j, c):
    """Squared norm ||P_j U_2(b.X) U_k(a.X)||^2 for a.b = c.
    Gauss-Chebyshev (second kind) and Legendre quadratures integrate polynomials
    after the parity projection on S^2. This function is only for ell=2.
    """
    if abs(c) > 1 or k < 1 or j < 0:
        raise ValueError("Invalid axis or shell.")
    x, wx = roots_chebyu(max(k, j) + 6)
    z, wz = roots_legendre(6)
    weights = wx[:, None] * wz[None, :] / math.pi
    x = x[:, None]
    y = x*c + np.sqrt((1-x*x)*(1-c*c))*z
    product = (4*y*y-1)*eval_chebyu(k, x)
    out = 0.
    for n in range(min(j, 2) + 1):
        mode = (1-x*x)**(n/2) * eval_gegenbauer(j-n, n+1, x) * eval_legendre(n, z)
        out += np.sum(weights*mode*product)**2 / np.sum(weights*mode**2)
    return float(out)


def axis_residual(k, c):
    a = k*(k+2)
    return 16*c*c*(1-c*c)/(3*a) + 16*(1-c*c)**2*(a-3)/(45*a)


def vacuum_lines(ell, mu, cutoff):
    """Unordered (i,j), smaller shell <= cutoff. Per *one* normalized probe."""
    i, j = [], []
    for shift in range(ell % 2, ell+1, 2):
        low = (ell-shift)//2
        a = np.arange(low, cutoff+1, dtype=float)
        i.append(a)
        j.append(a + shift)
    i, j = np.concatenate(i), np.concatenate(j)
    nu, amp = transition(ell, i, j, mu, -1)
    w = (i+1)*(j+1)/(ell+1) * np.where(i == j, 0.5, 1.)
    return nu, amp, w


def tail_bound(ell, mu, tau, cutoff):
    """Upper bound for each entry of C and C^(1), including full degeneracy.
    Valid for ell >= 2, mu >= 1, n = cutoff+1 >= max(ell,mu,2/tau).
    B(n) = 2^36 n^12 exp(-4 tau^2 n^2), summed from n = cutoff+1 by
    log-concavity. The manuscript gives a deliberately loose coefficient.
    """
    spectrum(ell)
    n = cutoff+1
    if mu < 1 or tau <= 0 or n < max(ell, mu, 2/tau):
        raise ValueError("Tail estimate used outside its domain.")
    log_b = 36*math.log(2) + 12*math.log(n) - (2*tau*n)**2
    ratio = math.exp(12/n - 8*tau*tau*n)
    # Report at least 1e-290 when the true bound is much smaller.
    return math.exp(max(-290*math.log(10), log_b))/(1-ratio)


def matter_lines(ell, k, mu, c=None):
    """Number and stimulated pair lines of one zonal quantum.
    c=None traces all (ell+1)^2 scalar probes, without dividing by degeneracy.
    A single directional probe is available at ell=2.
    """
    if k < 1 or (c is not None and ell != 2):
        raise ValueError("The directional probe requires ell=2 and k>=1.")
    j = np.arange(abs(k-ell), k+ell+1, 2)
    if c is None:
        powers = (ell+1)*(j+1)/(k+1)
        centered = np.where(j == k, float(ell), powers)
    else:
        powers = np.array([axis_power(k, n, c) for n in j])
        centered = np.where(j == k, axis_residual(k, c), powers)
    nu1, a1 = transition(ell, j, k, mu, 1)
    nu2, a2 = transition(ell, j, k, mu, -1)
    return (nu1, a1, centered), (nu2, a2, powers)


def covariance(lines, widths):
    """C and derivative C^(1) for a list of positive dimensionless Gaussian widths."""
    nu, a, w = lines
    widths = np.atleast_1d(widths)
    if np.any(widths <= 0) or np.any(~np.isfinite(widths)):
        raise ValueError("Use finite positive clock widths, or plateau() for the limit.")
    filt = np.exp(-np.square(widths[:, None] * nu))
    vec = np.einsum("ij,ik->ijk", a, a).reshape(len(nu), -1)
    shape = (len(widths), len(NAMES), len(NAMES))
    return np.stack([((filt * (w*factor)) @ vec).reshape(shape) for factor in (1, nu**2)], 1)


def components(ell, k, mu, widths, c=None, cutoff=None):
    """Each component has shape (time widths, 2, observables, observables)."""
    widths = np.atleast_1d(widths)
    low = float(np.min(widths))
    if low <= 0 or mu < 1:
        raise ValueError("The tail certificate requires mu>=1 and tau>0.")
    if cutoff is None:
        cutoff = math.ceil(max(8/low, mu, ell))
    bound = tail_bound(ell, mu, low, cutoff)
    num, extra = matter_lines(ell, k, mu, c)
    vac = covariance(vacuum_lines(ell, mu, cutoff), widths)
    vac *= (ell+1)**2 if c is None else 1.
    return np.stack([covariance(num, widths), covariance(extra, widths), vac]), bound


def plateau(ell, k, mu, N=1, cat_cos=None, c=None):
    """Long-time connected covariance. Optionally an orthogonal two-branch
    superposition of two N-particle condensates in the same shell, N >= 3.
    """
    spectrum(ell)
    if k < 1 or N < 1 or int(N) != N:
        raise ValueError("Use integer k,N >= 1.")
    if c is not None and (ell != 2 or cat_cos is not None):
        raise ValueError("Directional formula defined for pure one-mode ell=2 only.")
    if cat_cos is not None:
        if N < 3 or abs(cat_cos) > 1 or abs(eval_chebyu(k, cat_cos)) > 1e-10:
            raise ValueError("Need N>=3 and orthogonal branches.")
    ans = np.zeros((2, len(NAMES), len(NAMES)))
    if not allowed(k, k, ell):
        return ans
    _, a = transition(ell, k, k, mu)
    weight = N * (ell if c is None else axis_residual(k, c))
    if cat_cos is not None:
        overlap = eval_chebyu(ell, cat_cos)/(ell+1)
        weight += N*N*(1-overlap)/2
    ans[0] = weight * np.outer(a, a)
    return ans


def geometry(ell, cov):
    """Quadratic contributions for one ell. The caller supplies a sum over probes.
    Returns intrinsic C, kinetic T, lapse/acceleration B, all per zeta^2.
    16*pi*G*R^2 rho_g = -zeta^2 (C+T), 4*pi*G*R^2 A_g = -zeta^2 B.
    """
    L, d, _ = spectrum(ell)
    val, vel = cov[..., 0, :, :], cov[..., 1, :, :]
    C = 2*d*val[..., PSI, PSI]
    T = 6*vel[..., PSI, PSI]
    B = L*val[..., PHI, PHI] + 3*vel[..., PHI, PSI] + T
    return np.stack([C, T, B], -1)


def zero_band(k, mu, N=1, cat_cos=None):
    """All surviving scalar outputs after infinite Gaussian averaging."""
    return sum(geometry(l, plateau(l, k, mu, N, cat_cos)) for l in range(2, 2*k+1, 2))


def sound_mass(k, j, ell):
    """Mass resonance with the positive frequency of the radiation fluid."""
    if j <= k or not allowed(k, j, ell):
        raise ValueError("Select j>k satisfying the spherical triangle rules.")
    omega = math.sqrt(spectrum(ell)[2])
    u = ((j-k)*(j+k+2) - omega**2)/(2*omega)
    if u <= math.sqrt(k*(k+2)):
        raise ValueError("No positive-mass resonance.")
    return math.sqrt(u**2 - k*(k+2))


def retarded(t, nu, omega):
    """Unit forcing exp(-i nu t) from t=0, with F(0)=F'(0)=0. Safe on resonance."""
    t = np.asarray(t)
    def integral(a):
        return t * np.exp(-0.5j*a*t) * np.sinc(a*t/(2*np.pi))
    return (np.exp(1j*omega*t)*integral(nu+omega)
            - np.exp(-1j*omega*t)*integral(nu-omega))/(2j*omega)
