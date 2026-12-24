"""High frequency behaviour of the late Einstein-static-to-expanding diagnostic.

The Gaussian filters the *past* amplitudes by exp(-tau**2 nu**2 / 2).
Take u -> infinity at fixed tau first. There is no finite unsmeared value
assigned to the coincident quadratic source. See Sections 27G-27K.
"""
import math

import numpy as np

import transverse as tr


def remainder(q, terms=66):
    """R(q) = B(q) - i/q, B the integral in Section 27D.

    The beta-function series here is for plotting. For certified limits
    late.py uses 200-bit complex balls and explicit tail estimates.
    """
    q = np.asarray(q, float)
    if np.any(q == 0) or terms < 1:
        raise ValueError("Use nonzero arguments and a positive term count.")
    z = 1 - 0.5j*q
    term = 0.5/z
    result = term.copy()
    for n in range(1, terms):
        term = term*(0.5*n)/(z+n)
        result += term
    return result - 1j/q


def amplitude(ell, nu):
    """s h_infinity, with s=sqrt((i+1)(j+1))."""
    ell, nu = np.broadcast_arrays(np.asarray(ell, float), np.asarray(nu, float))
    L = ell*(ell+2)
    if np.any(ell < 2) or np.any(L == nu**2):
        raise ValueError("A physical nonresonant tensor line is required.")
    # Use sqrt(L)=(ell+1)-1/(ell+1+sqrt(L)) to avoid losing the small gap.
    root = np.sqrt(L)
    gap = 1/(ell+1+root)
    minus = np.sqrt(2.)*((nu-(ell+1))+gap)
    plus = np.sqrt(2.)*((nu+(ell+1))-gap)
    return 8/(1+2*L) * (-1/(minus*plus)+(remainder(plus)+remainder(minus))/2)


def vacuum_kernel(n, ell):
    """Coefficient of u^2 E for vacuum pairs of frequency n and TT degree ell.

    The input shells, the TT polarisations, and the pair symmetry factor
    1/2 have already been summed. No clock weight yet.
    """
    n, ell = np.broadcast_arrays(np.asarray(n, float), np.asarray(ell, float))
    L = ell*(ell+2)
    if np.any(ell < 2) or np.any(ell > n-4) or np.any((n-ell) % 2):
        raise ValueError("Use 2 <= ell <= n-4 with n-ell even.")
    geom = L*(L-3)*(n-ell)*(n+ell)*(n-ell-2)*(n+ell+2)/480
    return geom * abs(amplitude(ell, n))**2


def vacuum_spectrum(max_n, block=48):
    """Sum allowed TT degrees separately for each integer n, using bounded memory."""
    values = np.zeros(max_n+1)
    quad = np.zeros_like(values)
    for first in range(6, max_n+1, block):
        last = min(first+block, max_n+1)
        n = np.arange(first,last)[:,None]
        gap = np.arange(3,last-2,2)[None,:]
        row,col = np.nonzero(gap <= n-3)
        freq = first+row
        ell = freq-1-gap[0,col]
        c = vacuum_kernel(freq,ell)
        values[first:last] = np.bincount(row, weights=c, minlength=last-first)
        quad[freq[ell == 2]] = c[ell == 2]
    return values,quad


def excess_spectrum(k, max_n):
    """One zonal particle minus the vacuum, grouped by |nu|.

    Both number transitions and stimulated pairs are required. The mean
    response has no TT component for a zonal particle.
    """
    if k < 2 or max_n < 0:
        raise ValueError("Use k >= 2 and a nonnegative cutoff.")
    values = np.zeros(max_n+1)
    quad = np.zeros_like(values)
    for shift in range(2-k,k-1,2):
        j = np.arange(k+max_n+1)
        ell = j+shift
        select = (ell >= 2) & tr.rules(k,j,ell,2)
        j,ell = j[select],ell[select]
        geom = tr.angular(k,j,ell,2)*ell*(ell+2)/(4.*(k+1)**3*(j+1))
        for nu in (abs(j-k),j+k+2):
            take = nu <= max_n
            n,l = nu[take],ell[take]
            c = geom[take]*abs(amplitude(l,n))**2
            values += np.bincount(n,weights=c,minlength=max_n+1)
            quad += np.bincount(n,weights=c*(l==2),minlength=max_n+1)
    return values,quad


def gaussian_table(widths, k=4, cutoff=2048):
    """Numerical partial sums for the clock scan, with the vacuum tail controlled."""
    tau = np.atleast_1d(np.asarray(widths,float))
    if tau.ndim != 1 or np.any(tau*cutoff < 8):
        raise ValueError("Resolve the high-frequency tail with cutoff*tau >= 8.")
    vac,v2 = vacuum_spectrum(cutoff)
    exc,e2 = excess_spectrum(k,cutoff)
    clock = np.exp(-np.square(tau[:,None]*np.arange(cutoff+1)))
    return np.column_stack((tau, clock@vac, clock@exc, clock@v2, clock@e2,
                            tau**3*(clock@vac)))


def excess_limit(k):
    """Coefficient of log(1/tau) in the one-particle excess as tau tends to zero."""
    a = float(k+1)
    m = np.arange(2-k,k-1,2)
    geom = (a*a-(m+1)**2)*(a*a-(m-1)**2)
    return float(np.sum(geom*abs(remainder(math.sqrt(2)*(a-m)))**2)/(a*a))
