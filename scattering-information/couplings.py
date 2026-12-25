"""Conditional effective widths and chiral strengths from published pole summaries."""
import math
import numpy as np
from scipy.special import ndtri
from common import pole_data, INPUTS, read, column
from lineshape import UNIT

NAMES = "M G H Q Ae F Amu width_e width_mu product_sqrt eL eR muL muR".split()


def transform(x):
    M,G,sh,Re,Rmu,_,_,F,_,Ae,_ = x
    # Pole pseudo-observables in the running-width convention. The effective
    # chiral strengths below are DEFINED by the polarisation and partial width.
    H = sh/Rmu
    Q = Re/Rmu
    Amu = 4*F/(3*Ae)
    P = M*G*np.sqrt(H/(12*np.pi*UNIT))
    e = P/np.sqrt(Q)
    mu = P*np.sqrt(Q)
    g = lambda width,a: np.sqrt(12*np.pi*width/M*(1+a))
    return np.array([M,G,H,Q,Ae,F,Amu,e*1000,mu*1000,P*1000,
                     g(e,Ae),g(e,-Ae),g(mu,Amu),g(mu,-Amu)])


def produce(put):
    labs,x,cov = pole_data()
    assert labs[7]=="FBmu" and labs[9:]==["Ae","Amu"]
    jac = np.array([transform(x+1.e-24j*e).imag*1.e24 for e in np.eye(len(x))]).T
    params = transform(x)
    V = jac@cov@jac.T
    e = np.sqrt(np.diag(V))
    assert np.linalg.matrix_rank(jac)==6
    assert np.linalg.matrix_rank(jac[[0,1,10,11,12,13]])==6
    table=[]
    for i,label in enumerate(NAMES):
        table.append([label,params[i],e[i]])
    put("effective","parameter value sd",table)
    put("effective_cov","quantity "+" ".join(NAMES),
        [[lab,*v] for lab,v in zip(NAMES,V)])
    # Fieller intervals for a ratio of independent normal measurements:
    # (4 F/3 - a Ae)^2 <= z^2 ((4 s_F/3)^2 + a^2 s_e^2).
    u,v = 4*x[7]/3,x[9]
    su,sv = 4*np.sqrt(cov[7,7])/3,np.sqrt(cov[9,9])
    rows=[]
    for cl in (.682689492137,.95,.99):
        z=ndtri((1+cl)/2)
        lo,hi = sorted(np.roots([v*v-z*z*sv*sv,-2*u*v,u*u-z*z*su*su]))
        rows.append([cl,lo,hi])
    put("fieller","level low high",rows)
    # Cross-check ONLY. SLD measurements share polarimetry/calibration.
    # Hold OPAL independent. Vary the correlation of the two SLD inputs.
    pulls=[]
    for rho in (-1,-.5,0,.5,1):
        var=e[6]**2+cov[10,10]-2*jac[6,9]*rho*np.sqrt(cov[9,9]*cov[10,10])
        pulls.append([rho,params[6],x[10],np.sqrt(var),(params[6]-x[10])/np.sqrt(var)])
    put("direct_test","rho inferred direct sd_difference scaled_difference",pulls)
    # Real positive examples, all with the same unpolarised pure pole term.
    M,G,H,Q,Ae,F,Amu,ge,gm,P = params[:10]
    pairs=[]
    for ratio in (.5,Q,2.):
        for a in (.08,Ae,.25):
            b=4*F/3/a
            first=P/np.sqrt(ratio)
            second=P*np.sqrt(ratio)
            assert first+second<G*1000
            assert abs(b)<1 and abs(first*second-P**2)<1.e-9
            pairs.append([ratio,a,b,first,second,3*a*b/4,first*second,G*1000-first-second])
    put("twins","ratio Ae Amu width_e width_mu F product remaining",pairs)
    # Explicit all-energy ambiguity with complex amplitudes. B is a real continuum.
    vals=[]
    B,c,u,v,d=1.,.35,1.,.3,.1
    other=-2*B*v-d
    for s in np.linspace(.1,1.9,121):
        A=B+complex(c,d)/complex(s-u,v)
        R=B+complex(c,other)/complex(s-u,v)
        assert abs(abs(A)**2-abs(R)**2)<1.e-13
        vals.append([s,abs(A)**2,abs(R)**2,A.real,A.imag,R.real,R.imag])
    put("phase","s rate1 rate2 real1 imag1 real2 imag2",vals)


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))
