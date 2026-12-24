"""Reproduce all tabulated double-precision computations, independent of Arb.

python experiment.py writes only data inside this directory. No external data
are needed. All lengths are dimensionless, with R=1.
"""
import csv
import json
from pathlib import Path

import numpy as np

import response
import isotropic
import closed
import masses
import radial
import ruler
import optics
import optical_series
import local_check
import observation
import pair
import infinity

HERE = Path(__file__).resolve().parent
OUT = HERE/'data'
SAMPLES = [1.01,1.25,2.,4.,8.]
MASS = [.1,.5,1.,1.05,1.2,1.6]


def save(name,header,rows):
    with (OUT/(name+'.csv')).open('w',newline='',encoding='utf-8') as handle:
        writer = csv.writer(handle,lineterminator='\n')
        writer.writerow(header.split())
        for row in rows:
            writer.writerow([f'{v:.16g}' if isinstance(v,(np.floating,float)) else v for v in row])


def sums():
    model = response.Kernel(1024)
    mix = model.previous_tuning()
    roots = [1.21339792310053,1.220262248943728,1.227580020821604,
             1.572722776647408,1.628251313994748,1.697175115747109,
             31.28731435732016,36.34858657697807,42.24095910505566]
    us = np.unique(np.r_[np.geomspace(1.,512.,721),np.linspace(1.,2.,201),
                         SAMPLES,roots,[1.1,1.2,1.5,3.,10.,16.,20.,30.,32.,40.,50.,64.,100.,128.,256.]])
    us = np.unique(np.array([float(f"{u:.14g}") for u in us]))
    out = []
    for part in np.array_split(us,30):
        # Always include the static value for the compensating entropy.
        ps = np.r_[1.,part]
        r = model.sum(ps,3,'tuned',mix)[:,1:,:]/part[None,:,None]**2
        e = r.sum(0)
        restore = model.sum(ps,3,'restored').sum(0)[1:]/part[:,None]**2
        if part[0]==1:
            e[0,0] = restore[0,0] = 0.
        out.extend(np.column_stack([part,e,*r,restore]))
    save('expansion','u E P Eg Pg Ephi Pphi Er Pr Ec Pc Erestored Prestored',out)
    compare = []
    for k,N,case,cos in [(2,1,'single',0),(4,1,'single',0),(1024,3,'tuned',0)]+[
            (2,2,'phase',cos) for cos in [-1,0,1]]:
        m = response.Kernel(k)
        n = m.n
        w = [response.weights(k,m.ell[j],j,N,case,mix,cos) for j in range(3)]
        coeff = m.coeff
        c3s = -(16*coeff[0][-1].sum(0)+8*coeff[0][2].sum(0))/n
        c3t = -16*coeff[2][-1].sum(0)/n
        q = m.sum([1.,2.,np.inf],N,case,mix,cos)
        g,field = q[:2,-1,0]
        val = q[:,1].sum(0)/4
        compare.append([k,N,case,cos,*val,val[1]/val[0],g,field,g+field,w[0]@c3s,w[2]@c3t])
    save('coefficients','k N case cosine E_at_2 P_at_2 w_at_2 C2g C2phi C2 C3s C3t',compare)
    return dict(mix=mix,probability=(1-np.sqrt(1-2*mix/3))/2,lines=sum(map(len,model.ell)))


def nonlinear():
    us = np.array([1.25,2.,4.,8.])
    rows = []
    for mu in MASS:
        for eps in [.04,.02,.01,.005,.0025]:
            num,pred,ax,iso = closed.compare(2,eps,us,mu=mu)
            for u,r,q in zip(us,num,pred):
                rows.append([mu,eps,u,*r,*q,r[0]/q[0]-1,ax.constraint,iso.constraint,
                             (ax.radiation-iso.radiation)/eps**2])
    save('nonlinear','mu eps u F P F2 P2 rel_error constraint_axial constraint_iso delta_rad',rows)
    rows = []
    for mu in MASS:
        m = masses.Mass(mu).solve(end=46.)
        for u in np.unique(np.r_[np.geomspace(1.001,1.e5,401),us,10.,100.,1000.,1e4]):
            t = np.log(u)
            E,P = m.total(t)
            f,g,r,d = m.at(t)
            rows.append([mu,u,E,P,P/E,u**(-2*m.p)*f[0],g[0]/u**2,r[0]/u**4,
                         u**(-2*m.p)*d[0]])
    save('mass_curves','mu u F P w field geometry compensation direct',rows)
    rows = []
    for mu in [1.2,1.6]:
        m = masses.Mass(mu).solve(end=46.)
        for turn in np.linspace(0,1,241):
            t = 40+turn*np.pi/m.freq
            rows.append([mu,turn,*m.at(t)[0]])
    save('cycles','mu cycle scaled_field scaled_pressure',rows)
    rows = []
    for theta in [0.,np.pi/2,np.arccos(-1/3),np.pi]:
        y,z,base,mean,var = pair.phase_comparison(.003,us,theta)
        for u,m,v,b in zip(us,y,z,base):
            rows.append([theta,u,m[0]/b[0],v[0]/b[0],mean,var])
    save('phase','theta u mean_numeric additional_numeric mean_limit additional_limit',rows)
    rows = []
    for eps in [.5,.4,.25,.1,.04,.02,.01,.005,.0025,.001]:
        q,w = infinity.coefficients(eps)
        rows.append([eps,q[0],q[1],q[0]+q[1],q[2],w])
    save("nonlinear_future","eps geometry field C2 C3 norm_defect",rows)
    return dict(zip(['delta_B','mean_Z','variance_Z'],observation.prediction()))


