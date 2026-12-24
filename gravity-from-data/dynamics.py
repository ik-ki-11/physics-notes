"""Evolve two tabulated sources from shared initial conditions. Reobserve one comoving source."""
import mpmath as mp
import numpy as np
from scipy.integrate import solve_ivp
from scipy.interpolate import CubicHermiteSpline

from histories import Problem
from observations import load, save
from twins import CENTER, HALF, TARGETS, Twins


def table(twin, target, N):
    """Tabulate F and its slope in squared Hubble units. No time or z column is returned."""
    z = np.unique(np.r_[np.linspace(0.,2.33,N+1),CENTER,CENTER-HALF,CENTER+HALF])
    X,rho = twin.response(z,target)
    dF = 3*rho/(2*X*(1+twin.q(z,target)))
    assert np.min(np.diff(X))>0 and np.min(dF)>0
    return CubicHermiteSpline(X,rho,dF)


def evolve(F, L, redshift, step):
    # Evolve only the learned function F. Neither a reference H nor bump enters this RHS.
    def rhs(x,y):
        X,chi = y
        return 3*F(X)/F(X,1), L*np.exp(x)/np.sqrt(X)

    out = solve_ivp(rhs,(0.,np.log1p(2.33)),[1.,0.],method="DOP853",dense_output=True,
                    rtol=2e-12,atol=2e-14,max_step=step)
    if not out.success:
        raise RuntimeError(out.message)
    X,chi = out.sol(np.log1p(redshift))
    u = L/np.sqrt(X)
    q = 3*F(X)/(2*X*F(X,1))-1
    return X,chi,u,q


def rederive(d,twin):
    rows,summary = [],[]
    for target in TARGETS:
        for N,step in [(2500,.002),(10000,.001),(40000,.0005)]:
            F = table(twin,target,N)
            X,m,u,q = evolve(F,twin.base.L,d.z,step)
            y = np.select([d.kind=="DH",d.kind=="DM"],[u,m],np.cbrt(d.z*m*m*u))
            ref = twin.readings(d,target)
            err = abs(y-ref)
            rel = np.max(abs(F(X)/(1+d.z)**3-1))
            qs = q[d.z==CENTER][0]
            summary.append((target,N,step,qs,abs(qs-target),np.max(err),rel))
            if N==40000:
                assert abs(qs-target)<1e-7 and max(err)<2e-8
                rows.extend((target,i+1,d.z[i],d.kind[i],v,ref[i],err[i]) for i,v in enumerate(y))
    save("evolution.csv","target intervals max_step q_returned q_abs_error distance_max_error "
         "dust_max_relative_error",summary)
    save("integrated.csv","target row z observable evolved constructed abs_error",rows)


def drift(twin):
    """Contrast Taylor prediction with a high-precision integration of successive light rays."""
    with mp.workdps(72):
        a = mp.mpf
        p,n,_ = [a(str(v)) for v in twin.base.theta]
        b = a(str(twin.base.b))
        z, w = a(str(CENTER)), a(str(HALF))
        def H0(y):
            return mp.exp(mp.log1p(p*b*mp.expm1(n*mp.log1p(y))/n)/p)
        E = H0(z)
        qs = b*mp.power(1+z,n)/mp.power(E,p)-1
        def H(y,target):
            s = (y-z)/w
            if abs(s)>=1:
                return H0(y)
            f = s*(1-s*s)**4*(1-16*s*s+35*s**4)
            return 1/(1/H0(y)+(qs-target)*w*f/((1+z)*E))
        def shifted(target,tau,steps):
            # o,e are scale factors of observer and emitter, tau=H0*observer proper time.
            def rhs(x):
                o,e = x
                return mp.matrix([o*H(1/o-1,target),e*e*H(1/e-1,target)/o])
            v = mp.matrix([1,1/(1+z)])
            dt = tau/steps
            for _ in range(steps):
                a1 = rhs(v)
                a2 = rhs(v+dt*a1/2)
                a3 = rhs(v+dt*a2/2)
                a4 = rhs(v+dt*a3)
                v += (a1+2*a2+2*a3+a4)*dt/6
            return v[0]/v[1]-1-z
        # A unit choice for an illustration, with a consistent uncalibrated ruler.
        c = a(299792458)
        mpc_m = a("3.0856775814913673e22")
        h0 = a(70000)/mpc_m
        year = a("365.25")*86400
        rows = []
        for years in [1,10,20,50,100]:
            tau = h0*year*years
            deriv = 1+z-E
            second = [((1+q)*E*E/(1+z)-E-(b-1)*(1+z)) for q in map(a,["-.2",".2"])]
            d2 = second[1]-second[0]
            dz = d2*tau*tau/2
            exacts = []
            for steps in [2,4]:
                shifts = [shifted(q,tau,steps) for q in map(a,["-.2",".2"])]
                exacts.append(shifts[1]-shifts[0])
            assert abs(exacts[0]/exacts[1]-1)<a("1e-18")
            assert abs(exacts[-1]/dz-1)<a("1e-5")
            v = c/(1+z)
            rows.append([float(k) for k in [years,E,deriv,*second,d2,tau,v*deriv*tau,dz,
                         exacts[-1],v*exacts[-1],abs(exacts[-1]/dz-1)]])
    save("drift.csv","years E z1 z2_minus z2_plus delta_z2 H0_dt common_dv_ms delta_z_leading "
         "delta_z_integrated delta_v_ms relative_correction",rows)


if __name__=="__main__":
    data = load()
    twins = Twins(Problem(data).fit())
    rederive(data,twins)
    drift(twins)
