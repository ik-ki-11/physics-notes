"""Independent tests of the angular traces, field response, geometry and certificates.

This file does not use a network or a random sky. Randomness in the small Fock
and distance tests uses fixed seeds. Run python checks.py from this directory.
"""
import itertools
from fractions import Fraction
import math
import numpy as np
from scipy.integrate import solve_ivp
from scipy.special import eval_chebyu, roots_chebyu, roots_legendre

import gravity as g
import transverse as tr
import metric as mt
import stationary as st
import evolution as ev
import aperture as ap


def check(test, msg):
    if not test:
        raise AssertionError(msg)


def close(actual, expected, tol=1e-10, msg="numerical mismatch"):
    np.testing.assert_allclose(actual, expected, rtol=tol, atol=tol, err_msg=msg)


def angular_momentum(n):
    """Hermitian generators at spin n/2 in increasing m order."""
    j = n/2
    m = np.arange(n+1)-j
    up = np.diag(np.sqrt((j-m[:-1])*(j+m[:-1]+1)), -1)
    return np.array([(up+up.T)/2, (up-up.T)/(2j), np.diag(m)], dtype=complex)


def direct_transverse(i, j):
    """Independent projection by the kernel of divergence, without a reduced
    coefficient, 6j symbol or selection-rule shortcut.

    Product of the two scalar matrix elements is decomposed by diagonalizing
    their total spin. In a left-invariant frame divergence is a sum of
    directional derivatives on symmetric tensor components. Solve each null
    space, then measure how much power landed in each right input spin.
    """
    A = np.array([np.kron(x, np.eye(j+1)) for x in angular_momentum(i)])
    B = np.array([np.kron(np.eye(i+1), y) for y in angular_momentum(j)])
    C = A+B
    vals, vec = np.linalg.eigh((C@C).sum(0))
    degrees = np.rint(np.sqrt(4*vals+1)-1).astype(int)
    transforms = {n:vec[:, degrees == n] for n in sorted(set(degrees))}
    e = [np.diag([1,-1,0])/np.sqrt(2), np.diag([1,1,-2])/np.sqrt(6)]
    for a,b in ((0,1), (0,2), (1,2)):
        v = np.zeros((3,3))
        v[a,b] = v[b,a] = 1/np.sqrt(2)
        e.append(v)
    basis = np.array(e)
    sums = {}
    forbidden = 0.
    for left,U in transforms.items():
        adj = U.conj().T
        gen = -2j*adj@C@U
        vec_div = np.concatenate(gen, axis=1)
        vector = np.concatenate(-2j*adj@B, axis=0)
        tensor_div = np.einsum("fab,amn->bmfn", basis, gen).reshape(3*(left+1), -1)
        unproj = -4*np.einsum("fab,amn,bnp->fmp", basis, adj@A, B)
        for s, D, src in [(1, vec_div, vector), (2, tensor_div, unproj.reshape(5*(left+1), -1))]:
            # At left spin zero D vanishes identically. A relative-only SVD
            # threshold would mistake roundoff for nonzero singular values.
            _, sigma, vh = np.linalg.svd(D, full_matrices=True)
            ker = vh[np.count_nonzero(sigma > 1e-10):].conj().T
            close(D@ker, 0., 2e-10, "frame divergence")
            for right,V in transforms.items():
                val = (i+1)*(j+1)*np.linalg.norm(ker.conj().T@src@V)**2
                if abs(left-right) != 2*s:
                    forbidden = max(forbidden, val)
                    continue
                ell = (left+right)//2
                sums[ell,s] = sums.get((ell,s), 0.) + val
    return sums, forbidden


def spin_checks():
    err, leak, count = 0., 0., 0
    for i,j in [(0,3), (1,1), (1,4), (2,2), (2,5), (3,4), (4,4), (4,6),
                (4,8), (5,5), (5,7), (6,6)]:
        sums, bad = direct_transverse(i,j)
        leak = max(leak,bad)
        for s in (1,2):
            for ell in range(s, i+j+2):
                expect = float(tr.angular(i,j,ell,s))
                err = max(err, abs(sums.get((ell,s),0.)-expect)/max(1., abs(expect)))
                count += 1
    check(leak < 2e-19 and err < 2e-11, "vector / TT trace")
    # A strictly nonzero, positive, pressureless TT line.
    j, nu, diag = tr.transitions(4,6,2,1.)
    close(j, [4,6,8])
    close(nu, [0.,-2.,-4.])
    close(tr.diagnostics(diag[-1]), [132/7, 0., 132/7])
    return dict(spin_cases=count, spin_relative=err, forbidden_power=leak)


