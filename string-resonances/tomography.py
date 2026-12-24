"""Recover angular residues from samples not used by the mass scan.

No direct call to string pole formulas or arithmetic labels. The input
hypotheses are truncation at each located threshold and a degree bound.
"""
from mpmath import mp
from math import comb
from recover import lobatto


def fit_row(oracle, row, masses):
    """At a proposed truncation location, fit a finite set of simple poles."""
    r=len(masses)
    xs=lobatto(r,"0.17","17.9") if r>1 else [mp.mpf("0.8")]
    values=mp.matrix([oracle(x,row.q) for x in xs])
    coeff=mp.lu_solve(mp.matrix([[1/(x+mu) for mu in masses] for x in xs]),values)
    probes=list(map(mp.mpf,("0.11","1.61","4.07","13.19","25.73")))
    err=max(abs(mp.fsum(a/(x+mu) for a,mu in zip(coeff,masses))/oracle(x,row.q)-1)
            for x in probes)
    return list(coeff),err


def legendre_fit(z,v):
    """Fit a polynomial of degree at most len(z)-1 directly in Legendre basis."""
    table=mp.matrix([[mp.legendre(j,t) for j in range(len(z))] for t in z])
    return list(mp.lu_solve(table,mp.matrix(v)))


def curve(coeff,z):
    return mp.fsum(w*mp.legendre(j,z) for j,w in enumerate(coeff))


def top_from_fit(weights):
    """Change only the leading angular coefficient from m=0 to m=2."""
    k=len(weights)-1
    return weights[-1]*comb(2*k,k)/comb(2*k+4,k)


def top_from_locations(levels,n):
    """Alternative using already located truncations as roots of the residue."""
    mu=levels[n-1].mu
    return mp.fprod(mu/r.q for r in levels[:n-1])/comb(2*n+2,n-1)


def angular_recovery(oracle, ladder):
    rows=[]
    for m,row in enumerate(ladder,1):
        coeff,err=fit_row(oracle,row,[a.mu for a in ladder[:m]])
        rows.append((coeff,err))
    angular=[]
    for n in range(1,len(ladder)//2+1):
        mu=ladder[n-1].mu
        # Only use transfers with m>=n. No physical interior root is supplied.
        z=[1-2*ladder[m-1].q/mu for m in range(n,2*n+1)]
        v=[rows[m-1][0][n-1]/ladder[m-1].q for m in range(n,2*n+1)]
        c=legendre_fit(z[:-1],v[:-1])
        scale=mp.fsum(c)
        weights=[w/scale for w in c]
        outside=abs(curve(c,z[-1])/v[-1]-1)
        angular.append((scale,weights,outside))
    return rows,angular