def lightcone():
    from scipy.optimize import brentq
    u = np.r_[1.25,2.,4.,8.]
    rows,finite,bundles = [],[],[]
    for eps in (.04,.02,.01,.005,.0025):
        f = optics.focus(u,eps)
        rows.extend([[eps,a,*v] for a,v in zip(u,f)])
        for z in (.3,.6,.7):
            v = optics.compare_distance(eps,z)
            finite.append([eps,z,*v])
    save('focus','eps u F P ricci deficit residual',rows)
    save('curvature_fit','eps u1 u2 gamma1 gamma2 gamma_best error1 error2 pressure_error identity_error',
         [optics.fit_curvature(e) for e in (.04,.02,.01,.005)])
    save('cones','eps z Dref Dmatch Dsky Cmatch Csky gap rms1 redshift_error',finite)
    cone = optics.LightCone(.04)
    for z in (.3,.6,.7):
        xi = np.linspace(0.,1.,5)
        d,u,_ = cone.distance(xi,z=z)
        for t,v,y in zip(xi,u,d):
            check = cone.bundle(t,v)
            bundles.append([z,t,v,y,check,check-y])
    save('bundles','z cosine emission_u angular_distance shooting error',bundles)
    def residual(z,nq):
        return optical_series.Optics2(z=z,nq=nq).average()[2]
    roots = [brentq(lambda z:residual(z,nq),.6,.7,xtol=1.e-14) for nq in (24,48,80)]
    coords = np.unique(np.r_[np.arange(1,71)/100.,roots[1]])
    values = [[z,*optical_series.Optics2(z=z).average()] for z in coords]
    save('optics','z Cmatch Csky gap rms1',values)
    return dict(zero=roots,largest_beam_error=float(max(abs(r[-1]) for r in bundles)),
                observer_u=2.,k=2,mu=1.,shooting_eps=.04)


def geometry():
    observations,rays = [],[]
    for eps in (.04,.02,.01,.005):
        obs,ray = ruler.photon_check(2,eps)
        observations.extend([[eps,*row] for row in obs])
        rays.extend([[eps,*row] for row in ray])
    save('ruler','eps u b Hshort Hlong fitted_u fitted_b price_error noise_logu noise_b',
         observations)
    save('light','eps cosine redshift_factor from_rulers null_residual',rays)
    return {"arms":[.8,1.45],"log_noise":1e-6,
            "max_price_discrepancy":float(max(r[7] for r in observations)),
            "max_redshift_discrepancy":float(max(abs(r[2]-r[3]) for r in rays))}


def local():
    rows,fields,resids,profiles = [],[],[],[]
    reports = {}
    for k in [2,4]:
        sol = radial.Radial(k).solve()
        n = k+1
        targets = np.array(SAMPLES)
        angular = response.Kernel(k).lines(np.r_[1.,targets])[0][:,1:].sum((0,2))/6
        uniform = isotropic.uniform(n,targets)[:,2:4]*(2*n/3)**2
        predicted = (angular+uniform)/targets[:,None]**2
        charges = []
        for u,pred in zip(targets,predicted):
            q = sol.fixed_volume(u)
            ch = sol.charges(u)
            charges.append(ch)
            rows.append([k,u,*q,*pred,*ch])
            g = sol.coefficients(u)
            for field in ['psi','phi','p','q','R','V','f','v']:
                start = int(field in ['psi','phi','f','v'])
                for j,t in enumerate(g[field]):
                    fields.append([k,u,field,2*(j+start),t.real,t.imag])
            for h in ['c','d','cp','dp']:
                fields.append([k,u,h,0,g[h],0.])
            if k==2 and u in [1.25,2.,4.]:
                chi = np.linspace(0,np.pi,201)
                o = sol.fields(u,np.cos(chi))
                profiles.extend(np.column_stack([u+0*chi,chi,o['W'],o['psi'],o['p'],o['q'],
                                                 o['dr1'],o['dr2'],o['v1'],o['v2']]))
        amp = np.array([1e-3,5e-4,2.5e-4,1.25e-4,6.25e-5])/(k/2)**3
        errs = local_check.trial(sol,amp)
        for z,vec in zip(amp,errs):
            resids.append([k,z,*vec])
        reports[k] = dict(delta=sol.delta,delta2=sol.delta2,past_d=sol.past_d,
                          defect=float(max(abs(np.array(charges)[:,1]-charges[0][1]))),
                          largest_Wronskian_error=float(np.max(abs(np.array(charges)[:,2:]))))
    save('radial','k u F2 P2 integrated_F2 integrated_P2 rad1 rad2 norm1 norm2',rows)
    save('harmonics','k u variable ell real imag',fields)
    save('profiles','u chi W psi p q density_1 density_2 velocity_1 velocity_2',profiles)
    save('residuals','k zeta hamiltonian momentum trace tracefree kg entropy euler',resids)
    return reports


if __name__=='__main__':
    OUT.mkdir(exist_ok=True)
    summary = {'angular':sums(),'redshift':nonlinear(),'local':local(),'ruler':geometry(),
               'lightcone':lightcone()}
    text = json.dumps(summary,indent=2,allow_nan=False)+'\n'
    (OUT/'summary.json').write_text(text,encoding='utf-8')
    print(text)
