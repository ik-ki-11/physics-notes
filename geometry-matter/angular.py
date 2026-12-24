"""Anisotropic transport of a mixture with isotropic second moments.

Angles cover one octant of the k sphere (sign flips are symmetries).
Two extra rays report ratios along x and z.
Transport uses the already stated subhorizon/cold-matching approximation.
"""
import copy
import numpy as np
from numpy.polynomial.legendre import leggauss

from balance import BETAS,AXES,FRACTIONS
from hot import am
from common import save,read
from streams import Grid,evaluate
from survey import vector,STATS,screen,FLAGS


def octant(grid,nmu=6,nphi=4):
    g=copy.copy(grid)
    mu,w=leggauss(nmu)
    phi=np.pi/2*(.5+np.arange(nphi))/nphi
    g.ng=nmu*nphi
    g.mu=np.r_[np.repeat((1+mu)/2,nphi),0.,1.]
    g.wt=np.repeat(w/2/nphi,nphi)
    ph=np.r_[np.tile(phi,nmu),0.,0.]
    x=np.sqrt(1.-g.mu**2)*np.cos(ph)
    y=np.sqrt(1.-g.mu**2)*np.sin(ph)
    xyz=np.array([x,y,g.mu])
    np.testing.assert_allclose((xyz[:,:g.ng]**2)@g.wt,[1/3]*3,rtol=0,atol=5e-14)
    np.testing.assert_allclose((xyz[:,:g.ng]**4)@g.wt,[1/5]*3,rtol=0,atol=5e-14)
    return g,np.array([g.mu,g.mu,x,y])


def run(grid,m,label,nu=6,nphi=4,entry=3.,cut=36.):
    # In the three-mode preparation the final weights compensate the
    # physical redshift at the present epoch. At leading order use b0=0.
    # A computed late strain can instead be supplied as a sensitivity test.
    g,proj=octant(grid,nu,nphi)
    b0=0.
    if label=='residual':
        x=read('thermal')
        use=x[(x['case']=='three')&(x['mass_eV']==m)&(x['dec_eV']==2.e6)&
              (x['refined']==0)&(x['cut']==64)]
        b0=use[0]['b_today']
    f=FRACTIONS*np.exp(2*b0*AXES)
    f=f/f.sum()
    beta=BETAS*np.exp(-b0*AXES)
    assert abs(np.dot(f*beta**2,AXES))<1.e-12
    val=evaluate(g,m,np.r_[beta,beta[-1]],fractions=np.r_[f[:2],f[2]/2,f[2]/2],
                 directional_cosines=proj,entry=entry,cut=cut)
    flags=screen(val)
    row=[m,label,nu,nphi,entry,cut,b0,*vector(val),*val['angular'][-1],
         val['max_pp'],*flags,int(all(flags))]
    print(m,label,*val['angular'][-1],val['ratios'][-1],flush=True)
    return row,val


def main():
    grid=Grid()
    rows,curves,points=[],[],[]
    for m in (1.e-19,1.e-18):
        for name,opt in [('primary',{}),('finer',dict(nu=9,nphi=6)),('entry1',dict(entry=1.)),
                         ('entry10',dict(entry=10.)),('cut60',dict(cut=60.)),('residual',{})]:
            row,val=run(grid,m,name,**opt)
            rows.append(row)
            if name=='primary':
                curves.extend([[m,k,val['rel'][i],*val['dirs'][i],val['quad'][i]]
                               for i,k in enumerate(grid.kh)])
                points.append([m,*val['boss'],*val['lens']])
    save('angular','mass_eV variant nmu nphi entry cut b0 '+STATS+
         ' along_x along_z P2_10 P0_10 lens_max '+FLAGS,rows)
    save('angular_power','mass_eV k_h rel along_x along_z quadrupole',curves)
    save('angular_points','mass_eV '+' '.join(f'{q}{i+1}' for q in ['B','L'] for i in range(9)),points)


if __name__=='__main__':
    main()
