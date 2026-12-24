"""Offline table and invariant checks. With --external, also run official likelihood code.

Even the full suite does not establish the physical validity of a transport
approximation. Do not replace error analysis by passing these regression tests.
"""
import argparse
import json
import numpy as np
from scipy.special import spherical_jn,ndtr
from scipy.integrate import simpson
from scipy.stats import chi2

from common import read,load,OUT,WD
from inverse import invert,observe
from past import coeff,log_amplitude_ratio,log_bound,thermal
from hot import action


def same(a,b,atol=1e-11,rtol=1.e-10):
    np.testing.assert_allclose(a,b,atol=atol,rtol=rtol)


def pick(t,/,**values):
    mask=np.ones(len(t),bool)
    for key,val in values.items():
        mask&=t[key]==val
    rows=t[mask]
    if len(rows)!=1:
        raise AssertionError((values,len(rows)))
    return rows[0]


def finite_tables():
    def reject_token(s):
        raise ValueError(s)
    count=0
    for p in sorted(OUT.glob('*.csv')):
        x=read(p.stem)
        assert len(x)
        for field in x.dtype.names:
            if x.dtype[field].kind in 'if':
                assert np.isfinite(x[field]).all(),(p.name,field)
        count+=1
    for p in sorted(OUT.glob('*.json')):
        json.loads(p.read_text(encoding='utf-8'),parse_constant=reject_token)
        count+=1
    print('Finite tables and structured results:',count)


def geometry():
    x=read('octahedron')
    edges=read('edges')
    for u in x:
        g=edges[(edges['kappa']==u['kappa'])&(edges['r']==u['r'])]
        assert len(g)==12
        same(g['length'].sum(),u['price'])
        same(u['R_est'],72*(1.-u['relative'])/u['r']**2,atol=3.e-8)
        assert u['eig_margin']>0 and u['radius_ratio']<1 and u['length_error']<1.e-12
    for k in (-.36,.36):
        a=x[x['kappa']==k]
        b=abs(a['omega_est']-a['omega_exact'])
        same(b[-4:-1]/b[-3:],4.,atol=.01)
    a=read('rulers')
    assert max(a['rate_error'])<1e-12 and min(a['cross_ratio'])<1.
    assert max(abs(a['omega_extrap']-a['omega_exact']))<1e-6
    z=read('two_modes')
    t=2*z['rq']
    window=np.ones_like(t)
    pos=t>0
    window[pos]=3*spherical_jn(1,t[pos])/t[pos]
    g=np.hypot(np.cos(2*z['qz']),np.sin(2*z['qz'])*np.cos(z['phase']/2))*abs(window)
    f=z['m_q']**2/(1+z['m_q']**2)
    same(z['mean_density'],1.);same(z['mean_null'],1.)
    same(z['sd_null'],g);same(z['sd_density'],g*f);same(z['covariance'],g*g*f)
    assert max(read('beam_shots')['abs_error'])<2.e-9
    same(load('beam_checks')['DA_slope'],-1/12)
    b=read('local_signals')
    assert max(b['R3_sd_m2'][b['m_q']==0])==0
    same(b['DA_rel_sd'],b['Rkk_sd_m2']/768,atol=1.e-80)
    print('Local geometry, projected operators and light: OK')


