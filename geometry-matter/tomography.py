"""Invert local Ricci focusing for nine normalised null directions.

A synthetic local measurement in an orthonormal tetrad. This is not a
line-of-sight reconstruction from observed CMB bands. Stress units are
arbitrary, n=e_0, and all tensor components here have both indices down.
"""
from itertools import combinations
import numpy as np
from common import dump

METRIC=np.diag([-1.,1.,1.,1.])
PAIRS=list(combinations(range(3),2))
E=np.eye(3)
RAYS=np.vstack([E,-E,*[(E[i]+E[j])/np.sqrt(2.) for i,j in PAIRS]])
K=np.column_stack([np.ones(9),RAYS])
INDEX=[(i,i) for i in range(4)]+list(combinations(range(4),2))


def project(T):
    return np.einsum('ai,ij,aj->a',K,T,K)


def recover(z,rho):
    """Recover T given the nine beams and a separate normal density."""
    T=np.zeros((4,4))
    T[0,0]=rho
    u=.5*(z[:3]+z[3:6])
    f=.25*(z[:3]-z[3:6])
    T[0,1:]=T[1:,0]=f
    T[1:,1:]=np.diag(u-rho)
    for (i,j),value in zip(PAIRS,z[6:]):
        T[i+1,j+1]=T[j+1,i+1]=value-.5*(u[i]+u[j])-np.sqrt(2.)*(f[i]+f[j])
    return T


def calibration():
    # Each row is the stress of a pressureless stream with a stated energy
    # density in the local observer's frame, including its Lorentz factor.
    v=np.array([[.25,.10,-.30],[-.20,.40,.05],[.10,-.30,.20],[0.,.05,.15]])
    density=np.array([.12,.09,.06,.05])
    assert np.max(np.linalg.norm(v,axis=1))<1.
    u=np.column_stack([np.ones(4),-v])
    return u.T@(density[:,None]*u)


def main():
    T=calibration()
    y=project(T)
    shift=.07
    V=T-shift*METRIC
    x=np.column_stack([(1 if i==j else 2)*K[:,i]*K[:,j] for i,j in INDEX])
    A=np.vstack([np.eye(10)[0],x])
    R=recover(y,T[0,0])
    np.testing.assert_allclose(A@np.array([T[i,j] for i,j in INDEX]),np.r_[T[0,0],y])
    np.testing.assert_allclose(R,T,rtol=0.,atol=2.e-16)
    np.testing.assert_allclose(project(V),y,rtol=0.,atol=2.e-16)
    # Verify the inverse using all ten basis vectors, including the density.
    I=np.eye(10)
    for e in I:
        t=A@e
        U=recover(t[1:],t[0])
        np.testing.assert_allclose([U[i,j] for i,j in INDEX],e,rtol=0.,atol=2.e-15)
    assert np.linalg.matrix_rank(x)==9 and np.linalg.matrix_rank(A)==10
    dump('tomography',dict(directions=RAYS,focus=y,tensor=T,shift=shift,
                          shifted=V,shifted_focus=project(V),recovered=R,
                          rank_light=9,rank_with_density=10,indices=INDEX,
                          inverse_inf_norm=np.linalg.norm(np.linalg.inv(A),np.inf),
                          largest_component_error=np.max(np.abs(R-T))))
    print('Nine rays:',y)
    print('Same rays after shift. Densities:',T[0,0],V[0,0])
    print('Reconstruction error:',np.max(np.abs(R-T)))


if __name__=='__main__':
    main()
