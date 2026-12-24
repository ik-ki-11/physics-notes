"""Offline regression checks. Run enclosure.py and mass_bounds.py for fresh certificates."""
from pathlib import Path
import json
import unittest

import numpy as np
from flint import arb,ctx

import closed
import enclosure
import identities
import infinity
import isotropic
import local_check
import masses
import observation
import pair
import radial
import ruler
import optics
import optical_series
import light_bounds
import response

DATA = Path(__file__).resolve().parent/'data'


def dataset(name):
    return np.genfromtxt(DATA/(name+'.csv'),delimiter=',',names=True)


class Angular(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.m = response.Kernel(1024)
        cls.tuning = cls.m.previous_tuning()

    def test_geometry_reference(self):
        m = self.m
        self.assertEqual(sum(map(len,m.ell)),3070)
        self.assertAlmostEqual(self.tuning,.1554703345810377,12)
        a = m.sum([1,2,np.inf],3,'tuned',self.tuning)
        b = a[0]
        self.assertLess(abs(b[0].sum()),2e-12)
        self.assertAlmostEqual(b[1,0]/(4*b[0,0]),.03307029226626,12)
        self.assertAlmostEqual(b[2,0],.01176087417785695,13)
        self.assertAlmostEqual(a.sum(0)[1,0]/4,.87902766510153,12)

    def test_future_full(self):
        a = self.m.sum([1.,1e7,np.inf],3,'tuned',self.tuning).sum(0)
        self.assertAlmostEqual(a[0,0],0.,12)
        self.assertAlmostEqual(a[0,1],-13.582806075918,10)
        self.assertAlmostEqual(a[-1,0],.01176103924247087,13)
        self.assertAlmostEqual(a[-1,1]/a[-1,0],-1/3,13)
        np.testing.assert_allclose(a[1],a[2],rtol=5e-10)

    def test_energy_exchange_algebra(self):
        for spin in [0,2]:
            identities.scalar_tensor(spin)
        identities.bianchi()

    def test_phase_lines(self):
        m = response.Kernel(2)
        v = [m.sum([1.,np.inf],2,'phase',cosine=c).sum(0)[-1,0] for c in (-1.,0.,1.)]
        self.assertTrue(min(v)>0)
        self.assertAlmostEqual(v[0]+v[2],2*v[1],13)
        self.assertGreater(v[2],v[0])

    def test_independent_balls(self):
        e = enclosure.certificate(2,'single',1,roots=False)
        with ctx.workprec(256):
            self.assertTrue(arb(e['C3'])<0)
            self.assertLess(abs(float(arb(e['C2']))-.019798777348945),1e-14)
            bound = json.loads((DATA/'intervals.json').read_text())[0]
            self.assertTrue(arb(bound['C3'])<0)
            self.assertTrue(arb(bound['C3_by_sector'][2])>0)
            self.assertTrue(all(arb(x)>0 for x in bound['min_C2_scalar_tensor']))
            self.assertEqual(len(bound['roots_in_u']['active']),2)
            for target,brackets in bound['roots_in_u'].items():
                if target=='active':
                    continue
                u = [1.]+[float(arb(v)) for v in brackets]
                result = self.m.sum(u,3,'tuned',self.tuning).sum(0)[1:]
                np.testing.assert_allclose(result[:,1]/result[:,0],float(target),atol=5e-13)

    def test_global_amplitudes(self):
        caps = json.loads((DATA/'intervals.json').read_text())[0]['amplitudes']
        n = 1025.
        samples = dataset('expansion')
        s = 1/samples['u']
        Y = samples['E']/s**2
        coeff = 2*n/np.pi
        ratio = coeff*Y/(3+4*(n**2-1)*s*s+s**4)
        matched = coeff*Y[1:]/((1-s[1:]**2)*(3-s[1:]**2))
        w = samples['P'][1:]/samples['E'][1:]
        def limit(name):
            return float(arb(caps[name]))
        self.assertTrue(np.all(np.diff(ratio)>0))
        self.assertLess(ratio[-1],limit('direct_X2'))
        self.assertLess(np.max(matched),limit('matched_X2'))
        self.assertAlmostEqual(-3*samples['P'][0]*coeff/4,limit('matched_X2'),9)
        self.assertAlmostEqual(matched[s[1:]==.5].item(),limit('matched_X2_at_2'),9)
        self.assertAlmostEqual(limit('direct_X2')*limit('X_for_parity')**2,1,13)
        self.assertAlmostEqual(limit('matched_X2')*limit('X_for_matched_parity')**2,1,13)
        self.assertAlmostEqual(np.max(samples['E']),limit('max_e'),12)
        for center,key in [(0.,'dust_window_X2'),(-1.,'vacuum_window_X2')]:
            r = np.max(ratio[1:][abs(w-center)<.05+1e-10])
            self.assertAlmostEqual(r,limit(key),13)
        self.assertAlmostEqual(np.max(samples['E'])*4/(np.pi*n)**2,
                               limit('density_Lambda_X4'),16)
        self.assertAlmostEqual(np.max(abs(samples['E']+3*samples['P']))*2/(np.pi*n)**2,
                               limit('acceleration_Lambda_X4'),16)

    def test_saved_coefficients(self):
        samples = dataset('expansion')
        self.assertTrue(np.all(np.diff(samples['u'])>0))
        for c in ['E','P']:
            np.testing.assert_allclose(samples[c],sum(samples[c+j] for j in ('g','phi','r','c')),
                                       atol=3e-13,rtol=1e-13)
        self.assertGreater(np.min(samples['E'][1:]),0)


class Optics(unittest.TestCase):
    def test_null_convergence(self):
        axial = enclosure.axial_focusing()
        self.assertEqual(axial,json.loads((DATA/'focusing.json').read_text()))
        for row in axial['zeros']:
            u=float(arb(row['u']))
            f,p,q,d=optics.focus_limit(u)[0]
            self.assertAlmostEqual(p/f,0.,12)
            self.assertAlmostEqual(q/f,float(arb(row['focusing_over_dust'])),12)
            self.assertAlmostEqual(f+p,q+d,14)
        for mu in [.1,1.,1.6]:
            v=optics.focus([1.25,2.,4.,8.],.04,mu=mu)
            self.assertLess(max(abs(v[:,-1])),3e-12)
            self.assertTrue(all(v[:,3]>0))

    def test_curvature_refit_two_epochs(self):
        # Optimise directly over FLRW curvature using the matter-side Ricci
        # increments. This check uses neither the geometric gap nor its minimax formula.
        from scipy.optimize import linprog
        report=json.loads((DATA/'focusing.json').read_text())
        u=np.array([float(arb(item['u'])) for item in report['zeros']])
        f,p,q,unused=optics.focus_limit(u).T
        intercept=(f+p)/q-1
        slope=-2/(3*u**2*q)
        constraints=np.column_stack((np.r_[slope,-slope],-np.ones(4)))
        result=linprog([0,1],A_ub=constraints,b_ub=np.r_[-intercept,intercept],
                       bounds=[(None,None),(0,None)],method='highs')
        self.assertTrue(result.success)
        fit=report['curvature_fit']
        self.assertAlmostEqual(result.x[0],float(arb(fit['gamma'])),12)
        self.assertAlmostEqual(result.fun,float(arb(fit['min_max_relative_error'])),11)
        np.testing.assert_allclose(intercept+slope*result.x[0],[result.fun,-result.fun],
                                   atol=2e-11,rtol=0.)
        sample=dataset('curvature_fit')
        self.assertLess(max(abs(sample['error1']+sample['error2'])),1.e-6)
        self.assertLess(max(abs(sample['pressure_error'])),2.e-7)
        distance=sample['error1']-result.fun
        self.assertTrue(all(distance>0))
        self.assertLess(max(abs(distance[:-1]/distance[1:]-2)),.04)
        self.assertLess(abs(2*sample['error1'][-1]-sample['error1'][-2]-result.fun),1.e-5)

    def test_geodesic_bundles(self):
        cone=optics.LightCone(.04)
        round_cone=optics.LightCone(.04,False)
        x=np.linspace(0.,1.,5)
        for z in (.3,.6,.7):
            da,ue,zz=cone.distance(x,z=z)
            np.testing.assert_allclose(zz,z+1,rtol=0,atol=2e-14)
            direct=np.array([cone.bundle(t,u,step=.0006) for t,u in zip(x,ue)])
            np.testing.assert_allclose(direct,da,rtol=0.,atol=5e-11)
            np.testing.assert_allclose(round_cone.distance(x,z=z)[0],
                                       round_cone.round_at(2/(1+z)),atol=2e-14,rtol=0.)
        self.assertLess(max(abs(dataset('bundles')['error'])),5.e-11)

    def test_distance_series(self):
        proof=light_bounds.certify()
        self.assertEqual(proof,json.loads((DATA/'light_bounds.json').read_text()))
        for row in proof[:5]:
            z=float(arb(row['z']))
            analytic=[float(arb(row[j])) for j in ('Cmatch','Csky','gap','rms1')]
            for nq,order in [(24,3),(64,7)]:
                result=optical_series.Optics2(z=z,nq=nq).average(order)
                np.testing.assert_allclose(result,analytic,atol=3e-14,rtol=0)
        self.assertGreater(float(arb(proof[-1]['rms1'])),.03376)
        small=optical_series.Optics2(z=1.e-5).average()
        self.assertAlmostEqual(small[2]/small[3]**2,1.,delta=1.e-5)

    def test_finite_distance_limit(self):
        expected=optical_series.Optics2().average()
        errors=[]
        for eps in [.04,.02,.01,.005]:
            v=optics.compare_distance(eps)
            errors.append(abs(v[3:7]-expected))
        r=np.array(errors)
        np.testing.assert_allclose(r[1:]/r[:-1],.5,atol=.015)
        v1=optics.compare_distance(.04,nq=28,sky=22)
        v2=optics.compare_distance(.04,nq=68,sky=66)
        np.testing.assert_allclose(v1,v2,atol=1.e-11,rtol=0.)


class Rulers(unittest.TestCase):
    def test_price_jacobian(self):
        r = np.geomspace(.1,1.25,40)
        jac = ruler.round_response(r)
        self.assertTrue(np.all(jac>0))
        self.assertTrue(np.all(np.diff(jac[:,1]/jac[:,0])<0))
        for j,(du,db) in enumerate([(1.,0.),(0.,1.)]):
            def logs(t):
                return np.log(ruler.price(r,np.exp(t*du),t*db))
            h = 3e-5
            fd = (logs(-2*h)-8*logs(-h)+8*logs(h)-logs(2*h))/(12*h)
            np.testing.assert_allclose(fd,jac[:,j],atol=2e-9,rtol=0)
        self.assertLess(np.linalg.det(jac[[0,-1]]),0.)

    def test_prices_to_redshift(self):
        obs,ray = ruler.photon_check(2,.04)
        np.testing.assert_allclose(obs[:,4:6],obs[:,:2],rtol=0.,atol=2e-10)
        self.assertLess(max(obs[:,6]),1e-11)
        self.assertGreater(obs[1,8],7*obs[0,8])
        np.testing.assert_allclose(ray[:,1],ray[:,2],rtol=0.,atol=3e-10)
        self.assertLess(max(abs(ray[:,3])),1e-12)
        saved = dataset('light')
        self.assertLess(max(abs(saved['redshift_factor']-saved['from_rulers'])),1.e-10)
        # Repeat with the fibre stretched rather than contracted.
        r,b = .8,.025
        self.assertAlmostEqual(ruler.shoot(r,b),ruler.edge(r,b),11)


class Nonlinear(unittest.TestCase):
    def test_static_constraint_and_field(self):
        for mu in [.1,1.,1.6]:
            n = np.sqrt(8+mu**2)
            for axial in [True,False]:
                q,R = closed.static(n,.04,axial,mu)
                h,p,z = closed.observables(q,n,.04,axial,R,mu)
                self.assertLess(max(abs(h),abs(p),abs(z),max(abs(closed.flow(q,n,.04,axial,mu)))),
                                3e-13)

    def test_quadratic_limit(self):
        for mu in [.1,1.,1.6]:
            errors = []
            for eps in [.02,.01,.005]:
                vals,q,ax,iso = closed.compare(2,eps,[1.25,2.,4.,8.],mu=mu)
                errors.append(np.max(abs(vals-q)))
                self.assertLess(max(ax.constraint,iso.constraint),3e-12)
            np.testing.assert_allclose(np.array(errors[1:])/errors[:-1],.5,atol=.012)

    def test_uniform_part(self):
        u = np.array([1.1,2.,4.])
        eps = .001
        ax = closed.solve_branch(2,eps,u,False)
        f1,p1,f2,p2 = (isotropic.uniform(3,u)[:,:4]/u[:,None]**2).T
        e0 = .5*(1-u**-2)**2
        p0 = -.5+u**-2/3+u**-4/6
        np.testing.assert_allclose((ax.hubble2-e0-eps*f1)/eps**2,f2,atol=2e-7)
        np.testing.assert_allclose((ax.pressure-p0-eps*p1)/eps**2,p2,atol=2e-7)

    def test_late_order_of_limits(self):
        a,wa = infinity.coefficients(.002)
        b,wb = infinity.coefficients(.001)
        c,_ = infinity.coefficients(.001,cutoff=1e-6)
        self.assertLess(max(wa,wb),3e-11)
        np.testing.assert_allclose(b,c,atol=2e-9)
        projection = 2*b-a
        h,t,r,dr = response.tensor_coeff(3,[2])
        geom = 2*h.sum()**2
        expected = (4/9)*np.array([geom,2*r.sum(),-16*dr.sum()/3])
        np.testing.assert_allclose(projection,expected,atol=3e-9,rtol=5e-6)

    def test_phase_branches(self):
        us = [1.25,2.]
        m,v,z,x,y = pair.phase_comparison(.003,us,np.arccos(-1/3))
        self.assertLess(abs(x),1.e-25)
        self.assertAlmostEqual(y,.5,13)
        self.assertLess(np.max(abs(m)),3e-9)
        np.testing.assert_allclose(v[:,0]/z[:,0],.5,atol=.0006)
        q = pair.AxialPair(.003,1).at(us)
        direct = closed.solve_branch(2,.003,us)
        np.testing.assert_allclose(q[:,0],direct.hubble2,rtol=1.e-10,atol=1.e-12)

    def test_independent_mass_moments(self):
        rows = json.loads((DATA/'mass_bounds.json').read_text())
        for row in rows:
            mu = float(arb(row['mass']))
            expected = [float(arb(row[c])) for c in ('field','geometry','direct')]
            m = masses.Mass(mu).solve(45.,rtol=4e-13)
            f,p,g,d = m.asymptotic(40.)
            np.testing.assert_allclose([f,g,d],expected,rtol=3e-7,atol=1e-14)
            self.assertAlmostEqual(p/f,float(arb(row['field_w'])),6)
        bracket = json.loads((DATA/'sign_change.json').read_text())
        self.assertEqual(len(bracket),2)
        for row,mu,sign in zip(bracket,(1.509732,1.509734),(-1,1)):
            self.assertAlmostEqual(float(arb(row['mass'])),mu,12)
            ball = arb(row['field'])
            self.assertTrue(sign*ball>0)
            val = masses.Mass(mu).solve(40.,rtol=2e-13).asymptotic(34.)[0]
            self.assertGreater(sign*val,0.)
            self.assertAlmostEqual(val,float(ball),delta=4e-15)

    def test_null_geodesic_average(self):
        d,m,v = observation.prediction()
        self.assertAlmostEqual(m,1.5*v,14)
        for h in [.1,.01,.001]:
            a,b,c = observation.sky(h*d,0.)
            self.assertAlmostEqual(c,1.,13)
            self.assertLess(abs(a/h**2-m),3e-5*h)
            self.assertLess(abs(b/h**2-v),3e-5*h)


class Local(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sol = radial.Radial(2).solve(9.)

    def test_even_harmonics_and_quadrature(self):
        for k in [2,4]:
            sol = radial.Radial(k)
            np.testing.assert_allclose(sol.inv@sol.U,np.eye(2*k+1),atol=2e-10)
            np.testing.assert_allclose(sol.r2[:,None]*sol.XX-3*sol.x[:,None]*sol.X,
                                       -sol.U*sol.ll,atol=2e-8)
            np.testing.assert_allclose((sol.inv@(sol.W**2))[:k+1],1.,atol=3e-13)

    def test_local_constraints(self):
        t = local_check.trial(self.sol,[5.e-4,2.5e-4,1.25e-4])
        orders = np.log2(t[:-1]/t[1:])
        np.testing.assert_allclose(orders,3.,atol=.025)

    def test_charges(self):
        samples = np.array([self.sol.charges(u) for u in [1.01,1.25,2.,4.,8.]])
        self.assertLess(np.ptp(samples[:,1]),2e-9)
        np.testing.assert_allclose(samples[:,0],-4,atol=1.e-9,rtol=0)
        self.assertLess(np.max(abs(samples[:,2:])),2e-9)

    def test_global_against_local(self):
        us = np.array([1.01,1.25,2.,4.,8.])
        pred = (response.Kernel(2).lines(np.r_[1.,us])[0][:,1:].sum((0,2))/6+
                4*isotropic.uniform(3,us)[:,2:4])/us[:,None]**2
        q = np.array([self.sol.fixed_volume(u) for u in us])
        np.testing.assert_allclose(pred,q,atol=2e-10,rtol=0.)
        data = dataset('radial')
        for c in ['F2','P2']:
            np.testing.assert_allclose(data[c],data['integrated_'+c],atol=1e-9,rtol=0.)


if __name__=='__main__':
    unittest.main(verbosity=2)
