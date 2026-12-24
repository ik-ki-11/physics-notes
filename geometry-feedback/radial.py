"""Pointwise O(zeta^2) solution for a nonuniform, positive zonal occupation.

Coordinates: exact volume-conformal time eta, x=cos(chi), metric
u_phys^2 [-exp(2 Phi) d eta^2 + exp(-2 Psi) gamma].  The code solves the
Einstein trace, radial trace-free equation and the induced KG modes.  Both
fluid components are then recovered from the Einstein constraints.  Independent
checks include local residuals at finite coupling, Wronskian, entropy and a
comparison with the integrated calculation in response.py and isotropic.py.

One occupied complex mode represents the finite stress difference associated
with one particle, relative to the unoccupied mode on the same metric.
"""
import numpy as np
from scipy.integrate import solve_ivp
from numpy.polynomial import Polynomial

SQ = np.sqrt(2.)


def eta(u):
    return -SQ*np.arctanh(1/np.array(u,float))


def background(t,n):
    s = np.tanh(-t/SQ)
    a = s*s
    u = 1/s
    H,Hp = (u-s)/SQ,(u*u-a)/2
    c,cp,cpp = -a/(6*n),s*(1-a)/(3*SQ*n),-(1-a)*(1-3*a)/(6*n)
    return u,a,H,Hp,c,cp,cpp


def basis(k,x):
    x = np.asarray(x)
    a,b = Polynomial([1.]),Polynomial([0.,2.])
    pol = [a]
    for _ in range(2*k):
        a,b = b,Polynomial([0.,2.])*b-a
        pol.append(b)
        a,b = b,Polynomial([0.,2.])*b-a
    # U_0,U_2,...,U_{4k}.
    return tuple(np.column_stack([p.deriv(i)(x) for p in pol]) for i in range(3))


