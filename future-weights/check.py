"""Independent finite checks. Continuous inequalities are proved in the notes."""
import csv
from itertools import product, combinations
from math import cos, sin, pi, sqrt
from fractions import Fraction as Q
import numpy as np
import model as m

def close(x,y):
    np.testing.assert_allclose(x,y,rtol=0,atol=4e-13)

def outer(x):
    return np.outer(x,x.conj())

def rows(name):
    with (m.HERE/"tables"/name).open() as f:
        return list(csv.DictReader(f))

# Recover G by the signed edge table, independent of V.
R = np.array([[0,1,1,1],[1,0,1j,-1j],[1,-1j,0,1j],[1,1j,-1j,0]])
I = np.eye(4)
close(R@R,3*I)
G = I+R/sqrt(3)
close(G,m.G)
close(m.V@m.V.conj().T,2*np.eye(2))
close(m.P@m.P,m.P)
close(abs(G),m.H)
close(np.linalg.eigvalsh(m.H)[0],1-1/sqrt(3))
for i,j,k in combinations(range(4),3):
    assert R[i,j]*R[j,k]*R[k,i] in [1j,-1j]
    l, = set(range(4))-{i,j,k}
    a,b = m.V[:,l]
    U = np.array([[a,-b.conjugate()],[b,a.conjugate()]])
    T = U.conj().T@m.V[:,[i,j,k]]
    close(abs(T)**2,[[1/3]*3,[2/3]*3])
    close(T.conj().T@T,G[np.ix_([i,j,k],[i,j,k])])
print("PASS  distances, four loops, all triple recipes")
# Enumerate fourth roots modulo overall phase using integer arithmetic.
def edge_score(z):
    return sum((z[i].conjugate()*int(R[i,j].real)*z[j] +
                z[i].conjugate()*1j*int(R[i,j].imag)*z[j]).real
                for i,j in combinations(range(4),2))
values = {p:edge_score([1]+[1j**j for j in p]) for p in product(range(4), repeat=3)}
assert max(values.values())==3
winners = {p for p,s in values.items() if s==3}
masks = [tuple(int(row[f"phase_{j}"]) for j in range(1,5)) for row in rows("masks.csv")]
assert len(winners)==4 and winners=={p[1:] for p in masks}
Z = (1j**np.array(masks)).T
close(Z,R+I)
close(Z@Z.conj().T/16,m.target(m.star))
U = np.array([outer(z/2) for z in Z.T])
close(abs(Z.conj().T@Z/4)**2, .75*I+np.ones((4,4))/4)
print("PASS  64 exact phase settings, four maximisers, boundary mixture")
# Tetrahedral Hermite certificate at a=1/sqrt(3). Coefficients in Q[a].
# Expand (1-x)(x-a)^2(x+1+2a) and add 2a(1+a)^2 x.
def mul(p,q):
    r=[Q(0)]*(len(p)+len(q)-1)
    for i,x in enumerate(p):
        for j,y in enumerate(q): r[i+j]+=x*y
    return r
# Store powers of a in adjacent blocks of length 8, since deg_x <= 4.
poly=mul(mul([1,-1],[0,1]+[0]*6+[-1]),mul([0,1]+[0]*6+[-1],[1,1]+[0]*6+[2]))
poly[9]+=2
poly[17]+=4
poly[25]+=2
assert all(not poly[j] for j in range(len(poly)) if j%8 in [1,3])
print("PASS  odd coefficients cancel symbolically")
for n,row in enumerate(rows("batches.csv"),1):
    assert n==int(row["N"])
    r=n%4
    exact=Q(3*r*(4-r),16*n*n)
    close(float(exact),float(row["min_squared_F_error_at_cap"]))
    if n<=24:
        best=min(sum((4*k-n)**2 for k in (i,j,h,n-i-j-h))
                 for i in range(n+1) for j in range(n+1-i) for h in range(n+1-i-j))
        assert Q(3*best,64*n*n)==exact
        counts=[n//4+int(j<r) for j in range(4)]
        close(np.linalg.norm(np.tensordot(counts,U,axes=1)/n-m.target(m.star))**2,float(exact))
print("PASS  balanced batches through 100, exhaustive minima through 24")
samples=rows("visibility.csv")
assert len(samples)==1002
for row,v in zip(samples,sorted([j/1000 for j in range(1001)]+[sqrt(3)/2])):
    close(float(row['v']),v)
    assert (row['flat_mixture']=='yes') == (v<=sqrt(3)/2)
    X,w = m.ensemble(v)
    close(np.linalg.norm(X,axis=0),1)
    assert w.min()>=0
    close(sum(w),1)
    D = sum(t*outer(x) for t,x in zip(w,X.T))
    close(D,(I+v*R/sqrt(3))/4)
    s = np.trace(G@D).real/2
    cost=sum(t*(1-(abs(x).sum()/2)**2) for t,x in zip(w,X.T))
    direct=sin(max(0,pi/12-np.arccos(min(1,sqrt(s)))))**2
    close(float(row['pass']),s)
    close(float(row['min_mean_defect']),cost)
    close(cost,direct)
print("PASS  1002 full matrices, means and optimal costs")
rng = np.random.default_rng(605)
X=rng.normal(size=(4,20000))+1j*rng.normal(size=(4,20000))
X/=np.linalg.norm(X,axis=0)
S=(abs(m.V@X)**2).sum(axis=0)/2
D=1-(abs(X).sum(axis=0)/2)**2
assert (D>=np.array([m.minimum(t) for t in S])-1e-12).all()
assert m.cap**43>.05>m.cap**44
print("PASS  20000 additional pure states (sanity check), 43 vs 44")

# Two independent pulse samples at t=1,2; rotation then a selective phase.
theta = np.array([0]+[np.arccos(1/sqrt(3))]*3)
phi = -np.array([0,0,1,2])*2*pi/3
b = np.e*theta
c = np.e*(phi-b*np.exp(-.25))
def pulse(t):
    return np.exp(-1/t**2) if t>0 else 0
def signal(t):
    return b*pulse(t)+c*pulse(t-1)
t1,t2=signal(1),signal(2)
close(signal(-1),0)
close(t1,theta)
close(t2,phi)
E=np.array([np.cos(t1),np.sin(t1)*np.exp(1j*t2)])
close(E,m.V.conjugate())
close(E.T@E.conj(),G)
for j in range(4):
    for k in range(j):
        assert np.linalg.norm(E[:,j]-E[:,k]) >= sqrt(2-2/sqrt(3))-1e-12
# Cyclic differences of integral vectors. The determinant on the zero-sum
# lattice gives the index. Check order four of the displayed generator too.
M = np.roll(np.eye(4,dtype=int),1,axis=0)-np.eye(4,dtype=int)
basis = np.vstack([np.eye(3,dtype=int),-np.ones(3,dtype=int)])
U = (M@basis)[:3]
close(basis@U,M@basis)
det=sum(U[0,k]*(U[1,(k+1)%3]*U[2,(k+2)%3]-U[1,(k+2)%3]*U[2,(k+1)%3]) for k in range(3))
assert abs(det)==4
y=np.linalg.solve(U,M[:3,0])
close(4*y,np.round(4*y))
assert all(np.max(abs(h*y-np.round(h*y)))>.2 for h in [1,2,3])
print("PASS  pulse readout and cyclic lattice obstruction")
