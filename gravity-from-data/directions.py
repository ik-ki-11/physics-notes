"""Exact finite curvature probes. Samples here are algebraic metrics, not telescope data."""
from itertools import combinations_with_replacement, product
import math
import numpy as np
import sympy as sp

from observations import save


def basis(d):
    # Monomials in the elementary symmetric polynomials, weighted by ordinary degree.
    return [(m-2*j-3*k,j,k) for m in range(d+1)
            for k in range(m//3+1) for j in range((m-3*k)//2+1)]


def features(p, powers):
    x,y,z = p
    a,b,c = x+y+z, x*y+x*z+y*z, x*y*z
    return [a**i*b**j*c**k for i,j,k in powers]


def constraint(x, y, z, powers):
    # At rest the spatial sections are all 2x. Boost in the first direction.
    # The two slopes in t=sinh(rapidity)^2 are y-x and z-x.
    a = features((2*x,2*x,2*x),powers)
    b = features((x+y,x+z,2*x),powers)
    c = features((2*y,2*z,2*x),powers)
    return [r-2*s+t for r,s,t in zip(a,b,c)]


def candidate_lines():
    s = [0,-1,1,-2,2,-3,3,-4,4,-5,5,-6,6]
    for x,y in product(s,s):
        if x!=y:
            yield ("isotropic",x,y,y)
    for x in s:
        for y,z in combinations_with_replacement(s,2):
            if y!=z:
                yield ("sheared",x,y,z)


def select(d):
    """Select a reproducible integer minor by modular row reduction, then check over Q."""
    powers = basis(d)
    size = len(powers)
    target = size-2
    chosen = []
    echelon = {}
    modulus = 1000003
    assert sp.isprime(modulus)
    for tag,x,y,z in candidate_lines():
        row = constraint(x,y,z,powers)
        test = [u%modulus for u in row]
        for k,base in sorted(echelon.items()):
            coeff = test[k]
            if coeff:
                test = [(v-coeff*u)%modulus for v,u in zip(test,base)]
        if not any(test):
            continue
        j = next(i for i,v in enumerate(test) if v)
        inv = pow(test[j],-1,modulus)
        echelon[j] = [(v*inv)%modulus for v in test]
        chosen.append([tag,x,y,z,*row])
        if len(chosen)==target:
            break
    iso = sum(row[0]=="isotropic" for row in chosen)
    total = len(chosen)
    A = sp.Matrix([r[4:] for r in chosen]) if chosen else sp.zeros(0,size)
    assert iso == size-(d+1)-len(basis(d-6))
    assert total == target and A[:,:2] == sp.zeros(target,2)
    assert sp.polys.matrices.DomainMatrix.from_Matrix(A[:iso,:]).rank()==iso
    det = int(A[:,2:].det(method="domain-ge"))
    assert det%modulus != 0
    return [d,size,iso,size-iso,total-iso,total,size-total,det%modulus],powers,chosen


def exact_frame():
    # All plus/minus samples measure the same spatial eigenvalues at a diagonal jet.
    a,b,c,u,v,t,X,A,B,alpha,beta = sp.symbols("a b c u v t X A B alpha beta",real=True)
    f = B + alpha*(a+b+c)+beta*(2*(a*b+b*c+c*a)-(a*a+b*b+c*c))
    fn = sp.lambdify((a,b,c),f,"sympy")
    path = sp.expand(fn(a+t*u,b+t*v,c))
    assert sp.expand(path.coeff(t,2)+beta*(u-v)**2)==0
    F = sp.expand(fn(X,X,X))
    P = -F+sp.Rational(2,3)*(X-A)*sp.diff(F,X)
    assert sp.expand(fn(X,X+t*(X-A),X+t*(X-A))-F-t*(F+P))==0
    assert sp.expand(2*(A-X)*sp.diff(F,X)+3*(F+P))==0

    # Every homogeneous rest law X^m lifts to a symmetric polynomial on FLRW triples.
    mu = (a+b+c)/3
    V = sum((j-mu)**2 for j in (a,b,c))
    U = (a-mu)*(b-mu)*(c-mu)
    Y = sp.Symbol("Y")
    for m in range(13):
        poly = mu**m
        for k in range(2,m+1):
            delta = (3*V/2)**(k//2) if k%2==0 else (27*U/2)*(3*V/2)**((k-3)//2)
            poly -= (k-1)*math.comb(m,k)*mu**(m-k)*sp.Rational(2,3)**k*delta
        lhs = poly.subs({a:X,b:Y,c:Y})
        assert sp.expand(lhs-X**m-sp.Rational(2,3)*(Y-X)*sp.diff(X**m,X))==0


def observer_matrix():
    v = sp.Rational(3,5)
    axes = sp.eye(3).tolist()
    dirs = [[0,0,0]] + [[e*v*sign for e in a] for a in axes for sign in (-1,1)]
    dirs += [[v*(p+q)/sp.sqrt(2) for p,q in zip(axes[i],axes[j])]
             for i,j in [(0,1),(0,2),(1,2)]]
    M = []
    for vec in dirs:
        w = [sp.S.One,*vec]
        den = sp.S.One-sum(t*t for t in vec)
        M.append([sp.simplify(w[i]*w[j]*(2 if i!=j else 1)/den)
                  for i,j in combinations_with_replacement(range(4),2)])
    D = sp.Matrix(M)
    assert D.rank()==10
    return D


def numeric_check():
    """Generate algebraic Riemann tensors from sums of simple bivector squares.
    Check also arbitrary mixed components, not just the diagonal witness family.
    """
    rng = np.random.default_rng(63702)
    eta = np.diag([-1.,1.,1.,1.])
    errs = []
    for _ in range(128):
        p,q = rng.normal(size=(2,24,4))
        B = np.einsum("ki,kj->kij",p,q)-np.einsum("ki,kj->kij",q,p)
        R = np.einsum("k,kij,klm->ijlm",rng.normal(size=24),B,B)
        assert np.max(abs(R+R.transpose(0,2,3,1)+R.transpose(0,3,1,2))) < 1e-11
        Ric = np.einsum("ik,ijkl->jl",eta,R)
        G = Ric-.5*np.sum(eta*Ric)*eta
        S = rng.normal(size=(4,4))
        T = .5*(S+S.T)
        n = rng.normal(size=3)
        n /= np.linalg.norm(n)
        t = rng.uniform(0.,2.5)
        ch = np.sqrt(1+t)
        s = []
        for sign in (-1.,1.):
            sh = np.sqrt(t)*sign
            boost = np.eye(4)
            boost[0,0] = ch
            boost[0,1:] = boost[1:,0] = n*sh
            boost[1:,1:] += (ch-1)*np.outer(n,n)
            assert abs(boost.T @ eta @ boost-eta).max()<1e-13
            u = boost[:,0]
            R1 = np.einsum("ijkl,ia,jb,kc,ld->abcd",R,boost,boost,boost,boost,optimize=True)
            pairs = [(1,2),(1,3),(2,3)]
            mat = np.array([[R1[a,b,c,d] for c,d in pairs] for a,b in pairs])
            residual = abs(np.sum(np.linalg.eigvalsh(mat))-u@G@u)
            errs.append(residual/(1+np.linalg.norm(R)))
            s.append(u@T@u)
        target = (1+t)*T[0,0]+t*n@T[1:,1:]@n
        assert abs(np.mean(s)-target)<1e-12
    assert max(errs)<2e-13
    print("boosted curvature relative to 1+norm(R)",max(errs))


def run():
    exact_frame()
    numeric_check()
    M = observer_matrix()
    print("observer determinant",M.det())
    save("observers.csv", "m00 m01 m02 m03 m11 m12 m13 m22 m23 m33",
         [[float(t) for t in row] for row in M.tolist()])
    records = []
    for d in range(1,11):
        row,powers,samples = select(d)
        records.append(row)
        if d==8:
            save("certificate.csv","family x y z "+" ".join(f"e{i}_{j}_{k}" for i,j,k in powers),
                 samples)
    save("ranks.csv","degree columns rank_iso null_iso extra rank_all null_all minor_mod1000003",
         records)
    print("degree 8:",records[7])


if __name__=="__main__":
    run()