class Radial:
    def __init__(self,k=2,points=None):
        if k not in (2,4):
            raise ValueError("The implemented real even examples are k=2 and k=4.")
        m = points or (6*k+3)
        if m<4*k+1:
            raise ValueError("Need at least 4k+1 positive-weight quadrature nodes.")
        self.k,self.n,self.K = k,k+1,k*(k+2)
        arg = np.pi*np.arange(1,m+1)/(m+1)
        self.x = np.cos(arg)
        self.r2 = 1-self.x**2
        self.wt = (2/(m+1))*np.sin(arg)**2
        self.U,self.X,self.XX = basis(k,self.x)
        self.inv = self.U.T*self.wt
        # The second x derivatives form a basis of polynomials up to degree 4k-2.
        self.inv2 = np.linalg.pinv(self.XX[:,1:])
        ell = 2*np.arange(2*k+1)
        self.ll = ell*(ell+2)
        self.W,self.Wx = self.U[:,k//2],self.X[:,k//2]
        self.U1,self.X1 = self.U[:,1:k+1],self.X[:,1:k+1]
        self.length = 3*k//2+1
        self.M = self.U[:,:self.length]
        self.Mx = self.X[:,:self.length]
        self.Rdiff = self.ll[:self.length]-self.K
        self.slices = np.cumsum([k,k,self.length,self.length,self.length,self.length,2*k,2*k])
        self.delta = 0.
        levels = 2*np.arange(5*k//2+1)
        self.diff2 = levels*(levels+2)-self.K
        self.project2 = basis(3*k//2,self.x)[0][:,:len(levels)].T*self.wt

    def linear(self,t,f,v):
        n,k = self.n,self.k
        u,a,H,Hp,c,cp,cpp = background(t,n)
        L = self.ll[1:k+1]
        slip = (n+(L/4-1)/n)/(L-3)
        ps = -a*(n-L/(4*n)+(1-a)/(2*n)+f-3*H*v)/(L-3)
        ph = ps-a*slip
        g = -a*(v+H/(2*n))
        dp = g-H*ph
        dq = dp+2*H*a*slip
        df,dv = 3*dp+L*v,-f/3-ph
        ddp = -2*H*g-a*(dv+Hp/(2*n))-Hp*ph-H*dq
        ddq = ddp+2*(Hp-2*H*H)*a*slip
        return ps,ph,dp,dq,ddp,ddq,df,dv

    def kg_forcing(self,t,line):
        u,a,H,Hp,c,cp,cpp = background(t,self.n)
        n,W = self.n,self.W
        ps,ph,dp,dq = line[:4]
        M = cpp+2*H*cp-2*u*u*c
        source = ((M+2*n*self.delta-2*u*u*(self.U1@ph)-2*self.K*(self.U1@(ps+ph)))
                  *W+self.r2*(self.X1@(ph-ps))*self.Wx
                  +(-1j*n-H)*(self.U1@(3*dp+dq))*W)
        return self.inv[:self.length]@source

    def quadratic(self,t,line,v,R,dR):
        """Quadratic terms of the local Einstein trace and trace-free equations."""
        n,k = self.n,self.k
        u,a,H,Hp,c,cp,cpp = background(t,n)
        L,W,wx = self.ll[1:k+1],self.W,self.Wx
        S,T,Sp,Tp,Spp,Tpp,df,dv = line
        ps,ph,dp,dq,ddp = (self.U1@z for z in line[:5])
        psx,phx,dpx,dqx,vx,dvx = (self.X1@z for z in (S,T,Sp,Tp,v,dv))
        lap0,lap1 = -self.U1@(L*S),-self.U1@(L*T)
        Rval,dRval = self.M@R,self.M@dR
        rx,drx = self.Mx@R.real,self.Mx@dR.real
        # Coefficient of the trace-free part of dx tensor dx.
        deflections = 4*a/n*(wx*rx-c*wx**2)+2*a*vx**2
        der = (-2*H*deflections+4*a/n*(wx*drx-cp*wx**2)+4*a*vx*dvx
               -2*psx*dpx+2*phx*dqx+2*(dpx*phx+psx*dqx))
        tf = deflections-psx**2+phx**2+2*psx*phx
        slip,dslip = self.inv2@tf,self.inv2@der
        # log lapse and conformal factor means at second order.
        p0,dp0,ddp0 = 1.5*(S@S),3*(S@Sp),3*(Sp@Sp+S@Spp)
        q0,dq0 = 3*(S@T)-.5*(T@T),3*(Sp@T+S@Tp)-T@Tp
        J1 = cp-dp-H*ph
        J1p = cpp-ddp-Hp*ph-H*dq
        Jb = -ph*(cp-dp)+.5*H*ph**2
        Jbp = -dq*(cp-dp)-ph*(cpp-ddp)+.5*Hp*ph**2+H*ph*dq
        time = 3*(Jbp-H*Jb-cp*J1-ph*(J1p-H*J1-cp*H)+.5*ph**2*(Hp-H*H))
        curv = 6*ps**2+4*ps*lap0-self.r2*psx**2
        lapse = -(2*ps*lap1+self.r2*phx*(phx-psx))
        pi0 = (-1j*n-H)*W
        pi1 = (-1j*n-H)*(Rval-ph*W)+dRval-(1j*self.delta+cp)*W
        ft = 2*(pi0.conj()*pi1).real-2*c*abs(pi0)**2
        fg = 2*self.r2*(wx*rx+(ps-c)*wx*wx)
        fm = 2*u*u*W*Rval.real
        kg = a/n*(ft-fg-2*fm)
        T2 = self.inv@(time+12*H*Jb+6*J1**2+curv+lapse-6*u*u*c*c+kg)
        # d'' + 2H d' - 2u^2 d = Sd.  J=H d' - H' d obeys J'+2H J=H Sd.
        Sd = -T2[0]/3+ddp0+3*H*dp0-2*p0+H*dq0+2*(u*u-1)*q0
        Sp2 = T2[1:]/3+H*dslip+(2*(u*u-1)-self.ll[1:]/3)*slip
        return Sd,Sp2,slip,dslip,np.array([p0,dp0,ddp0,q0,dq0]),tf

    def initial(self):
        n,k = self.n,self.k
        L = self.ll[1:k+1]
        f = 3*(2*n-1/n)/(L-6)
        v = np.zeros(k)
        line = self.linear(-np.inf,f,v)
        self.delta = 0.
        src0 = self.kg_forcing(-np.inf,line)
        self.delta = -src0[k//2].real/(2*n)
        ind = self.Rdiff!=0
        R = np.zeros(self.length,complex)
        R[ind] = src0[ind]/self.Rdiff[ind]
        R[k//2] = .5*(sum(3*line[0]+line[1])-self.delta/n)
        dR = np.zeros_like(R)
        Sd,Sp2,*_ = self.quadratic(-np.inf,line,v,R,dR)
        p = Sp2/(self.ll[1:]/3-2)
        self.past_d = -Sd/2
        return np.r_[f,v,R.real,R.imag,dR.real,dR.imag,p,0*p,0.]

    def unpack(self,y):
        f,v,re,im,dre,dim,p,dp,j = np.split(y,self.slices)
        return f,v,re+1j*im,dre+1j*dim,p,dp,j[0]

    def rhs(self,t,y):
        f,v,R,dR,p,dp,j = self.unpack(y)
        u,a,H,Hp,c,cp,cpp = background(t,self.n)
        line = self.linear(t,f,v)
        ddR = self.kg_forcing(t,line)+2j*self.n*dR-self.Rdiff*R
        Sd,Sp2,*_ = self.quadratic(t,line,v,R,dR)
        ddp = Sp2-4*H*dp-(self.ll[1:]/3+2*u*u-4)*p
        return np.r_[line[-2],line[-1],dR.real,dR.imag,ddR.real,ddR.imag,
                     dp,ddp,H*Sd-2*H*j]

    def solve(self,u_end=10.,t_start=-22.,rtol=2.e-12):
        if u_end<=2 or t_start>=eta(1.01):
            raise ValueError("Choose a past start and u_end>2.")
        y0 = self.initial()
        self.sol = solve_ivp(self.rhs,[t_start,eta(u_end)],y0,method='DOP853',
                             rtol=rtol,atol=rtol/15,dense_output=True)
        if not self.sol.success:
            raise RuntimeError(self.sol.message)
        # d/H=0 at u=2 fixes the common origin of conformal time to this order.
        def translate(t,z):
            H = background(t,self.n)[2]
            return [self.sol.sol(t)[-1]/H**2]
        self.shift = [solve_ivp(translate,[eta(2.),eta(x)],[0.],method='DOP853',
                                dense_output=True,rtol=rtol,atol=rtol)
                      for x in [1.001,u_end]]
        if not all(y.success for y in self.shift):
            raise RuntimeError("Could not reconstruct the homogeneous mode.")
        self.u_end = u_end
        return self.solve_next(t_start,rtol)

    def kg_next(self,t,y):
        """O(zeta^2) forcing of the field itself. Its stress enters at order three."""
        f,v,R,dR,p,dp,j = self.unpack(y)
        u,a,H,Hp,c,cp,cpp = background(t,self.n)
        line = self.linear(t,f,v)
        Sd,Sp,slip,dslip,means,_ = self.quadratic(t,line,v,R,dR)
        n,W,wx,K = self.n,self.W,self.Wx,self.K
        ps,ph,pp,pq = [self.U1@z for z in line[:4]]
        p0,dp0,ddp0,q0,dq0 = means
        P,Q = self.U@np.r_[p0,p], self.U@np.r_[q0,p-slip]
        Pp,Qp = self.U@np.r_[dp0,dp], self.U@np.r_[dq0,dp-dslip]
        diffx = self.X1@(line[1]-line[0])
        V,Vp,Vx = self.M@R,self.M@dR,self.Mx@R
        lap = -self.M@(self.ll[:self.length]*R)
        M = cpp+2*H*cp-2*u*u*c
        M2 = Sd+cp**2-2*u*u*c**2
        freq = 2j*self.delta*Vp+2*n*self.delta*V+(self.delta**2+2*n*self.delta2)*W
        mass = M*V+M2*W-u*u*(2*ph*V+(2*Q+2*ph**2+4*c*ph)*W)
        laplace = 2*(ps+ph)*lap-2*(P+Q+(ps+ph)**2)*K*W
        gradient = self.r2*(diffx*Vx+(-self.X[:,1:]@slip+2*(ps+ph)*diffx)*wx)
        clock = ((3*pp+pq)*(Vp-(1j*n+H)*V-(1j*self.delta+cp)*W)
                 -(3*Pp+Qp)*(1j*n+H)*W)
        return self.project2@(freq+mass+laplace+gradient+clock)

    def solve_next(self,t_start,rtol):
        y0 = self.initial()
        n,k = self.n,self.k
        self.delta2 = 0.
        src = self.kg_next(-np.inf,y0)
        self.delta2 = -src[k//2].real/(2*n)
        f,v,R,dR,p,dp,j = self.unpack(y0)
        line = self.linear(-np.inf,f,v)
        _,_,slip,_,means,_ = self.quadratic(-np.inf,line,v,R,dR)
        A = self.U1@(3*line[0]+line[1])
        B = self.U@np.r_[3*means[0]+means[3],4*p-slip]
        W,U = self.W,self.M@R.real
        ind = self.diff2!=0
        V = np.zeros(len(src),complex)
        V[ind] = src[ind]/self.diff2[ind]
        V[k//2] = -.5*(self.delta2/n-(self.delta/n)**2
                        +self.wt@(U**2-2*A*W*U+(.5*A**2-B)*W**2))
        def deriv(t,z):
            v,dv = np.split(z,2)
            return np.r_[dv,2j*n*dv-self.diff2*v+self.kg_next(t,self.sol.sol(t))]
        self.sol2 = solve_ivp(deriv,[t_start,eta(self.u_end)],np.r_[V,0*V],
                              method="DOP853",rtol=rtol,atol=rtol/10,dense_output=True)
        if not self.sol2.success:
            raise ArithmeticError(self.sol2.message)
        return self

    def coefficients(self,u):
        """Harmonics of both metric potentials and both field corrections."""
        if not 1.001<=u<=self.u_end:
            raise ValueError("Request 1.001 <= u <= the final radius.")
        t = eta(u)
        y = self.sol.sol(t)
        f,v,R,dR,p,dp,j = self.unpack(y)
        u,a,H,Hp,c,cp,cpp = background(t,self.n)
        line = self.linear(t,f,v)
        Sd,Sp,slip,dslip,means,_ = self.quadratic(t,line,v,R,dR)
        p0,dp0,ddp0,q0,dq0 = means
        d = H*self.shift[int(u>=2)].sol(t)[0]
        d1 = (j+Hp*d)/H
        d2 = Sd-2*H*d1+2*u*u*d
        ddp = Sp-4*H*dp-(self.ll[1:]/3+2*u*u-4)*p
        ddR = self.kg_forcing(t,line)+2j*self.n*dR-self.Rdiff*R
        V,dV = np.split(self.sol2.sol(t),2)
        ddV = 2j*self.n*dV-self.diff2*V+self.kg_next(t,y)
        return dict(u=u,a=a,H=H,Hp=Hp,c=c,cp=cp,cpp=cpp,d=d,dp=d1,dpp=d2,
                    f=f,v=v,psi=line[0],phi=line[1],psip=line[2],phip=line[3],
                    psipp=line[4],p=np.r_[p0,p],q=np.r_[q0,p-slip],
                    pp=np.r_[dp0,dp],qp=np.r_[dq0,dp-dslip],ppp=np.r_[ddp0,ddp],
                    R=R,Rp=dR,Rpp=ddR,V=V,Vp=dV,Vpp=ddV,j=j,Sd=Sd)

    def fixed_volume(self,u):
        """Return coefficients of R^2 H_V^2 and its associated pressure at order two."""
        t = eta(u)
        f,v,R,dR,p,dp,j = self.unpack(self.sol.sol(t))
        u,a,H,Hp,c,cp,cpp = background(t,self.n)
        line = self.linear(t,f,v)
        Sd = self.quadratic(t,line,v,R,dR)[0]
        # Derivative with respect to eta of each piece, with no finite differences.
        ap = -2*H*a
        A = cp**2-4*H*cp*c+2*c*c*H*H
        Ap = 2*cp*cpp-4*(Hp*cp*c+H*cpp*c+H*cp**2)+4*c*cp*H*H+4*c*c*H*Hp
        B,Bp = 4*a*a-2*a,(8*a-2)*ap
        C = (6*a-16*a*a+6*a**3)/(6*self.n)
        Cp = (6-32*a+18*a*a)*ap/(6*self.n)
        F = a*(2*j+A)-B*c*c+C*c
        dF = ap*(2*j+A)+a*(2*H*(Sd-2*j)+Ap)-Bp*c*c-2*B*c*cp+Cp*c+C*cp
        return np.array([F,-F-dF/(3*H)])

    def fields(self,u,x):
        """Reconstruct all local variables, including nonlinear fluid give-back."""
        g = self.coefficients(u)
        x = np.atleast_1d(x)
        r2 = 1-x*x
        U,X,XX = basis(self.k*3//2,x)
        W,Wx = U[:,self.k//2],X[:,self.k//2]
        n = self.n
        def value(key,mat=U):
            vec = g[key]
            i = int(key.startswith('psi') or key.startswith('phi'))
            return mat[:,i:i+len(vec)]@vec
        def lap(key):
            return r2*value(key,XX)-3*x*value(key,X)
        a,H,c,cp,d,dp = [g[j] for j in ['a','H','c','cp','d','dp']]
        ps,ph,p,q = [value(j) for j in ['psi','phi','p','q']]
        psx,phx,px,qx = [value(j,X) for j in ['psi','phi','p','q']]
        J1 = cp-value('psip')-H*ph
        J2 = dp-value('pp')-ph*(cp-value('psip'))+H*(ph**2/2-q)
        J1x = -value('psip',X)-H*phx
        J2x = (-value('pp',X)-phx*(cp-value('psip'))+ph*value('psip',X)
               +H*(ph*phx-qx))
        R,Rp,Rx = value('R'),value('Rp'),value('R',X)
        pi0 = (-1j*n-H)*W
        pi1 = (-1j*n-H)*(R-ph*W)+Rp-(1j*self.delta+cp)*W
        kin1 = abs(pi0)**2
        kin2 = 2*(pi0.conj()*pi1).real-2*c*kin1
        grad1 = r2*Wx**2
        grad2 = 2*r2*(Wx*Rx.real+(ps-c)*Wx*Wx)
        kg1 = (a*(kin1+grad1)+W**2)/n
        kg2 = (a*(kin2+grad2)+2*W*R.real)/n
        kgj1 = -2*a/n*(pi0.conj()*Wx).real
        kgj2 = -2*a/n*((pi1-2*c*pi0).conj()*Wx+pi0.conj()*Rx).real
        e0 = 1.5*a
        e1 = 6*ps+2*lap('psi')+6*H*J1-3*u*u*c-kg1
        e2 = (6*p+2*lap('p')+6*ps**2+4*ps*lap('psi')-r2*psx**2
              +6*H*J2+3*J1**2-3*u*u*(d+c*c)-kg2)
        j1,j2 = 2*J1x-kgj1,2*J2x-kgj2
        # Intrinsic radiation density contrast relative to radiation at the
        # actual volume radius, and the covariant velocity in the conformal metric.
        v1 = j1/(2*a)
        v2 = (j2-(4/3)*e1*v1)/(2*a)
        dr1 = 2*c+e1/e0
        dr2 = 2*d+2*c*c+(e2-2*a*r2*v1*v1+2*c*e1)/e0
        return dict(dr1=dr1,dr2=dr2,v1=v1,v2=v2,psi=ps,phi=ph,p=p,q=q,
                    g=g,value=value,lap=lap,W=W,Wx=Wx,r2=r2,R=R,V=value('V'))

    def charges(self,u):
        data = self.fields(u,self.x)
        g = data['g']
        A,B,v,ps,ph,p,q,R,V,W = [data[j] for j in
            ['dr1','dr2','v1','psi','phi','p','q','R','V','W']]
        r1 = self.wt@A
        r2 = self.wt@(B-A*A/8-3*ps*A+(2/3)*self.r2*v*v)+r1*r1/8
        T = 3*ps+ph
        J1 = self.delta*W**2+2*self.n*W*R.real-W*data['value']('Rp').imag
        J2 = (self.delta2*W**2+2*self.delta*W*R.real+self.n*(2*W*V.real+abs(R)**2)
              -(W*data['value']('Vp')+R.conj()*data['value']('Rp')).imag)
        J1net = self.wt@(J1-T*self.n*W**2)
        J2net = self.wt@(J2-T*J1+(.5*T*T-3*p-q)*self.n*W**2)
        return np.array([r1,r2,J1net,J2net])
