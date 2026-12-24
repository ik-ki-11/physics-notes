"""Sky average of the exact redshift in the axisymmetric metric."""
import numpy as np
from numpy.polynomial.legendre import leggauss

from response import tensor_coeff,evaluate


def log_redshift(mu,b_emit,b_observe):
    """mu is a direction cosine here, not the mass. Return log[(1+z)u_e/u_o]."""
    d = b_emit-b_observe
    return .5*np.log1p((1-mu**2)*np.expm1(d)+mu**2*np.expm1(-2*d))


def sky(b_emit,b_observe,nodes=80):
    mu,w = leggauss(nodes)
    Z = log_redshift(mu,b_emit,b_observe)
    m = (w@Z)/2
    return m,(w@(Z-m)**2)/2,(w@np.exp(-3*Z))/2


def prediction(ue=1.25,uo=2.):
    n = 3
    h = evaluate(tensor_coeff(n,[2]),1/np.array([ue,uo]))[0][:,0]
    dB = -(n**2-1)/(8*n*n)*(2*n)*(h[0]-h[1])
    return dB,3*dB*dB/10,dB*dB/5