def early():
    q=thermal()
    assert 28.8<q['T_upper']<28.9 and q['recombination_ratio']>1.e8
    for v in read('scattering'):
        k,m=v['k'],v['mu']
        y,z=coeff(m,k)
        same(np.log(abs(y/z)),log_amplitude_ratio(m,k))
        assert v['err_plus']<2.e-9 and v['err_minus']<2.e-9
        assert abs(v['ratio'])<=v['bound']<=1.00000001*np.exp(log_bound(m))
        same(v['ratio'],v['D2']/v['D1'])
    z=pick(read('scattering'),k=2,mu=1.6)
    same(z['D2'],1.953788415e-8,atol=5e-15)
    x=read('hot_kernel')
    same(x['I_exact'],action(x['beta']))
    same(x['I_num']/x['I_exact'],1.,atol=2.e-7)
    assert np.all((x['B_low']<=x['B'])&(x['B']<=x['B_up']))
    assert max(abs(x['ratio'])-11*x['B_up'])<1.e-10
    v=load('enclosures')
    assert len(v)==4 and v[1]['ratio'][0]>0>v[2]['ratio'][1]
    for r in v:
        assert r['I'][0]<=action(r['beta'])<=r['I'][1]
    k=load('mix_bounds')
    for j,run in enumerate(load('mixture')['examples']):
        w=np.array([.75,.25])
        tab=k[4*j:4*j+4]
        assert all(z['free']==run['free'] for z in tab)
        B=np.array([q['kernel'] for q in tab]).reshape(2,2,2)
        A=np.array(run['matrix'])
        assert np.all(B[:,:,0]<A) and np.all(B[:,:,1]>A)
        assert np.all(np.diag(B[:,:,1])<0)
        bracket=np.einsum('i,j,ijk->k',w,w,B)
        same(bracket,run['bracket'])
        assert bracket[0]>0 and bracket[0]<w@A@w<bracket[1]
    y=read('mix_curve')
    same(y['parallel'],sum(y[n] for n in ('ss','sf','fs','ff')))
    a=load('balance')
    f=np.array(a['weights'])
    p=f*np.array(a['directions'])
    same(p@np.square(a['beta']),0.)
    for case in a['three']:
        A=np.array([q['kernel'] for q in case['entries']]).reshape(3,3,2)
        assert max(np.diag(A[:,:,1]))<0.
        net=np.sum(np.sort(np.outer(p,p)[:,:,None]*A,axis=2),axis=(0,1))
        assert 0.<case['bracket'][0]<=net[0]<=net[1]<=case['bracket'][1]
    print('Thermal bound, scattering, actions, enclosures and cancellation: OK')


def homogeneous():
    t=read('combined')
    same(t['part1']+t['part2'],t['total_h2'])
    same(t['part2']/t['total_h2'],t['fast_today'])
    same(t['share1']+t['share2'],t['share'])
    for key,cut in [('combined',48),('finite',40),('thermal',64)]:
        a=read(key)
        same(a['share'],1-a['iso_h2']/a['total_h2'])
        same(a['total_h2'][a['cut']==cut],WD,atol=5.e-9)
    m=t[(t['mass_eV']==1.e-19)&(t['align2']==1)&(t['free']>0)]
    u=m[m['fast_fraction']==.25]
    assert np.ptp(u['share'])<5.e-11
    assert 29.16<u[-1]['share']*1.e6<29.19
    for f in (0.,1.):
        assert max(m['share'][m['fast_fraction']==f])<0
    a=read('thermal')
    assert max(abs(a['moment'][(a['case']=='three')&(a['cut']==64)]))<1.e-11
    assert min(a['share'])>0
    g=read('plasma')
    assert np.all(np.diff(g['a'])>0)
    same(g['comoving_energy'],(1+g['rho_pair'])/g['g_entropy']**(4./3))
    same(g['comoving_energy'][0],(11./4)**(-1./3),atol=2.e-9)
    for v in a[(a['refined']==1)&(a['cut']==64)]:
        u=pick(a,case=v['case'],mass_eV=v['mass_eV'],dec_eV=2.e6,cut=64,refined=0)
        same(v['share'],u['share'],atol=5.e-11)
    print('Fixed amplitudes, matched abundances and alternative plasma: OK')