def scalar_checks():
    """Integrate the full S^3 addition kernel over a three-angle grid, including
    directions other than the state's axis, rather than using shell degeneracy."""
    x,p = roots_chebyu(9)
    z,r = roots_legendre(8)
    phi = np.arange(17)*2*np.pi/17
    X,Z,U = np.meshgrid(x,z,phi,indexing="ij")
    rad, sine = np.sqrt(1-X*X), np.sqrt(1-Z*Z)
    coord = np.stack([v.ravel() for v in [X, rad*Z, rad*sine*np.cos(U), rad*sine*np.sin(U)]],1)
    w = (p[:,None,None]*r[None,:,None]*np.ones((1,1,17))/(np.pi*17)).ravel()
    close(w.sum(),1.)
    inner = coord@coord.T
    c = np.array([0., .27, .5, .92, 1.])
    probes = 4*(coord[:,0,None]*c + coord[:,1,None]*np.sqrt(1-c*c))**2-1
    k = 4
    source = eval_chebyu(k,coord[:,0])
    amp = w[:, None]*probes*source[:,None]
    close(amp.T@source,(4*c*c-1)/3)
    worst = 0.
    for l in (1,2,3,4):
        kernel = (l+1)*eval_chebyu(l,inner)
        for j in range(7):
            projector = (j+1)*eval_chebyu(j,inner)
            calc = np.sum((w*source)*((kernel*projector)@(w*source)))
            target = (l+1)*(j+1)/(k+1) if g.allowed(k,j,l) else 0.
            worst = max(worst, abs(calc-target))
            if l == 2:
                v = w*probes[:,0]
                match = v@((projector*((k+1)*eval_chebyu(k,inner)))@v)
                ref = (j+1)*(k+1)/3 if g.allowed(k,j,l) else 0.
                worst = max(worst, abs(match-ref))
                out = np.sum(amp*(projector@amp), axis=0)
                compare = np.array([g.axis_power(k,j,u) for u in c])
                worst = max(worst, np.max(abs(out-compare)))
    # Degree-two phase experiment. Direct angular integrals for the scalar,
    # Killing vector and the two handed tensor bases on unit quaternions.
    def scalar_pair(axis):
        f = coord@axis
        return 4*f*f-1,8*f[:,None]*(axis[None,:]-f[:,None]*coord)
    A,da = scalar_pair(np.array([1.,0.,0.,0.]))
    B,db = scalar_pair(np.array([.5,math.sqrt(.75),0.,0.]))
    close(w@(A*B),0.)
    for degree,truth in [(2,.25),(4,11/20)]:
        kernel = (degree+1)*eval_chebyu(degree,inner)
        y = w*A*B
        close(y@(kernel@y),truth)
    current = (A[:,None]*db-B[:,None]*da)/2
    total = w@np.sum(current**2,axis=1)
    kill = sum((w@(coord[:,i]*current[:,j]-coord[:,j]*current[:,i]))**2*2
               for i,j in itertools.combinations(range(4),2))
    close([total,kill,total-kill],[5.,8/3,7/3])
    for hand in (-1,1):
        vector = coord[:,1:]
        def frame(d):
            return (-d[:,0,None]*vector+coord[:,0,None]*d[:,1:]
                    +hand*np.cross(vector,d[:,1:]))
        a,b = frame(da),frame(db)
        C = a.T@(w[:,None]*b)
        C = (C+C.T)/2-np.eye(3)*np.trace(C)/3
        close(np.sum(C*C),8/3)
        self_overlap = a.T@(w[:,None]*a)
        close(self_overlap,np.eye(3)*np.trace(self_overlap)/3)
    for k in (1,2,3,4,9,17):
        for u in c:
            expected = ((4*u*u-1)/3)**2+g.axis_residual(k,u)
            worst = max(worst,abs(expected-g.axis_power(k,k,u)))
    check(worst<5e-11,"S^3 quadrature and axis identities")
    return dict(scalar_quadrature=worst)


def fock_checks():
    """Act with both quadratic observables on explicit Fock vectors.
    This test includes off-diagonal complex symmetrized covariances and
    checks cat versus incoherent mixture at first and second order.
    """
    rng = np.random.default_rng(9127)
    count = 3
    def random_pair():
        a,b = rng.normal(size=(2,count,count))+1j*rng.normal(size=(2,count,count))
        return (a+a.conj().T)/2, (b+b.T)/2
    ops = [random_pair(), random_pair(), random_pair()]
    def ladder(state, mode, kind):
        t = list(state)
        x = t[mode] + (1 if kind==1 else 0)
        t[mode] += kind
        return tuple(t), math.sqrt(max(x, 0))
    def act(psi, pair):
        a,b = pair
        out = {}
        for n,v in psi.items():
            for i,j in itertools.product(range(count),repeat=2):
                for s,t,coef in [(1,-1,a[i,j]), (-1,-1,b[i,j]/2), (1,1,b[i,j].conjugate()/2)]:
                    m,x = ladder(n,j,t)
                    m,y = ladder(m,i,s)
                    if x*y:
                        out[m] = out.get(m,0)+coef*x*y*v
        return out
    def dot(a,b):
        return sum(v.conjugate()*b.get(m,0) for m,v in a.items())
    def statistics(psi):
        vecs = [act(psi,op) for op in ops]
        mean = np.array([dot(psi,v).real for v in vecs])
        raw = np.array([[dot(u,v).real for u in vecs] for v in vecs])
        return mean, raw
    mean, raw = statistics({(1,0,0):1.})
    predicted = np.array([[(np.vdot(a[1:,0],c[1:,0]) + np.vdot(b[0],d[0])
                            + .5*np.vdot(b,d)).real for a,b in ops] for c,d in ops])
    err = np.max(abs(raw-np.outer(mean, mean)-predicted))
    for n in (3,4,8):
        x,y = (n,0,0),(0,n,0)
        mx,rx = statistics({x:1.})
        my,ry = statistics({y:1.})
        for angle in (0.,1.05,2.77):
            m,v = statistics({x:1/np.sqrt(2),y:np.exp(1j*angle)/np.sqrt(2)})
            err = max(err,np.max(abs(m-(mx+my)/2)),np.max(abs(v-(rx+ry)/2)))
    # A separate number-conserving N=2 cat. Its one-body mean has no phase
    # but its second moment includes the two-hop matrix element 2*A_ab^2.
    for i,phase in enumerate((0.,.9,math.pi/2,math.pi)):
        a = ops[i%len(ops)][0]
        op = (a,np.zeros_like(a))
        x,y = (2,0,0),(0,2,0)
        pure = {x:1/math.sqrt(2),y:np.exp(1j*phase)/math.sqrt(2)}
        z = act(pure,op)
        z1,z2 = act({x:1.},op),act({y:1.},op)
        diff = dot(z,z)-.5*(dot(z1,z1)+dot(z2,z2))
        err = max(err,abs(diff-2*(np.exp(1j*phase)*a[0,1]**2).real))
    check(err < 5e-12,"Fock-space factors")
    return dict(fock_covariance=err)


