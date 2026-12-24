"""Evaluate the *unexpanded* local equations on the truncated radial solution.

The sample points need not be projection nodes and can include the poles.
The fluid equations are checked separately in potential and entropy form.
"""
import numpy as np

from radial import eta,SQ


def assemble(sol,u,x,z):
    o = sol.fields(u,x)
    g,val,lap,W,Wx,r = [o[j] for j in ['g','value','lap','W','Wx','r2']]
    u0 = u*np.exp(z*g['c']+z*z*g['d'])
    H = g['H']+z*g['cp']+z*z*g['dp']
    Hp = g['Hp']+z*g['cpp']+z*z*g['dpp']
    def pair(a,b):
        return z*val(a)+z*z*val(b)
    # Derivatives at independent spatial points are evaluated from the polynomials.
    from radial import basis
    _,Dx,Dxx = basis(3*sol.k//2,x)
    def radial(a,b,mat):
        return z*val(a,mat)+z*z*val(b,mat)
    ps,ph = pair("psi","p"),pair("phi","q")
    psx,phx = radial("psi","p",Dx),radial("phi","q",Dx)
    psxx,phxx = radial("psi","p",Dxx),radial("phi","q",Dxx)
    psp,php,pspp = pair("psip","pp"),pair("phip","qp"),pair("psipp","ppp")
    pspx = radial("psip","pp",Dx)
    psL,phL = z*lap("psi")+z*z*lap("p"),z*lap("phi")+z*z*lap("q")
    speed = z*o['v1']+z*z*o['v2']
    dens = 1+z*o['dr1']+z*z*o['dr2']
    N,warp = np.exp(ph),np.exp(2*ps)
    G2 = 1/(1-warp*r*speed**2)
    if min(dens)<=0 or min(G2)<=0:
        raise ArithmeticError("Trial amplitude exceeds the positive fluid regime.")
    return locals()


def exact_errors(sol,u,x,z):
    o = assemble(sol,u,x,z)
    r,H,Hp,N,u0,warp,n = [o[j] for j in ('r','H','Hp','N','u0','warp')]+[sol.n]
    psx,phx,psxx,phxx,psp,php,pspp,pspx,psL,phL = [o[j] for j in
        ('psx','phx','psxx','phxx','psp','php','pspp','pspx','psL','phL')]
    pair,W,Wx,radial,Dx,lap = [o[j] for j in ('pair','W','Wx','radial','Dx','lap')]
    G2,v = o['G2'],o['speed']
    rf = 1.5*o['dens']/u0**2
    energy = (4*G2-1)*rf/3
    momentum = (4/3)*rf*G2*v
    tensor = momentum*v
    freq = n+z*sol.delta+z*z*sol.delta2
    X = W+pair('R','V')
    Xx = Wx+radial('R','V',Dx)
    Xp = pair('Rp','Vp')-1j*freq*X
    Xpp = pair('Rpp','Vpp')-2j*freq*pair('Rp','Vp')-freq**2*X
    Xlap = -sol.K*W+z*lap('R')+z*z*lap('V')
    Pi = (Xp-H*X)/N
    K,M,V = abs(Pi)**2,warp*r*abs(Xx)**2,u0**2*abs(X)**2
    scale = z/(n*u0**2)
    energy += scale*(K+M+V)
    momentum -= 2*scale*(Pi.conj()*Xx).real
    tensor += 2*scale*abs(Xx)**2
    kg = (Xpp-(Hp+H*H)*X+N**2*u0**2*X-(3*psp+php)*(Xp-H*X)
          -N**2*warp*(Xlap+r*(phx-psx)*Xx))
    J = (H-psp)/N
    Jp = (Hp-pspp)/N-php*J
    Jx = -pspx/N-phx*J
    curv = warp*(3+2*psL-r*psx**2)
    ham = curv+3*J*J-1.5*u0**2-energy
    mom = 2*Jx-momentum
    trace = (3*(Jp-H*J)/N-warp*(phL+r*phx*(phx-psx))+6*J*J+
             curv-3*u0**2+scale*(K-M-2*V))
    tf = psxx-phxx+psx**2-phx**2-2*psx*phx-tensor
    return np.array([max(abs(v)) for v in [ham,mom,trace,tf,kg]])


def flux(sol,t,x,z):
    """Fluxes for an irrotational radiation fluid in the (eta,x) chart."""
    o = assemble(sol,-1/np.tanh(t/SQ),x,z)
    N,g,v,H,ps,r,rho = [o[j] for j in ('N','G2','speed','H','ps','r','dens')]
    # Entropy divergence with spatial Jacobian sqrt(1-x^2).
    S = np.sqrt(r*g)*rho**.75*np.exp(-3*ps)
    Fx = S*N*np.exp(2*ps)*r*v
    # Curl of rho^1/4 U_mu.  The norm constraint is already enforced.
    w = rho**.25*np.sqrt(g)
    return np.array([S,Fx,v*w,-N*w])


def fluid_errors(sol,u,x,z,dt=6e-4,dx=2e-4):
    t = eta(u)
    def derivative(fn,h):
        return (8*(fn(h)-fn(-h))-(fn(2*h)-fn(-2*h)))/(12*h)
    ft = derivative(lambda d: flux(sol,t+d,x,z),dt)
    fx = derivative(lambda d: flux(sol,t,x+d,z),dx)
    return np.array([max(abs(ft[0]+fx[1])),max(abs(ft[2]-fx[3]))])


def trial(sol,amplitudes=(1e-3,5e-4,2.5e-4,1.25e-4),us=(1.25,2.,4.)):
    x = np.linspace(-1,1,41)
    inner = np.linspace(-.89,.89,31)
    return np.array([np.max([np.r_[exact_errors(sol,u,x,z),fluid_errors(sol,u,inner,z)]
                             for u in us],axis=0) for z in amplitudes])