def sky():
    def test(t):
        ok=(t['chi3']<=chi2.ppf(.95,3))&(np.maximum(t['boss9'],t['planck9'])<=chi2.ppf(.95,9))
        ok&=t['scale_spread']<=.02
        for k in ('P02','P1','P5','band'):
            ok&=t[k]>=.90
        same(ok,t['all_ref'])
    r=read('residuals')
    for model,table in [('cold','matched_cold'),('scalar','control'),('wave','streams'),
                        ('two','mixed_streams'),('three','angular')]:
        t=read(table)
        if model!='cold':
            test(t)
        if 'variant' in t.dtype.names:
            t=t[t['variant']=='primary']
        for x in t:
            u=pick(r,model=model,mass_eV=x['mass_eV'] if model!='cold' else 0.,
                   beta=x['beta'] if model=='wave' else 0.)
            for k,n,key in [('G',3,'chi3'),('B',9,'boss9'),('L',9,'planck9')]:
                same(sum(u[k+str(i)]**2 for i in range(1,n+1)),x[key])
    a=read('control')
    same(a['mass_eV'][a['all_ref']==1],[1e-21,1e-20,1e-19],atol=0.)
    assert len(a)==17 and max(a['step_diff'])<2.2e-5
    x=read('mixed_streams')
    q=x[(x['variant']=='primary')&(x['all_ref']>0)]
    assert len(q)==1 and q[0]['mass_eV']==1.e-19
    assert .938<q[0]['band']<.940 and q[0]['parallel10']<.83
    q2=pick(x,variant='refined',mass_eV=1e-19)
    same(q2['band'],q[0]['band'],atol=2.e-5)
    t=read('mixed_relic')
    assert .93<pick(t,mass_eV=1e-19,variant='full')['band']<.94
    a=read('angular')
    for m in [1.e-19,1.e-18]:
        same(pick(a,mass_eV=m,variant='primary')['band'],
             pick(a,mass_eV=m,variant='finer')['band'],atol=5.e-6)
    assert .935<pick(a,mass_eV=1.e-18,variant='primary')['band']<.941
    s=read('separation')
    same(ndtr(.5*s['distance']),s['correct'])
    same(s['distance']**2/(2*np.log(2)),s['KL_bits'])
    b=load('growth_contrast')
    c=np.array(b['cov'])
    w=np.array([1.,0.,-1.])
    same(w@c@w,b['contrast_sd']**2)
    same(w@b['observed'],b['contrast'])
    print('Growth, lensing, information and particle comparison: OK')


def peak():
    a=read('collapse')
    assert min(a['minimum_separation'])>0.
    assert max(a['lens_check'])<2.e-10
    t=read('peak_lens')
    u=load('peak')
    same(t['mean_k'],t['shear']+t['kappa'])
    same(t['kappa_direct'],t['kappa'],atol=1.e-10)
    same(t['excess_Msun'],np.pi*(t['b_kpc']*.001)**2*u['critical_Msun_Mpc2']*t['mean_k'],atol=1.e-4)
    same(t['angle_mas'],t['mean_k']*(t['b_kpc']/u['dl'])*180*3600/np.pi)
    same(t['angle_mas'][t['b_kpc']==30],[2.02629,1.92615,1.32414],atol=.0002)
    print('Collapse, projection and dimensions: OK')


def reconstruction():
    t=read('probes')
    z,c,g,V,w=invert(t)
    same(V,[[12,0,0],[0,12,0],[0,0,1.2],[0,0,8]])
    same(w,np.array([209/2,209/2,450,225])/884)
    assert len(t)==15 and abs(g)<1e-12
    assert z['z']['alternative']['next_reading']<z['z']['measure']['next_reading']
    comp=read('comparison')
    same(comp['difference'][:11],0.)
    same(comp['difference'][11:],.1)
    test=read('unseen')
    for v in test:
        same(observe(V,w,[v['sx'],v['sy'],v['sz']]),v['truth'],atol=2.e-11)
    # Reject an impostor with the very same axial measurements.
    fake=t.copy()
    fake['reading']=comp['other']
    try:
        invert(fake)
    except ValueError as err:
        assert 'alignment' in str(err)
    else:
        raise AssertionError('Unexpected identification of the oblique alternative')
    print('Recovery, held-out probes and non-identifiability: OK')


