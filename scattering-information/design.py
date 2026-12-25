"""Exhaustive selection of subsets and local score compression."""
from itertools import combinations, islice
import math
import numpy as np
from scipy.linalg import solve_triangular
from lineshape import Experiment, solve


def whiten(jac, cov):
    L = np.linalg.cholesky(cov)
    B = solve_triangular(L,jac,lower=True)
    Q, R = np.linalg.qr(B, mode="reduced")
    # Deterministic orientation for the four rows of the compression.
    sg = np.where(np.diag(R)<0,-1.,1.)
    Q = Q*sg
    R = sg[:,None]*R
    return Q.T@solve_triangular(L,np.eye(len(L)),lower=True), R


def all_subsets(jac, cov, chunk=2048):
    """For every cardinality maximise the least retained information fraction.

    Given W J=R and W C W^T=I, (J R^-1)^T C^-1 (J R^-1)=I.
    The columns of J are not treated as orthogonal prior to this conversion.
    """
    W,R = whiten(jac,cov)
    n,d = jac.shape
    S = np.linalg.inv(R)
    U = jac@S
    err = np.sqrt(np.diag(S@S.T))
    for k in range(d,n+1):
        it = combinations(range(n),k)
        best = -np.inf
        total = 0
        hist = []
        while batch:=list(islice(it,chunk)):
            idx=np.asarray(batch)
            V = cov[idx[:,:,None],idx[:,None,:]]
            T = U[idx]
            G = T.transpose(0,2,1) @ np.linalg.solve(V,T)
            G = (G+G.transpose(0,2,1))*.5
            scores = np.linalg.eigvalsh(G)[:,0]
            hist.extend(scores.tolist())
            i = int(np.argmax(scores))
            if scores[i]>best:
                best=float(scores[i])
                winner=idx[i].copy()
                info=G[i].copy()
            total+=len(batch)
        assert total == math.comb(n,k)
        ratios=np.sqrt(np.diag(S@np.linalg.inv(info)@S.T))/err
        assert best<=1+1.e-10 and np.min(ratios)>.999999
        q = np.quantile(hist,[.1,.5,.9])
        yield k,total,q,best,ratios,winner


def produce(put,exp,fit):
    jac=exp.fold.jac(fit.p)
    W,R=whiten(jac,fit.cov)
    assert np.allclose(W@fit.cov@W.T,np.eye(4),atol=2.e-11)
    assert np.allclose((W@jac).T@(W@jac), np.linalg.inv(fit.pcov))
    code = lambda idx: " ".join(str(exp.index[i]+1) for i in idx)
    rows = []
    choices = {}
    for k,n,q,best,ratio,idx in all_subsets(jac,fit.cov):
        rows.append([k,n,*q,best,1/np.sqrt(best),*ratio,code(idx)])
        choices[k]=idx
    put("subsets","k subsets p10 median p90 best worst_sd_ratio M_ratio G_ratio r_ratio j_ratio scan_rows",rows)
    # Repeat the design without using any fitted peak location or interference.
    p = np.array([91.2,2.5,.14,0.])
    j0 = exp.fold.jac(p)
    v0 = sum(exp.components(p).values())
    W0,R0 = whiten(j0,v0)
    records = []
    for k,n,q,best,ratio,idx in all_subsets(j0,v0):
        records.append([k,best,code(idx)])
    put("nominal_design","k best scan_rows",records)
    put("compression","scan_row E fitted reference wM wG wr wj",
        [[idx+1,exp.E[i],exp.fold(fit.p)[i],exp.fold(p)[i],*W0[:,i]]
         for i,idx in enumerate(exp.index)])
    # Independently constructed rows turn the fixed-pivot data into 4 numbers.
    t = W0@(exp.y-exp.fold(p))
    phat = p+np.linalg.solve(R0,t)
    assert np.allclose(phat,p+np.linalg.solve(j0.T@np.linalg.solve(v0,j0),
                                               j0.T@np.linalg.solve(v0,exp.y-exp.fold(p))))
    put("scores","score value linear_estimate nonlinear_full",
        [[name,t[i],phat[i],fit.p[i]] for i,name in enumerate(("M","G","r","j"))])
    # Score-only reconstruction is locally exact, not globally sufficient.
    # Same scores after displacing the data along an orthogonal residual.
    e = np.linalg.cholesky(v0)
    Q0 = (W0@e).T
    h = p-2*np.linalg.inv(R0)[:,3]
    diff = np.linalg.solve(e,exp.fold(h)-exp.fold(p))
    v = diff-Q0@(Q0.T@diff)
    dist=np.linalg.norm(v)
    v /= dist
    pair=[]
    for sign in (-1,1):
        y = exp.fold(p)+sign*e@v
        assert np.linalg.norm(W0@(y-exp.fold(p)))<1.e-11
        pair.append([sign,*h,*list(W0@(y-exp.fold(p))),
                     np.sum(np.linalg.solve(e,y-exp.fold(p))**2),
                     np.sum(np.linalg.solve(e,y-exp.fold(h))**2)])
    assert np.isclose(pair[0][-1]-pair[1][-1],4*dist)
    put("same_scores","sign M G r j t1 t2 t3 t4 chi2_reference chi2_other",pair)
    put("same_inputs","row minus plus",[[exp.index[i]+1,a,b] for i,(a,b) in enumerate(
        zip(exp.fold(p)-e@v,exp.fold(p)+e@v))])
    # Sufficient for the global rank proof: distinct upper support endpoints.
    smax = np.sqrt(exp.fold.s.max(axis=1))
    assert np.min(np.diff(np.sort(smax)))>.0002
    assert np.min(np.diff(np.sort(exp.E+8*exp.rms)))>.003
    put("endpoints","row E Emax_quadrature Emax_8rms",
        [[i+1,exp.E[k],smax[k],exp.E[k]+8*exp.rms[k]] for k,i in enumerate(exp.index)])
    # Deletions below use the full-sample frozen covariance for fair comparison.
    trials=[("full",np.arange(len(exp.y))), ("only_1993_1995",np.arange(9,18)),
            ("through_1992",np.arange(9)),("drop_1991",np.arange(8,18))]
    trials += [(f"best_{k}",idx) for k,idx in choices.items()]
    rows=[]
    for name,idx in trials:
        f=solve(exp.fold,exp.y,fit.cov,fit.p,idx=idx)
        rows.append([name,len(idx),f.value,*f.p,*f.errors,code(idx)])
    put("reduced_fits","sample n chi2 M G r j dM dG dr dj scan_rows",rows)
    return choices

if __name__=="__main__":
    import sys
    from common import output,Path
    ex=Experiment()
    produce(output(Path(sys.argv[1])),ex,ex.response())
