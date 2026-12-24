"""Taylor coefficient of D_A at fixed observed z, without finite differences.

The sky mean of the linear response to any traceless shape history is zero.
Thus for the difference from a round model with the same expansion, only
b = eps B on the zero-order background is needed. A quadratic Taylor algebra
accounts for the moving emission endpoint. The separate volume contribution
uses the fixed-u Friedmann contrast. Formulas are for mu = 1.
"""
import numpy as np
from numpy.polynomial.legendre import leggauss

from optics import focus_limit
from response import evaluate, tensor_coeff


class Series:
    """Arrays of coefficients of 1, eps, eps^2 (no factorials in multiplication)."""
    __array_priority__ = 1000

    def __init__(self,x,y=0.,z=0.):
        self.x,self.y,self.z=np.broadcast_arrays(x,y,z)

    def __add__(self,b):
        if not isinstance(b,Series):
            b=Series(b)
        return Series(self.x+b.x,self.y+b.y,self.z+b.z)

    __radd__=__add__

    def __neg__(self):
        return Series(-self.x,-self.y,-self.z)

    def __sub__(self,b):
        return self+(-b)

    def __rsub__(self,b):
        return -self+b

    def __mul__(self,b):
        if not isinstance(b,Series):
            b=Series(b)
        return Series(self.x*b.x,self.x*b.y+self.y*b.x,
                      self.x*b.z+self.y*b.y+self.z*b.x)

    __rmul__=__mul__

    def chain(self,f,fp,fpp):
        return Series(f,self.y*fp,self.z*fp+.5*self.y*self.y*fpp)

    def __pow__(self,r):
        return self.chain(self.x**r,r*self.x**(r-1),r*(r-1)*self.x**(r-2))

    def __truediv__(self,b):
        return self*(b**-1 if isinstance(b,Series) else 1./b)

    def __rtruediv__(self,b):
        return self**-1*b

    def exp(self):
        v=np.exp(self.x)
        return self.chain(v,v,v)

    def sin(self):
        return self.chain(np.sin(self.x),np.cos(self.x),-np.sin(self.x))

    def cos(self):
        return self.chain(np.cos(self.x),-np.sin(self.x),-np.cos(self.x))

    def integrate(self,w):
        return Series(self.x@w,self.y@w,self.z@w)


class Optics2:
    def __init__(self,k=2,uo=2.,z=.6,nq=48):
        if not (uo>1 and 0<z<uo-1):
            raise ValueError("A positive redshift with u_e > 1 is required.")
        self.k,self.n,self.uo,self.ue=k,k+1,uo,uo/(1+z)
        self.coeff=tensor_coeff(self.n,[2])
        t,w=leggauss(nq)
        self.t,self.w=(1+t)/2,w/2
        self.bo=self.shape(Series(uo))
        self.chi=np.sqrt(2)*np.arctanh((uo-self.ue)/(uo*self.ue-1))
        if not 0<self.chi<np.pi:
            raise ValueError('Use a pre-caustic source.')
        self.base=self.ue*np.sin(self.chi)

    def shape(self,u):
        # Evaluate eps B(u(eps)); only B and its first derivative are needed.
        r=np.atleast_1d(u.x)
        h,t,_,_=evaluate(self.coeff,1/r)
        B=-(self.n**2-1)/(4*self.n)
        dB=B*(2*t[:,0]+h[:,0])/(r*(r*r-1))
        return Series(0.,B*h[:,0].reshape(u.x.shape),u.y*dB.reshape(u.x.shape))

    def single(self,xi):
        """D_A coefficients relative to the round model, omitting volume changes."""
        b=self.bo
        norm2=(-b).exp()*(1-xi*xi)+(b*2).exp()*xi*xi
        do=norm2**(-.5)
        c2=(b*2).exp()*xi*xi/norm2
        def direction(b):
            a=b.exp()
            return (a+((-2*b).exp()-a)*c2)**.5
        ue=Series(self.ue)
        for _ in range(2):
            # The zeroth-order directional energy is independent of emission time.
            delta=self.shape(ue)-self.bo
            ue=self.ue*((1-xi**2)*delta.exp()+xi**2*(-2*delta).exp())**.5
        de=direction(self.shape(ue))
        span=self.uo-ue
        u=ue+span*self.t
        b=self.shape(u)
        a=b.exp()
        j=(-2*b).exp()-a
        d=direction(b)
        dt=span*np.sqrt(2)/(u*u-1)
        angle=(dt*a/d).integrate(self.w)
        twist=(dt*a*j/(d**3)).integrate(self.w)
        area=de*(do**3)*angle.sin()*(angle.sin()+(1-c2)*twist*angle.cos())
        return ue*(area**.5)/self.base

    def volume(self):
        u=self.ue+(self.uo-self.ue)*self.t
        F=focus_limit(u,self.k)[:,0]
        h=(1-1/u**2)/np.sqrt(2)
        dchi=-(self.uo-self.ue)/2*(self.w@(F/(u*u*h**3)))
        return dchi/np.tan(self.chi)

    def average(self,order=3):
        # Through second order the shape dependence is at most quartic in xi.
        x,w=leggauss(order)
        vals=np.array([[v.x,v.y,v.z] for v in map(self.single,x)])
        avg=(w/2)@vals
        if abs(avg[0]-1)>1e-11 or abs(avg[1])>1e-11:
            raise ArithmeticError('Unexpected constant or linear sky response.')
        vol=self.volume()
        return np.array([vol,vol+avg[2],avg[2],np.sqrt((w/2)@(vals[:,1]**2))])
