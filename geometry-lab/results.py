"""Recompute the public data tables. All models are synthetic and deterministic."""
from pathlib import Path
import csv
import json
import math
import numpy as np
import gravity as g
import metric as m
import stationary as st
import transverse as tr
import evolution as ev
import aperture as ap

HERE = Path(__file__).resolve().parent
OUT = HERE/"data"


def save(name, columns, rows):
    with (OUT/(name+".csv")).open("w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(columns.split() if isinstance(columns,str) else columns)
        for row in rows:
            writer.writerow([f"{v:.14g}" if isinstance(v,(float,np.floating)) else v for v in row])


def static_data():
    t = np.unique(np.r_[np.geomspace(.005,100,139),.01,.02,.05,.1,.25,.5,1.,2.,5.,10.,60.])
    raw, tail = g.components(2,4,100,t)
    cov = raw.sum(0)
    rms = np.sqrt(np.diagonal(cov[:,0],axis1=-2,axis2=-1))
    geo = g.geometry(2,cov)
    angles = []
    for c in (1.,0.,.5):
        sc,_ = g.components(2,4,100,t,c)
        angles.append(np.sqrt(sc.sum(0)[:,0,g.R3,g.R3]))
    cols = ["tau"]+["rms_"+n for n in g.NAMES]
    cols += "C T B R3_parallel R3_perpendicular R3_60 R3_var_number R3_var_stim R3_var_vac".split()
    save("clock",cols,np.column_stack([t,rms,geo,*angles,raw[:,:,0,g.R3,g.R3].T]))
    rows = []
    for mu in (1.,2.,10.,100.):
        for ell in range(2,9):
            z = g.plateau(ell,4,mu)
            ss = g.geometry(ell,z)
            vv,tt = [tr.zero(ell,4,mu,s) for s in (1,2)]
            vals = tr.diagnostics(ss+vv+tt)
            rows.append([mu,ell,*np.sqrt(z[0].diagonal())[[g.R3,g.R4,g.W]],ss[0],vv[1],tt[0],*vals])
    save("plateau","mu ell rms_R3 rms_R4 rms_W C_S T_V C_TT E P A",rows)
    ks = sorted(set(list(range(1,71))+[128,256,512,555,556,1024,2048,524288]+
                    list(np.rint(np.geomspace(70,524288,74)).astype(int))))
    rows = []
    for k in ks:
        z = st.separated(int(k),1.)
        rows.append([k,*z[:,0],*z.sum(0)])
    save("shell","k E_S_x E_V_x E_TT_x E_x P_x A_x",rows)
    t = np.linspace(0.,70.,281)
    om = math.sqrt(2/3)
    save("retarded","eta resonant near off envelope",
         np.column_stack([t,*[abs(g.retarded(t,v*om,om)) for v in (1,1.1,1.5)],t/(2*om)]))
    root_rows = [st.root_record(*window) for window in st.WINDOWS]
    save("roots",list(root_rows[0]),[r.values() for r in root_rows])
    save("brackets","k target b E_lower E_upper residual_lower residual_upper",st.all_certificates())
    cert = [st.modular_witness(1024,-1,1000000009),st.modular_witness(524288,0,2147483647)]
    save("nonresonance","k target prime quadratic linear constant discriminant legendre",cert)
    cases = []
    for idx,record in enumerate(root_rows):
        k,b = record["k"],record["b"]
        for r in [0.,.1,.3,1.,3.,10.]:
            E,P,A = st.separated(k,b,blur=r/(k+1)).sum(0)
            cases.append([idx+1,k,record["target"],r,E,P,A,P/E])
    save("smoothing","case k target blur_times_kplus1 E_x P_x A_x w",cases)
    return dict(tail_at_min_tau=tail,mu_sound_4_to_6=g.sound_mass(4,6,2))


def dynamical_data():
    scales = np.unique(np.r_[np.geomspace(1.,8.,173),1.01,1.05,1.2,1.5,2.,3.,4.,8.])
    tuned,single,full,p,b = ev.cat_track(scales)
    near = ev.sum_sectors(scales,556,2,1112,True).sum(0)/557**2
    chosen = ev.selected_line(scales)
    all4 = ev.sum_sectors(scales,4,2,8).sum(0)
    cols = ["u"]+[label+"_"+field for label in ("tuned","single","restored","near","line","excess")
                  for field in ("E","P","A")]
    save("expansion",cols,np.column_stack([scales,tuned,single,full,near,chosen,all4]))
    # The single TT line exchanges energy with its source. Its comoving
    # dust energy is not conserved even when the pressure is initially zero.
    u2 = int(np.where(scales==2.)[0][0])
    return dict(cat_probability=float(p),two_N_p_one_minus_p=float(b),
                tuned_density_ratio_at_two=float(tuned[u2,0]/tuned[0,0]),
                tuned_w_at_two=float(tuned[u2,1]/tuned[u2,0]),
                tt_dust_energy_ratio_at_two=float(8*chosen[u2,0]/chosen[0,0]))


def metric_data():
    x = np.linspace(0,math.pi/2,141)
    save("cap","angle D4 D8 D16 Dcap",
         np.column_stack([x,*[m.cap_ratio(x,n) for n in (4,8,16,None)]]))
    r = np.geomspace(.002,1.45,101)
    save("cells","K r side4 side3 joint4 joint3 defect4 defect3 K_est",
         np.vstack([np.column_stack([np.full_like(r,K),r,m.cells(K,r)]) for K in (1.,0.,-1.)]))
    rows = []
    for eps in (-.02,0.,.02):
        for r in .48/2**np.arange(7):
            exact, inferred, rays = m.reconstruct(eps,r)
            rows.append([eps,r,exact,inferred,abs(exact-inferred),*rays[:,0],*rays[:,1],
                         *rays[:,2],max(rays[:,3])])
    save("rays","eps r R3 R3_est abs_error K12 K23 K31 est12 est23 est31 s12 s23 s31 residual",rows)
    return dict(cut_direct_sum_gap=float(m.flux_gap(2/3)))


def aperture_data():
    radii = np.unique(np.r_[np.linspace(0,np.pi/2,201),.25,.5,.75,1.,1.25,1.5,ap.BLIND])
    degrees = (2,4,6,8)
    T = np.array([ap.transfer(l,radii) for l in degrees])
    var = np.array([g.plateau(l,4,100.)[0,g.R3,g.R3] for l in degrees])
    C = var/(8*(np.array(degrees)*(np.array(degrees)+2)-3))
    measured = C@(T*T)
    # First-order upper bounds for an additive pair-distance error. Avoid
    # the small-cell divergence and division by the certified transfer zero.
    noise = []
    for r in [.25,.5,.75,1.,1.25,1.5]:
        ds = 2*math.cos(r)/math.sqrt(1+math.cos(r)**2)
        raw = 12*(1+ds/2)/(m.edge(1.,r,4)-r*ds)
        noise.append((r,raw,raw/abs(ap.transfer(4,r))))
    save("noise","r raw_bound corrected_l4_bound",noise)
    save("aperture","r T2 T4 T6 T8 rms2 rms4 rms6 rms8 C_apparent C_fraction",
         np.column_stack([radii,T.T,np.abs(T.T)*np.sqrt(var),measured,measured/sum(C)]))
    rows = []
    for ell in degrees:
        for r in [.5,1.,ap.BLIND]:
            t = float(ap.transfer(ell,r))
            b = ap.shooting_transfer(ell,r)
            rows.append((ell,r,t,b,abs(b-t)))
    save("polar","ell r analytic shooting abs_error",rows)
    tensor = []
    for r in (.25,.5,1.,ap.BLIND,1.5):
        t = ap.tensor_two(r)
        shot = ap.berger_transfer(r)
        tensor.append((r,t,shot,abs(t-shot)))
    save("berger","r tensor_transfer shooting abs_error",tensor)
    return {"degree_four_blind_radius":ap.BLIND,
            "max_polar_transfer_error":max(q[-1] for q in rows)}


def phase_data():
    radii = np.array([1.,1.2,1.5,2.,4.,8.])
    rows = []
    for cosine in (-1.,-.5,0.,.5,1.):
        z = ev.two_bosons(radii,cosine)
        for t,u in enumerate(radii):
            rows.append((cosine,u,*z[:,t,0],*z[:,t].sum(0)))
    save("phase","cos_theta u S2_E S4_E V3_E TT2_E total_E total_P total_A",rows)


def future_data():
    u = np.unique(np.r_[np.geomspace(4.,1e6,150),1.2,2.,4.,8.,16.,32.,100.,1e3,1e4,1e5,1e6])
    eq = ev.future_sample(u).sum(0)/25
    exc = ev.future_sample(u,False).sum(0)
    raw, _ = ev.direct_future(u,np.array([6]),np.array([8]),4,np.array([1]),2)
    line = raw[:,0]*23760/7
    cols = ["u"]+[label+"_"+name for label in ("equal4","excess","line")
                  for name in ("u2E","u2P","u2A")]
    save("future",cols,np.column_stack([u,eq,exc,line]))


def short_clock_data():
    import ultraviolet as uv
    widths = np.geomspace(1/256,1.,161)
    rows = uv.gaussian_table(widths)
    save("short_clock","tau vacuum excess vacuum_TT2 excess_TT2 tau3_vacuum",rows)


def redshift_data():
    import lightcone as lc
    rows = []
    for e,o in [(1.1,1.5),(1.25,2.),(1.5,3.),(2.,4.),(4.,8.)]:
        be,bo = lc.transfer(e),lc.transfer(o)
        ray = lc.ray_slope(e,o,[0,0,1])
        phases = [lc.fluctuation(e,o,2,2,p) for p in (-1.,0.,1.)]
        rows.append((e,o,lc.eta(o)-lc.eta(e),be,bo,(bo-be)/2,ray,
                     lc.fluctuation(e,o),lc.fluctuation(e,o,1024,3),*phases))
    save("redshift","u_emit u_obs chi b_emit b_obs analytic_axis ray_axis rms_k4 "
         "rms_cat rms_k2_pi rms_k2_mix rms_k2_zero",rows)


def main():
    OUT.mkdir(exist_ok=True)
    phase_data()
    redshift_data()
    future_data()
    short_clock_data()
    records = {**metric_data(),**aperture_data(),**static_data(),**dynamical_data()}
    (OUT/"summary.json").write_text(json.dumps(records,indent=2,sort_keys=True)+"\n",encoding="utf-8")
    print(json.dumps(records,indent=2))


if __name__ == "__main__":
    main()
