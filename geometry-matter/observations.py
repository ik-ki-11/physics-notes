"""BOSS DR12 and Planck PR3 consistency diagnostics at fixed parameters.

The three growth points are a marginal of the nine BOSS entries. They
must not be counted twice. No joint posterior or scan significance.
"""
import numpy as np
from scipy.linalg import solve_triangular
from scipy.stats import chi2

from inputs import BOSSDIR,PLDIR,STEM
from common import MEAS_Z,AS,NS,h

FID_RD=147.78
# Reference thresholds for a fixed Gaussian vector. They are not confidence
# limits on a mass. The shape screen is an explicit illustrative convention.
LIMIT3=chi2.ppf(.95,3)
LIMIT9=chi2.ppf(.95,9)
MIN_SHAPE=.90
MAX_SCALE_SPREAD=.02


def whiten(diff,cov):
    if not np.allclose(cov,cov.T,rtol=1e-8,atol=1.e-30):
        raise ValueError('asymmetric covariance')
    return solve_triangular(np.linalg.cholesky(cov),diff,lower=True)


def quadratic(diff,cov):
    v=whiten(diff,cov)
    return v@v


def amplitude(t,d,cov):
    tw,dw=(whiten(v,cov) for v in [t,d])
    return (tw@dw)/(tw@tw),1/np.linalg.norm(tw)


class Spectroscopic:
    """Consensus BAO+FS. Also return the marginal, not conditional, growth check."""
    def __init__(self):
        table=np.loadtxt(BOSSDIR/'sdss_DR12Consensus_final.dat',dtype=str)
        self.cov=np.loadtxt(BOSSDIR/'final_consensus_covtot_dM_Hz_fsig.txt')
        if not (self.cov.shape==(9,9) and np.allclose(table[:,0].astype(float),MEAS_Z.repeat(3))
                and list(table[:,2])==['DM_over_rs','bao_Hz_rs','f_sigma8']*3):
            raise ValueError('Unexpected ordering in BOSS')
        self.d=table[:,1].astype(float)
        self.sub=self.cov[2::3,2::3]

    def test(self,dm,hz,rd,fs):
        model=np.column_stack([dm*(FID_RD/rd),hz*(rd/FID_RD),fs]).ravel()
        v=model-self.d
        return model,quadratic(v,self.cov),quadratic(v[2::3],self.sub)


class Lensing:
    """Planck 2018 8 <= L <= 400, CMB-marginalised. PP=[L(L+1)]^2 C^pp/(2 pi)."""
    def __init__(self):
        data=np.loadtxt(PLDIR/(STEM+'_bandpowers.dat'))
        self.d=data[:,4]
        self.bins=data[:,1:4]
        self.cov=np.loadtxt(PLDIR/(STEM+'_CMBmarged_cov.dat'))
        self.offset=np.loadtxt(PLDIR/(STEM+'_CMBmarged_lensing_fiducial_correction.dat'))[:,1]
        self.windows=self.matrix('window')
        self.delta=self.matrix('CMBmarged_lens_delta_window')
        if not (self.cov.shape==(9,9) and self.bins[0,0]==8 and self.bins[-1,1]==400):
            raise ValueError('Unexpected Planck release')

    @staticmethod
    def matrix(name):
        result=np.zeros((9,2501))
        for row in range(9):
            arr=np.loadtxt(PLDIR/(STEM+'_'+name)/f'window{row+1}.dat')
            ell=arr[:,0].astype(int)
            if not (np.all(ell>=2) and np.all(ell<=2500)):
                raise ValueError('Unexpected multipole range')
            result[row,ell]=arr[:,1]
        return result

    def test(self,dpp):
        if len(dpp)<2501:
            raise ValueError('The response correction requires L through 2500')
        theory=(self.windows+self.delta)@dpp[:2501]-self.offset
        return theory,quadratic(theory-self.d,self.cov)

    def amplitude(self,dpp):
        # Response to a multiplicative change in the entire theoretical PP spectrum.
        return amplitude((self.windows+self.delta)@dpp[:2501],self.d+self.offset,self.cov)


def metrics(boss,lens,dm,hz,rd,fs,dpp):
    sb,b,g=boss.test(dm,hz,rd,fs)
    sl,l=lens.test(dpp)
    al,err=lens.amplitude(dpp)
    return dict(boss_chi2=b,growth_chi2=g,lens_chi2=l,A_lens=al,A_lens_err=err,
                boss=sb,lens=sl,fs=fs)


def verify_cobaya(spec):
    """Optional independent call to the released Cobaya Python likelihood."""
    from cobaya.likelihoods.base_classes import CMBlikes
    obj=CMBlikes({'path':str(PLDIR),'dataset_file':STEM+'_CMBmarged.dataset'})
    values=[]
    for pp in spec:
        official=-2*obj.log_likelihood({'pp':np.array(pp)})
        local=Lensing().test(pp)[1]
        values.append([official,local])
    return np.array(values)
