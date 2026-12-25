"""I/O, common normalisation, and imported numerical inputs from study six."""
import csv
from dataclasses import dataclass
from functools import lru_cache
import math
from pathlib import Path
import sys

import numpy as np
from scipy.linalg import solve_triangular

ROOT = Path(__file__).resolve().parent
PREVIOUS = ROOT.parent/"scattering-information"
INPUT = ROOT/"inputs"
DATA = ROOT/"data"
# Study six implements the positive ISR quadrature and OPAL covariance.
sys.path.insert(0, str(PREVIOUS))
import lineshape as ls
sys.path.pop(0)
assert Path(ls.__file__).resolve().parent == PREVIOUS

NOMINAL = np.array([183,189,192,196,200,202,205,207])
R0 = .14/ls.GAMMA_TERM
M0, G0 = 91.18, 2.475
C0 = ls.C * ls.GAMMA_TERM  # GeV^2 nb
BEAM = np.repeat([1.,-1.],2)  # L L R R
MUON = np.tile([1.,-1.],2)    # L R L R
SIGN = BEAM*MUON
PAIR = ["LL","LR","RL","RR"]


def read(name, path=DATA):
    with (path/(name+".csv")).open(newline="",encoding="utf-8") as stream:
        return list(csv.DictReader(stream))


def col(table, key):
    return np.array([float(row[key]) for row in table])


def writer(path):
    path.mkdir(exist_ok=True, parents=True)

    def cell(x):
        if isinstance(x, (np.floating,float)):
            if not math.isfinite(x):
                raise ValueError(x)
            return f"{x:.13g}"
        return x

    def write(name, header, rows):
        keys = header.split()
        assert len(keys)==len(set(keys))
        with (path/(name+".csv")).open("w",encoding="utf-8",newline="") as f:
            w = csv.writer(f,lineterminator="\n")
            w.writerow(keys)
            for row in rows:
                assert len(row)==len(keys), (name, len(row), keys)
                w.writerow([cell(x) for x in row])
    return write


@dataclass
class Data:
    name: str
    energies: np.ndarray
    y: np.ndarray
    sd: np.ndarray
    edges: np.ndarray
    pol: float = 0.
    dpol: float = 0.
    bkg: float = 0.
    theory: np.ndarray | None = None


@lru_cache(None)
def rates(name="lep"):
    if name=="lep":
        a = read(name, INPUT)
        assert np.all(col(a,"nominal")==np.repeat(NOMINAL,10))
        def mat(key):
            return col(a,key).reshape(-1,10)
        return Data(name, mat("E")[:,0],mat("y")*.2,mat("sd")*.2,
                    np.linspace(-1,1,11),theory=mat("zfitter")*.2)
    if name in ("aleph","delphi"):
        a=read(name,INPUT)
        edge=np.r_[col(a,"low")[:10],col(a,"high")[9]]
        assert np.allclose(col(a,"high"),np.tile(edge[1:],len(a)//10))
        width=np.diff(edge)
        y=col(a,"y").reshape(-1,10)*width
        if name=="delphi":
            sd=np.hypot(col(a,"expected"),col(a,"sys")).reshape(-1,10)*width
            theory=col(a,"sm").reshape(-1,10)*width
        else:
            sd=col(a,"sd").reshape(-1,10)*width
            theory=None
        return Data(name,col(a,"E")[::10],y,sd,edge,theory=theory)
    if name=="opal":
        a = read("angles",PREVIOUS/"inputs")
        e = read("high",PREVIOUS/"inputs")
        y = col(a,"value")
        # The single-experiment check symmetrises the statistical errors.
        err = np.hypot(.5*(col(a,"up")+col(a,"down")),
                       y*.01*np.hypot(col(a,"sys_percent"),col(a,"lumi_percent")))
        return Data(name,col(e,"E"),y.reshape(-1,10)*.2,err.reshape(-1,10)*.2,
                    np.linspace(-1,1,11))
    if name=="lower":
        a=read(name,INPUT)
        return Data(name,col(a,"E"),np.stack([col(a,"sigma"),col(a,"afb")],axis=1),
                    np.stack([np.hypot(col(a,"stat"),col(a,"sys")),
                              np.hypot(col(a,"afb_stat"),col(a,"afb_sys"))],axis=1),
                    np.array([-1.,0.,1.]))
    if name in ("9495","9798"):
        a = [r for r in read("polar",INPUT) if r["run"]==name]
        run = next(r for r in read("beams",INPUT) if r["run"]==name)
        edges = np.arange(-len(a)//4,len(a)//4+1)/10
        assert np.allclose(col(a,"low"), np.tile(edges[:-1],2))
        return Data(name,np.array([float(run["E"])]),col(a,"events").reshape(2,-1),
                    col(a,"error").reshape(2,-1),edges,float(run["absP"]),
                    float(run["dP"]),float(run["background"]))
    raise KeyError(name)


@lru_cache(None)
def scan():
    exp=ls.Experiment()
    # Freeze the experimental covariance at the previous scan solution,
    # without adding any fitted parameters as extra observations.
    c=np.loadtxt(PREVIOUS/"data"/"scan_cov.csv",skiprows=1,delimiter=",")[:,1:]
    return exp,solve_triangular(np.linalg.cholesky(c),np.eye(len(c)),lower=True)


def phi(j, sign, z):
    """Real, norm-one helicity rotation. Reflection fixes our sign convention."""
    from scipy.special import eval_jacobi
    t=sign*np.asarray(z)
    return math.sqrt(j+.5)*.5*(1+t)*eval_jacobi(j-1,0,2,t)


def chirality(r, ae, amu, signs=SIGN):
    return .5*np.sqrt(r*(1+BEAM*ae)*(1+MUON*amu))*signs
