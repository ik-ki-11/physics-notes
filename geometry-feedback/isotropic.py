"""Second-order change from the uniform part of an occupied shell, epsilon units."""
import numpy as np

from response import oscillator, evaluate, A


def uniform(n,us,terms=144):
    """Return (u^2 F1, u^2 P1, u^2 F2, u^2 P2, y, Dy), per epsilon and epsilon^2.

    F changes R^2 H_V^2. P changes the corresponding pressure in Friedmann units.
    A mean + angular comparison requires multiplication by (2N n/3)^j when
    extracting the coefficient of zeta^j in a shell with N particles.
    """
    s = 1/np.atleast_1d(np.asarray(us,float))
    src = np.zeros((terms,1))
    src[0] = 3
    src[:5,0] -= np.convolve(A,A)
    y,dy = [t[:,0] for t in evaluate(oscillator(src/(8*n*n),2*n*n),s)]
    # Only F and P are returned rescaled. y and Dy are the actual profiles.
    a,b,c = s*s,s*(1-s*s),(1-s*s)**2
    f1 = (3-4*a+a*a)/(4*n*n)
    p1 = (-1-4*a/3+a*a)/(4*n*n)
    kin = (c-2*a*n*n)*y - 2*b*dy + a*f1
    f2 = a/(8*n**4)+(kin+2*((n*n-1)*a+1)*y)/(2*n*n)
    p2 = a/(24*n**4)+(kin-2*((n*n-1)*a/3+1)*y)/(2*n*n)
    return np.stack([f1,p1,f2,p2,y,dy],axis=1)


def future(n):
    *_,y,dy = uniform(n,[np.inf])[0]
    return np.array([1.5*y/(n*n),-4*dy/(n*n)])