def response_checks():
    errors = []
    def residual(*terms):
        errors.append(abs(sum(terms))/(1+sum(abs(x) for x in terms)))
    for ell in range(2,10):
        L,d,w2 = g.spectrum(ell)
        for k in (1,2,4,11):
            for j in range(abs(k-ell),k+ell+1,2):
                for mass in (1.,2.,15.7,100.):
                    for sign in (1,-1):
                        nu, amp = g.transition(ell,j,k,mass,sign)
                        D,Q,P,slip,F,psi,phi,X3,X4,W,active = amp
                        U = -1j*nu*D/L
                        V = -1j*nu*(F-3*psi)/L
                        residual(-1j*nu*U, P, -d*slip/3)
                        residual(-1j*nu*V, F/3, phi)
                        residual(-d*psi,-D,-F)
                        residual(1j*nu*psi,-U,-V)
                        residual(-3*nu**2*psi,-L*phi,-active)
                        residual(X4, -2*D, 6*P)
                        residual(X4, -6*nu**2*psi,-2*L*phi,4*d*psi)
                        residual(X3,4*d*psi)
    check(max(errors)<1e-10,"linear Einstein, conservation or trace equations")
    mu_star = g.sound_mass(4,6,2)
    omega = np.sqrt(2/3)
    close(g.shell(6,mu_star)-g.shell(4,mu_star), omega)
    try:
        g.transition(2,4,6,mu_star)
    except ArithmeticError:
        pass
    else:
        raise AssertionError("Stationary pole was accepted")
    t = np.linspace(0,60,1201)
    err = 0.
    for nu in (0.,omega,omega*(1+1e-9),1.3*omega):
        exact = g.retarded(t,nu,omega)
        def rhs(x,y):
            return np.array([y[1],np.exp(-1j*nu*x)-omega**2*y[0]])
        sol = solve_ivp(rhs,(0.,60.),np.zeros(2,complex),t_eval=t,method="DOP853",
                        atol=2e-14,rtol=5e-13)
        err = max(err,np.max(np.abs(sol.y[0]-exact)))
    check(err<1e-9,"retarded response at resonance")
    return dict(response_cases=len(errors)//8, linear_residual=max(errors), retarded_error=err)


def geometric_checks():
    """Verify the second variations with direct, finite-amplitude metrics.
    The lapse has a nontrivial relative phase. The numerical curvature
    integral uses the unintegrated conformal transformation formula.
    """
    x, w = roots_chebyu(42)
    w /= w.sum()
    Y = (4*x*x-1)[None,:]
    grad2 = (64*x*x*(1-x*x))[None,:]
    t = np.arange(64)[:,None]*(2*np.pi/64)
    def integrate(eps):
        u = eps*np.cos(t)
        du = -eps*np.sin(t)
        v = .74*eps*np.cos(t+.46)
        dv = -.74*eps*np.sin(t+.46)
        psi = u*Y
        N = np.exp(v*Y)
        vol = np.exp(-3*psi)
        avg = lambda f: ((f*vol)@w)/(vol@w)
        R3 = np.exp(2*psi)*(6-32*psi-2*u**2*grad2)
        C = (vol@w)**(2/3)*avg(R3)-6
        K = 3*du*Y/N
        T = avg(2*K**2/3)
        dK = 3*(-psi-du*dv*Y**2)/N
        lapN = N*np.exp(2*psi)*(-8*v*Y+(v**2-u*v)*grad2)
        active = avg((dK+lapN)/N-K**2/3)
        return np.array([C.mean(),T.mean(),active.mean()])/eps**2
    predicted = np.array([5.,3.,4*.74**2 + 1.5*.74*np.cos(.46)+3.])
    c1,c2 = integrate(.004),integrate(.002)
    estimate = (4*c2-c1)/3
    close(estimate,predicted,2e-8,"exact dynamic lapse average")
    # Left invariant, volume-preserving Berger deformation, a TT eigenmode at ell=2.
    lam = np.array([1.,2.,-3.])/np.sqrt(14.)
    def berger(a):
        return 2*(2*np.exp(-a*lam).sum()-np.exp(2*a*lam).sum())
    e = .002
    tt = (berger(e)+berger(-e)-12)/(2*e**2)
    close(tt,-8/4,1e-6,"Berger scalar curvature")
    return dict(dynamic_geometry=max(abs(estimate-predicted)), berger_coefficient=tt)


def cell_checks():
    """Closed polygon lengths, both signs of curvature, and a nonhomogeneous S^3."""
    rng = np.random.default_rng(157)
    err = 0.
    for n in (4,6,12,40,126):
        for x in np.r_[.1,.56,1.3,math.pi/2]:
            a = 2*np.pi*np.arange(1,n)/n
            chord = 2*np.sin(x)*np.abs(np.sin(a/2))
            ratio = chord/(2*np.arcsin(np.minimum(1.,chord/2)))
            err = max(err,abs(ratio.max()/ratio.min()-mt.cap_ratio(x,n)))
        y = rng.normal(size=(n,6))
        lhs = np.sum((np.roll(y,n//2,axis=0)-y)**2)
        rhs = np.sum((np.roll(y,1,axis=0)-y)**2)/np.sin(np.pi/n)**2
        check(lhs <= rhs,"DFT comparison")
    check(err<1e-11,"spherical distortion")
    for K in (-1.,-.5,0.,.8,1.):
        cell = mt.cells(K,.001)
        close(cell[-1],K,2e-6,"signed cell")
        check(min(cell[4:6]) >= -1e-12,"joint price")
    radii = .24/2**np.arange(6)
    values = [mt.reconstruct(.02,r) for r in radii]
    errs = np.array([abs(b-a) for a,b,_ in values])
    close([2*q[:,0].sum() for _,_,q in values],values[0][0],1e-11)
    check(np.all((errs[:-1]/errs[1:] > 3.8)&(errs[:-1]/errs[1:] < 4.2)), "local quadratic convergence")
    check(max(np.max(z[:,3]) for _,_,z in values) < 2e-11,"geodesic residual")
    return dict(ring_error=float(err),ray_final_error=float(errs[-1]),
                ray_ratio=float(errs[-2]/errs[-1]))


def aperture_checks():
    """Check the finite-price link to the same curvature covariance as the clock."""
    r = np.linspace(.05,math.pi/2,141)
    close(ap.transfer(0,r),1.,5e-11,"constant conformal change")
    close(ap.transfer(2,r),ap.quadrupole(r),5e-11,"closed quadrupole transfer")
    check(ap.transfer(4,1.37)>0 and ap.transfer(4,1.38)<0, "opposite transfer signs")
    close(ap.transfer(4,ap.BLIND),0.,1e-13)
    largest = 0.
    for l in (2,4,6,8):
        L = l*(l+2)
        close(ap.transfer(l,r),ap.transfer(l,r,96),1e-10,"quadrature order")
        close(ap.transfer(l,math.pi/2),-3*(-1)**(l//2)/((L-3)*(l+1)),1e-13)
        z = g.plateau(l,4,100.)
        close(z[0,g.R3,g.R3]/(8*(L-3)),g.geometry(l,z)[0])
        for t in (.5,1.,ap.BLIND):
            diff = abs(ap.shooting_transfer(l,t)-ap.transfer(l,t))
            largest = max(largest,float(diff))
    check(largest < 1e-8, "independent finite-radius geodesic calculation")
    # Non-zonal check with the equal-proper-radius cross of the ray test.
    # Its three tangent axes need not have equal Hessian eigenvalues.
    for t in (.5,1.25):
        s = mt.edge(1.,t,4)
        ds = 2*math.cos(t)/math.sqrt(1+math.cos(t)**2)
        def response(h):
            sides = mt.reconstruct(h,t)[2][:,2]
            return 4*sum(sides-s)/(t*ds-s)
        def derive(h):
            return (response(h)-response(-h))/(2*h)
        close((4*derive(.00025)-derive(.0005))/3,-20*ap.transfer(2,t),1e-8,
              "quadrupole on three orthogonal planes")
    tt = max(abs(ap.berger_transfer(t)-ap.tensor_two(t)) for t in (.25,.5,1.,ap.BLIND,1.5))
    check(tt < 1e-8,"nonlinear Berger metric geodesics")
    return dict(polar_transfer_error=largest, blind_degree_four=float(ap.transfer(4,ap.BLIND)),
                berger_rays=tt)


def spectral_checks():
    l,k,m = 2,4,100.
    t = np.array([.005,.03,.25,1.,40.,200.])
    x,tail = g.components(l,k,m,t)
    y,_ = g.components(l,k,m,t,cutoff=3200)
    close(x,y,2e-12,"cutoff doubling (roundoff test)")
    cov = x.sum(0)
    close(cov[-1],g.plateau(l,k,m),1e-10,"zero frequency")
    positive = []
    for matrix in cov.reshape(-1,len(g.NAMES),len(g.NAMES)):
        val = np.linalg.eigvalsh(matrix)
        positive.append(min(val)/(1+max(val)))
    check(min(positive)>-1e-11,"symmetrized matrix should be PSD")
    close(g.plateau(2,4,2)[0,g.R4,g.R4],0.)
    check(g.plateau(2,4,2)[0,g.W,g.W]>0,"tidal trace cancellation")
    close(g.plateau(2,4,100,c=1.),0.)
    close(g.axis_residual(4,0.),14/45)
    # Active lapse term from the independent acceleration-source expression.
    c = g.geometry(l,cov)
    close(c[:,2],c[:,1]-cov[:,0,g.PHI,g.ACTIVE],2e-9)
    for s in (1,2):
        x,_ = tr.components(l,k,m,t,s)
        y,_ = tr.components(l,k,m,t,s,cutoff=3200)
        close(x,y,2e-12,"transverse cutoff")
        close(x.sum(0)[-1],tr.zero(l,k,m,s),1e-9)
    # Exact moments of the shifts in the scalar vacuum. Check asymptotic coefficients.
    ratios = []
    for ell in (2,3,6):
        L,d,_ = g.spectrum(ell)
        tau = .0008
        lines = g.vacuum_lines(ell,2.,math.ceil(8/tau))
        vac = (ell+1)**2*g.covariance(lines,[tau])[0]
        limit = np.sqrt(np.pi)*(ell+1)**2/64
        C,T,B = g.geometry(ell,vac)
        predicted = limit*np.array([(4*L-10)/(5*d),(5*L-9)/(15*d)])
        ratios.extend(abs(np.array([T,B])*tau**3/predicted-1))
        ratios.append(abs(vac[0,g.W,g.W]*120/vac[0,g.R4,g.R4]-1))
    check(max(ratios)<.0005,"short-clock asymptotic")
    return dict(vacuum_analytic_tail=tail,minimum_relative_eigenvalue=min(positive),
                short_clock_relative=max(ratios))


def certificate_checks():
    err = 0.
    for k in (1,2,4,5,12,27,43,44,64,128):
        for mu in (1.,2.,5.,100.):
            x = (k+1)**2
            b = 1+(mu**2-1)/x
            compact = st.separated(k,b)
            literal = tr.diagnostics(tr.total_zero(k,mu))/x
            err = max(err, np.max(abs(compact-literal)/(1+abs(compact))))
    check(err<5e-12,"large and small shell implementations disagree")
    for k in (1,4,27,300):
        lower, width = st.floors(k)
        close([float(f+width/2) for f in lower],st.coefficients(k),1e-12)
    # Check modular reduction against exact small sums via a separate path.
    for k in (2,4,11):
        x = (k+1)**2
        p,q = 1000000009,3
        def polynomial(b):
            M = b*x
            core = 0
            for a in range(1,k+1):
                L = 4*a*(a+1)
                u = (M-L//4+3*(M+x-1)/(L-6))
                E = -4*a*u*u/(M*(L-3))+2*(x-a*a)*(x-(a+1)**2)/(M*(2*a+1))
                A = -8*a*L*(M+x-1)**2/(M*(L-6)**2)
                if a >= 2:
                    vec = Fraction(4*a*(x-a*a),a*a-1)
                    E += vec
                    A += 4*vec
                core += (A-(1+3*q)*E)*b/x
            return core.numerator*pow(core.denominator,-1,p) % p
        a,b,c = st.modular_witness(k,q,p)[3:6]
        for u in (1,2,7):
            check((a*u*u+b*u+c)%p == polynomial(Fraction(u)), "prime field consistency")
    for k,target,p in [(1024,-1,1000000009),(524288,0,2147483647)]:
        witness = st.modular_witness(k,target,p)
        check(witness[-1] == -1,"non-square discriminant")
    cert = st.all_certificates()
    check(len(cert)==6,"all three brackets")
    for window in st.WINDOWS:
        row = st.root_record(*window)
        check(row["energy_over_x"]>0 and row["slope"]>6,"density and scale derivative")
        close(row["pressure_over_x"]/row["energy_over_x"],row["target"])
    return dict(compact_vs_literal=err, certified_intervals=len(cert)//2)



def expanding_metric_checks():
    """Compute the implied sources from exact nonlinear lapse and spatial metric,
    arbitrary tangent profiles, and the volume scale factor, independently of the
    Einstein-fluid transfer. Test both averaged equations on an expanding slice.
    """
    x, w = roots_chebyu(42)
    w = w/w.sum()
    Y = 4*x*x-1
    Y2 = 64*x*x*(1-x*x)
    u = 1.85
    alpha,H,Hp = ev.bg(u)
    psi,psip,psipp = .74,-1.4,2.35
    phi,phip = -.92,-.35
    G = psip+H*phi
    Gp = psipp+Hp*phi+H*phip
    A1 = 3*(Gp+H*G)-(8+3*(H*H-Hp))*phi
    expected = np.array([-10*psi**2-12*H*phi*G-6*G*G,
                         2*phi*A1+(8-3*Hp)*phi**2-6*psip**2-9*H*phi*G
                         +9*H**2*phi**2+3*phip*G])
    def exact(t):
        p,dp,ddp,q,dq = t*np.array([psi,psip,psipp,phi,phip])
        vol = np.exp(-3*p*Y)
        avg = lambda f: (w@(vol*f))/(w@vol)
        N = np.exp(q*Y)/avg(np.exp(q*Y))
        logNp = dq*Y-avg(N*(dq-3*dp)*Y)-avg(3*dp*Y)
        HV = H-avg(dp*Y)
        HVp = Hp-avg(ddp*Y)+3*(avg((dp*Y)**2)-avg(dp*Y)**2)
        K = -3*(H-dp*Y)/N  # a times K
        dK = -3*(Hp-ddp*Y)/N-K*(H+logNp)  # a^2 times proper background derivative
        R3 = np.exp(2*p*Y)*(6-32*p*Y-2*p*p*Y2)
        lapN_over_N = np.exp(2*p*Y)*(-8*q*Y+(q*q-p*q)*Y2)
        A = dK/N+lapN_over_N-K*K/3
        Egeom = 6*HV**2+6/(w@vol)**(2/3)-avg(R3+2*K*K/3)
        Ageom = -3*(HVp+HV*HV-H*HV)-avg(A)
        return np.array([Egeom,Ageom])/t**2
    def both(h):
        return (exact(h)+exact(-h))/2
    estimate = (4*both(.002)-both(.004))/3
    close(estimate,expected,5e-8,"expanding ADM average")
    return dict(expanding_geometry=float(max(abs(estimate-expected))))


def evolution_checks():
    scales = np.array([1.,1.001,1.05,1.2,1.5,2.,3.,4.,8.])
    u = scales[:,None]
    alpha,H,Hp = ev.bg(u)
    l,j,sig,w = ev.channels(4,0,2,8)
    _,aux = ev.branch(scales,l,j,4,sig,0,details=True)
    D,Q,U,psi,phi,G,psip,phip = [aux[t] for t in "D Q U psi phi G psip phip".split()]
    f,v = aux["f"],aux["v"]
    L,d,nu,s,D0,Q0,slip = ev.spectra(l,j,4,sig)
    df,dv = ev.evaluate(aux["curve"],scales,True)
    df -= 1j*nu*f
    dv -= 1j*nu*v
    Dp = -1j*nu*D+((2*H+1j*nu)*Hp+2*H*u**2)/(2*s)
    Up = -1j*nu*U+Hp/(2*s)
    Gp = -2*H*G-alpha*(Up+dv)
    psip2 = -2*H*psi-alpha/d*(Dp+df-3*Hp*(U+v)-3*H*(Up+dv))
    residuals = [Dp+H*(Q-2*D)-L*U, Up+(Q-D)/3-d*slip/3, df-3*psip-L*v,
                 dv+f/3+phi, psip-psip2, 3*(Gp+H*G)-(L+3*(H**2-Hp))*phi-alpha*(Q+2*f)]
    err = max(np.max(abs(z)) for z in residuals)
    check(err<5e-9,"expanding conservation or Einstein equations")
    # Independent Cauchy solver in conformal time, without rotating the carrier.
    eta = np.log((scales[1:]-1)/(scales[1:]+1))/math.sqrt(2)
    init = -18.
    ivp_error = 0.
    for spin,l,j,k,sgn in [(0,2,4,4,1),(0,6,8,4,1),(0,4,2,4,-1),
                           (2,6,8,4,1),(2,2,4,4,1),(2,4,2,4,-1)]:
        L,d,nu,s,D0,Q0,slip = ev.spectra(l,j,k,sgn)
        _,aux = ev.branch(scales,np.array([l]),np.array([j]),k,np.array([sgn]),spin,details=True)
        _,amp = g.transition(l,j,k,1.,sgn)
        if spin == 0:
            f0 = amp[g.F]
            initval = [f0, -1j*nu*(f0-3*amp[g.PSI])/L]
        else:
            h0 = 4/s/(L-nu**2)
            initval = [h0,-1j*nu*h0]
        def rhs(t,y):
            a = -1/np.tanh(t/math.sqrt(2))
            al = a**-2
            h = (a-1/a)/math.sqrt(2)
            wave = np.exp(-1j*nu*t)
            z,r = y
            if spin == 2:
                return [r,-2*h*r-L*z+4*al*wave/s]
            # Direct field derivatives supply the density source.
            xy = (-1j*(j+1)-h)*(1j*sgn*(k+1)-h)
            D = wave*(xy+(j*(j+2)+k*(k+2)-L)/2+a*a)/(2*s)
            U = wave*(-1j*nu*D0/L+h/(2*s))
            phi = -al*((D+z-3*h*(U+r))/d+wave*slip)
            return [-3*(h*phi+al*(U+r))+L*r,-z/3-phi]
        sol = solve_ivp(rhs,(init,eta[-1]),np.array(initval)*np.exp(-1j*nu*init),t_eval=eta,
                        method="DOP853",rtol=2e-12,atol=1e-13)
        check(sol.success,"conformal-time integration")
        series = np.array(ev.evaluate(aux["curve"],scales[1:]))[:,:,0]*np.exp(-1j*nu*eta)
        ivp_error = max(ivp_error,np.max(abs(series-sol.y)/(1+abs(series))))
    check(ivp_error<3e-8,"independent expanding evolution")
    raw = ev.sum_sectors(scales,4,2,8)
    # Subtract reference vacuum analytically before taking the clock width to zero.
    ref = np.zeros((3,3))
    for l in range(2,9):
        for lines in g.matter_lines(l,4,1.):
            cv = g.covariance(lines,[1e-12])[0]
            ref[0] += tr.diagnostics(g.geometry(l,cv))
        for spin in (1,2):
            for sign in (1,-1):
                ref[spin] += tr.diagnostics(tr.transitions(4,l,spin,1.,sign)[2].sum(0))
    close(raw[:,0],ref,1e-10,"expanding initial state")
    line = ev.selected_line(scales)
    close(line[0], [132/7,0.,132/7])
    check(np.min(line[:,2])>=0.,"TT strong-energy diagnostic")
    def first(h):
        z = ev.selected_line(np.array([1.,1.+h]))
        return np.array([z[1,0]/z[0,0]-1,z[1,1]/z[1,0]])/h
    close(2*first(.00001)-first(.00002),[-593/107,5/107],2e-8,"TT dust tangent")
    connected,pure,full,prob,tune = ev.cat_track(scales)
    refined = ev.cat_track(scales,terms=256)
    delta = max(np.max(abs(a-b)/(1+abs(a))) for a,b in zip((connected,pure,full),refined[:3]))
    check(delta < 1e-9 and 0<prob<.5, "cat series convergence")
    close(pure[0],st.separated(1024,1.).sum(0),1e-10,"all harmonics at rest")
    close(connected[0,1],-connected[0,0],1e-10,"one-time fit")
    check(connected[0,0] > 0 and full[0,0]<0,"restoration of mean field")
    return dict(expansion_residual=err,independent_ode=ivp_error,cat_series_change=delta)


def future_checks():
    """Direct Cauchy solutions through u=10^6 vs the exact TT endpoint transform."""
    from flint import arb, ctx
    import late
    u = np.array([1.05,1.2,1.5,2.,4.,8.,10.,100.,1e3,1e4,1e5,1e6])
    finite_error = endpoint_error = 0.
    for eq in (True,False):
        z = ev.future_sample(u,eq)
        prefix = ev.sum_sectors(u[:6],4,2,8,eq)*u[:6,None]**2
        diff = np.max(abs(z[:,:6]-prefix)/(1+abs(prefix)))
        finite_error = max(finite_error,diff)
        E,P,A = z.sum(0).T
        close(P[-1]/E[-1],-1/3,1.e-9,"future pressure ratio")
        close(A[-2]/A[-1],100.,.001,"u^4 active density")
        if eq:
            with ctx.workprec(200):
                coefficient = sum(2*(1-arb(a*a)/25)*(1-arb((a+1)**2)/25)/(2*a+1)
                                  *late.degenerate_ratio(a)**2 for a in (1,2,3))
            close(float(coefficient),float(z[2,-1,0])/25,1e-10,"all degenerate TT modes")
    check(finite_error<2e-8,"regularised future and power series disagree")
    for l,j,k,sig in [(6,8,4,1),(6,8,4,-1),(2,4,4,1),(2,4,4,-1),
                      (2,1024,1024,1),(4,2,4,1)]:
        _,h = ev.direct_future(u,np.array([l]),np.array([j]),k,np.array([sig]),2)
        nu = j+1-sig*(k+1)
        with ctx.workprec(200):
            s = arb((j+1)*(k+1)).sqrt()
            limit = late.frozen(l,s,nu)
            if nu!=0:
                omega,beta = arb(2*l*(l+2)).sqrt(),arb(2).sqrt()*nu
                imag = -2*arb.pi()/(s*(1+omega**2))*sum(
                    1/(q*arb.pi()/2).sinh() for q in (beta-omega,beta+omega))
                check(limit.imag.overlaps(imag), "residue formula for imaginary part")
            value = complex(limit)
        endpoint_error = max(endpoint_error,abs(h[-1,0]-value)/abs(value))
    check(endpoint_error<1.e-7,"Wronskian vs independent endpoint evolution")
    phase = [ev.two_bosons(np.array([1.,2.,8.]),c) for c in (-1.,0.,1.)]
    close((phase[0]+phase[2])/2,phase[1])
    close(phase[2][3,:,0]/phase[1][3,:,0],1.1)
    close(phase[0][3,:,0]/phase[1][3,:,0],.9)
    close(phase[1][:,0].sum(0),tr.diagnostics(tr.total_zero(2,1.,2)).sum(0)/18+
          sum(tr.diagnostics(g.geometry(l,g.plateau(l,2,1.)))*(2*(1-eval_chebyu(l,.5)/(l+1))/l)
              for l in (2,4))/18)
    return dict(future_overlap=finite_error,frozen_TT_relative=endpoint_error)


def ultraviolet_checks():
    """Uncontracted angular sums vs the reduced spectra and short-clock limits."""
    import ultraviolet as uv
    from flint import arb, ctx
    import late

    nmax = 30
    v,v2 = uv.vacuum_spectrum(nmax)
    r,r2 = np.zeros_like(v),np.zeros_like(v)
    for n in range(6,nmax+1):
        for l in range(n-4,1,-2):
            i = np.arange(n-1)
            j = n-2-i
            # Explicitly include both orders with half weight.
            geom = np.sum(tr.angular(i,j,l,2)/((1+i)*(1+j)))*0.5
            L = l*(l+2)
            expected = (L-3)*(n**2-l**2)*(n**2-(l+2)**2)/120
            close(geom,expected,2e-14,"pair angular trace")
            with ctx.workprec(200):
                amp = complex(late.frozen(l,arb(1),n))
            value = geom*L*abs(amp)**2/4
            r[n] += value
            if l==2:
                r2[n] += value
    close(v,r,2e-13,"vacuum frequency reduction")
    close(v2,r2,2e-13,"vacuum quadrupole")
    err = np.max(abs(r-v)/(1+abs(r)))

    for k in (2,3,4,11):
        x,x2 = uv.excess_spectrum(k,nmax)
        a,b = np.zeros_like(x),np.zeros_like(x)
        # Select lines by output harmonic and frequency, using the main solver's
        # channel generator rather than shifts of an input quantum number.
        l,j,sign,w = ev.channels(k,2,2,nmax+2*k)
        n = abs(j+1-sign*(k+1))
        valid = n <= nmax
        with ctx.workprec(200):
            for h,y,p,weight in zip(l[valid],j[valid],n[valid],w[valid]):
                s = arb(int(y+1)*(k+1)).sqrt()
                c = weight*h*(h+2)*abs(complex(late.frozen(int(h),s,int(p))))**2/4
                a[int(p)] += c
                if h==2:
                    b[int(p)] += c
        close(x,a,2e-12,"one-particle frequency reduction")
        close(x2,b,2e-12,"one-particle quadrupole")
        err = max(err,np.max(abs(x-a)/(1+abs(x))))
    with ctx.workprec(200):
        cert = late.ultraviolet_coefficients()
        coarse = late.ultraviolet_coefficients(127)
        vac = arb(cert["vacuum_tau_cubed"])
        exc = arb(cert["excess_log"])
        check(arb(coarse["vacuum_tau_cubed"]).contains(vac),"independent gap truncations")
        check(arb(".00095418126034") < vac < arb(".00095418126035"),"vacuum coefficient")
        close(uv.excess_limit(4),float(exc),1e-14,"excess coefficient")
    n = 65536
    ell = np.arange(n-4,1,-2)
    c = uv.vacuum_kernel(n,ell)
    check(np.all(c/n**2 <= 0.3/(n-ell-1.)**2),"dominating sequence")
    vac_limit = np.sum(c)*np.sqrt(np.pi)/(4*n**2)
    exc_limit = n*uv.excess_spectrum(4,n)[0][n]
    check(abs(vac_limit/float(vac)-1) < .001,"vacuum shell limit")
    check(abs(exc_limit/float(exc)-1) < 1e-8,"excited shell limit")
    tau = np.array([.125,.0625,.03125])
    t1,t2 = (uv.gaussian_table(tau,cutoff=stop) for stop in (256,384))
    close(t1,t2,2.e-13,"Gaussian cutoff")
    return dict(frequency_trace=err, vacuum_shell=vac_limit, excess_shell=exc_limit)


def lightcone_checks():
    """Control the TT redshift with exact finite rays and spatial price differences."""
    import lightcone as lc
    ue,uo = 1.25,2.
    wave = lc.wave(uo)
    be,bo = lc.transfer(ue),lc.transfer(uo)
    close(wave(lc.eta(ue))[0],be,2e-12)
    close(wave(lc.eta(uo))[0],bo,2e-12)
    close(lc.eta(uo)-lc.eta(ue),math.log(3)/math.sqrt(2))
    err = 0.
    for v in ([0,0,1],[1,1,0],[1,1,1],[2,1,4]):
        n = np.array(v)/np.linalg.norm(v)
        for eps in (-.01,.008):
            z = lc.photon(ue,uo,n,eps,wave)
            q = np.asarray(lc.AXIS)
            exact = .5*np.log((n*n)@((1+eps*bo*q)/(1+eps*be*q)))
            close(z,exact,5.e-12,"exact axisymmetric redshift")
        for q in [lc.AXIS,(-.65,-.35,1)]:
            expected = .5*(bo-be)*(np.asarray(q)@(n*n))
            slope = lc.ray_slope(ue,uo,n,q)
            err = max(err,abs(slope-expected))
    check(err < 3.e-9,"redshift slope from general null rays")
    prices = []
    for r in (.5,ap.BLIND):
        # Keep the same cross radius in units of the instantaneous a.
        def ratio(eps):
            diff = ap.berger_price(r,eps*bo)-ap.berger_price(r,eps*be)
            return -diff/(8*ap.tensor_two(r))
        def centre(eps):
            return (ratio(eps)-ratio(-eps))/(2*eps)
        prices.append((4*centre(.0005)-centre(.001))/3)
    ray = lc.ray_slope(ue,uo,[0,0,1])
    close(prices,ray,5e-9,"spatial TT prices and redshift")
    # Independent quadrature of the direction average for a unit STF matrix.
    x,w = roots_legendre(4)
    amp = (3*x*x-1)/2*math.sqrt(2/3)
    variance = .5*(w@(amp*amp))*(.5*(bo-be))**2*.1**2*672
    close(variance,lc.fluctuation(ue,uo)**2)
    phased = np.array([lc.fluctuation(ue,uo,2,2,s)**2 for s in (-1.,0.,1.)])
    close(phased/phased[1],[.9,1.,1.1])
    return dict(null_ray=err,price_redshift=max(abs(v-ray) for v in prices))


def run():
    results = {}
    for task in (fock_checks,scalar_checks,spin_checks,response_checks,geometric_checks,
                 spectral_checks,cell_checks,aperture_checks,certificate_checks,
                 expanding_metric_checks,evolution_checks,future_checks,ultraviolet_checks,lightcone_checks):
        out = task()
        results.update(out)
        print("PASS",task.__name__," ".join(f"{k}={v:.6g}" for k,v in out.items()),flush=True)
    return results


if __name__ == "__main__":
    run()
