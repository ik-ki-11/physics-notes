"""Reduced transfer from the hard helicity amplitude to measured angle bins.

All functions operate on cross sections, not on fluctuating event files. No
claim to replace the experiments' event generators or detector simulations.
"""
from dataclasses import dataclass
from functools import lru_cache
import numpy as np
from scipy.special import roots_hermitenorm, roots_legendre
from numpy.polynomial.legendre import legvander

from study import C0, ls, rates, phi


@dataclass(frozen=True)
class Response:
    # Residual width in cos(theta), after the published corrections.
    lep_width: float = 0.
    sld_width: float = .005
    lep_flip: float = 0.
    sld_flip: float = .0025
    recoil: bool = True
    sld_bg: bool = True
    sld_spread: float = .05
    pol_shifts: float = 0.       # multiples of the individual quoted error
    energy_shift: float = 0.     # GeV, SLD only
    photon: float = 1.           # scale of photon cross section
    order: int = 14


NOM = Response()


def angular_edges(t, velocity, thrust=False):
    """Return the rest-frame bin boundary corresponding to the lab value t."""
    if thrust:
        return t*np.sqrt((1-velocity**2)/(1-(t*velocity)**2))
    return (t-velocity)/(1-velocity*t)


def observed_edges(t,velocity,thrust,both=False):
    z=angular_edges(t,velocity,thrust)
    if both:
        # ALEPH requires *both* tracks inside the 0.95 lab acceptance.
        # In the pair rest frame the second track has cosine -z.
        z=np.maximum(z,-angular_edges(.95,velocity,False))
        z=np.minimum(z,-angular_edges(-.95,velocity,False))
    return z


def transfer(edges, velocity, width, flip, thrust, degree, hermite=9,both=False):
    """Integrals of P_0,...,P_degree over each bin after angular response.

    Initial radiation is collinear, with either beam equally likely. With
    two massless tracks the thrust axis is along the momentum difference
    in the range of boosts used here. Gaussian migration in z is clipped
    at the physical endpoints, but not at an interior acceptance cut.
    """
    assert 0<=flip<=1 and 0<=width
    v = np.asarray(velocity).reshape(-1,1)
    edges = np.asarray(edges)
    if width:
        t,w=roots_hermitenorm(hermite)
        w=w/np.sqrt(2*np.pi)
    else:
        t,w=np.zeros(1),np.ones(1)
    out=np.zeros((v.size,len(edges)-1,degree+1))
    for d,a in zip(t,w,strict=True):
        b=np.clip(edges-d*width,-1,1)
        b[edges==-1]=-1
        b[edges==1]=1
        z=observed_edges(b,v,thrust,both)
        p=legvander(z,degree+1)
        integral=np.empty_like(p[:,:,:-1])
        integral[:,:,0]=z
        integral[:,:,1:]=(p[:,:,2:]-p[:,:,:-2])/(2*np.arange(1,degree+1)+1)
        out+=a*np.diff(integral,axis=1)
    if not thrust:
        # Equal radiation from e+ or e- in the radiator model.
        out=.5*(out+out[:,::-1,:]*(-1.)**np.arange(degree+1))
    if flip:
        out=(1-flip)*out+flip*out[:,::-1,:]
    return out


def energy_weights(s, w, M, G, photon=1.):
    """P, S, D and I multiply |p|², |R|², Re(p*R), Im(p*R). Units pb."""
    m,g=ls.pole((M,G))
    chi=s/(s-m*m+1j*m*g)
    f=C0*1e3*w/s
    return np.stack((f*photon, f*abs(chi)**2,
                     2*f*np.sqrt(photon)*chi.real,-2*f*np.sqrt(photon)*chi.imag),
                    axis=-1)


class Kernel:
    def __init__(self, name, response=NOM, degree=2, hermite=9):
        self.name=name
        self.d=d=rates(name)
        self.opt=o=response
        self.thrust=bool(d.pol)
        self.degree=degree
        energy=d.energies+(o.energy_shift if self.thrust else 0.)
        if self.thrust:
            cut=1-(70/energy)**2
            spread=np.full_like(energy,o.sld_spread)
        else:
            cut=.2775
            spread=None
        f=ls.Fold(energy,spread,xcut=cut,order=o.order)
        self.s,self.w=f.s,f.weight
        if self.thrust:
            # The ISR fraction is computed with the actual quadrature beam energy.
            h=5 if o.sld_spread else 1
            grid=energy[:,None]+spread[:,None]*roots_hermitenorm(h)[0]
            v=1-(f.s.reshape(len(energy),h,-1)/grid[:,:,None]**2)
            v=v.reshape(f.s.shape)
            width,flip=o.sld_width,o.sld_flip
        else:
            v=1-f.s/energy[:,None]**2
            width,flip=o.lep_width,o.lep_flip
        self.beta=v/(2-v) if o.recoil else 0*v
        self.edge=d.edges
        self.mat=transfer(d.edges,self.beta,width,flip,self.thrust,degree,hermite,both=name=="aleph")
        self.mat=self.mat.reshape(*f.s.shape,len(d.edges)-1,degree+1)
        arr=self.mat[:,:,:,0]
        assert arr.min()>-1.e-12
        if not self.thrust and d.edges[-1]==1.:
            assert np.allclose(self.mat.sum(axis=2),2.*np.eye(degree+1)[0],atol=3.e-12)
        self.P=d.pol+d.dpol*o.pol_shifts if self.thrust else 0.
        self.bg=d.bkg if self.thrust and o.sld_bg else 0.

    def amplitudes(self,M,G):
        return energy_weights(self.s,self.w,M,G,self.opt.photon)

    def moments(self,M,G):
        return np.einsum('etc,etbd->ecbd',self.amplitudes(M,G),self.mat,optimize=True)

    def photons(self):
        """Analytic helicity groups after ISR, cuts and migration. Rows in pb."""
        a=self.moments(91.18,2.475)[:,0,:,:3]
        # (3/16)(1 +/- z)^2, each integrates to 1/2 before cuts.
        return a@np.array([[.25,.25],[.375,-.375],[.125,.125]])


@lru_cache(maxsize=18)
def kernel(name, response=NOM, degree=2):
    return Kernel(name,response,degree)


def polynomial(values, z, weights, degree):
    return (np.asarray(values)*weights)@legvander(z,degree)*(np.arange(degree+1)+.5)


@lru_cache(None)
def templates(j):
    """Legendre coefficients, rows for ++ and +-, photon, signal, cross."""
    z,w=roots_legendre(2*j+3)
    rows=[]
    for sign in (1,-1):
        p=phi(1,sign,z)*.5
        r=phi(j,sign,z)
        rows.append(polynomial([p*p,r*r,p*r],z,w,2*j))
    return np.array(rows)