def sampling():
    from design import (V0,P0,N,AXES,SINGLE,THREE,FOUR,H,infer12,readings,
                        witness,COEF,L1,OFFSET,GAP,tilted)
    from math import comb
    t=read('design_probes')
    n=np.column_stack([t[k] for k in ('nx','ny','nz')])
    same(t['reading'],readings(V0,P0,n))
    for j,X in [(12,SINGLE.reshape(1,3)),(14,THREE),(15,FOUR)]:
        same(n[t[f'G{j}']==1],np.vstack([AXES,X]))
    u=t['reading'][t['G12']==1]
    V,w=infer12(read('probes')[:11],SINGLE,u[-1])
    same(V,V0)
    same(w,P0)
    same(readings(V,w,n),t['reading'])
    for bad,q in [(SINGLE,u[-1]+.001),(np.array([2,2,2]),u[-1])]:
        try:
            infer12(read('probes')[:11],bad,q)
        except ValueError:
            pass
        else:
            raise AssertionError('Single-probe test accepted invalid input')
    # Direct trigonometric, independent of the rounded support estimates.
    poss=np.array([[x,y,z] for x in [-12,0,12] for y in [-12,0,12]
                   for z in [-8,-1.2,0,1.2,8] if sum(i!=0 for i in (x,y,z))>=2])
    minima=np.min(2.-np.cos(H*N[:,None,:]*poss).sum(axis=2)+np.cos((H*N)@poss.T),axis=1)
    same(minima,read('design')['minimum_gap'])
    assert np.all((minima>1.e-8)==np.all(np.abs(N)==SINGLE,axis=1))
    assert len(N)==258 and (minima>1.e-8).sum()==4
    g=load('rank')
    assert g['rank3']['total']==comb(180,3) and g['rank2']['total']+g['same_plane']==comb(258,2)
    for key in ['rank2','rank3']:
        row=g[key]
        assert sum(c['count'] for c in row['certificates'])==row['total']
        assert min(c['minimum'] for c in row['certificates'])>row['limit']
    # Sample the analytic minorant at corners, atoms and a regular 3D grid.
    h=np.unique(np.r_[np.arange(-16.,16.01,.8),[-12,-8,-4,-1.2,0,1.2,4,8,12]])
    V=np.vstack([V0,np.stack(np.meshgrid(h,h,h),axis=-1).reshape(-1,3)])
    K,m=witness(V)
    same(K[:4],0.)
    same(K,OFFSET+np.cos((H*V)@np.vstack([AXES,THREE]).T)@COEF)
    assert min(K-m)>-2.e-13 and min(m)>-2.e-13
    A=(np.sum((np.abs(V)>=4)&(np.abs(V)<=12),axis=1)>=2)
    assert min(m[A])>=.5-1.e-12
    same(OFFSET+t['reading'][t['G14']==1]@COEF,0.)
    same(L1/GAP,12.46446609406726)
    trials=read('noise_trials')
    for row in trials:
        v,p,q=tilted(row['t'])
        same(q,row['hidden'])
        same(max(abs(readings(v,p,n[:12])-u)),row['max_error_12'])
        same(witness(v)[0]@p,row['K'])
    mid=pick(trials,t=.004)
    assert mid['hidden']>.00033 and mid['max_error_12']<1.e-5
    same(trials[-2]['hidden_over_sqrt_error'],np.sqrt(P0[0])/3,atol=1.e-5)
    print('Probe designs, stability bounds and near-indistinguishable distributions: OK')


def light():
    from tomography import recover,project,METRIC
    data=load('tomography')
    y=np.array(data['focus'])
    V=np.array(data['shifted'])
    T=np.array(data['tensor'])
    same(y,project(V))
    same(recover(y,V[0,0]),V)
    same(recover(y,T[0,0]),T)
    same(V-T,-data['shift']*METRIC)
    same(project(METRIC),0.)
    # Use directions not in the inversion.
    r=np.random.default_rng(315).normal(size=(75,3))
    k=np.column_stack([np.ones(len(r)),r/np.linalg.norm(r,axis=1)[:,None]])
    same(np.einsum('ai,ij,aj->a',k,T-V,k),0.)
    assert data['rank_light']==9 and data['rank_with_density']==10
    print('Local light measurements and vacuum degeneracy: OK')


def external():
    from observations import verify_cobaya
    from waves import get
    x=read('reference_lens')
    spectra=[x[k] for k in ('cold','mead','low')]
    spectra.extend([get(m)['pp'] for m in (1.e-19,1.e-22,1.e-21,1.e-26)])
    v=verify_cobaya(spectra)
    same(v[:,0],v[:,1])
    print('Cobaya CMBlikes vs local, 7 spectra, maximum absolute score difference:',
          max(abs(v[:,0]-v[:,1])))


if __name__=='__main__':
    if not __debug__:
        raise RuntimeError('Run without -O to enable the invariant checks')
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--external',action='store_true')
    opts=parser.parse_args()
    for fn in (finite_tables,geometry,early,homogeneous,sky,peak,reconstruction,sampling,light):
        fn()
    if opts.external:
        external()
