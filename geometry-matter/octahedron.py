"""A six-vertex wire experiment around a seventh (central) station.

Use the product of a constant-curvature 2-space and a line. Test the signed
price, an explicit feasible Euclidean placement, and the ADM energy constraint.
All lengths below are spatial geodesic distances measured at equal proper time.
"""
from itertools import product,combinations

import numpy as np
from common import save

PAIRS=((0,1),(1,2),(2,0))
AXIS=np.array([1.,2.,3.])/np.sqrt(14)
HA=.91
HC=1.18
OL=.68


def side_squared(a,b,cosine,k):
    """Stable spherical or hyperbolic haversine formula."""
    if k==0:
        return (a-b)**2+2*a*b*(1-cosine)
    root=np.sqrt(abs(k))
    sine=np.sin if k>0 else np.sinh
    arc=np.arcsin if k>0 else np.arcsinh
    d=sine(root*(a-b)/2)**2+sine(root*a)*sine(root*b)*(1-cosine)/2
    return (2*arc(np.sqrt(max(d,0.)))/root)**2


def distances(k,r,axis=AXIS,ha=HA,hc=HC):
    """Triaxial frame on the product. The component along the line is axis[i]."""
    rows=[]
    for i,j in PAIRS:
        for s,t in product((-1,1),repeat=2):
            x,y=s*axis[i],t*axis[j]
            a,b=np.sqrt(1-x*x),np.sqrt(1-y*y)
            c=-x*y/(a*b) if a*b else 0.
            d2=side_squared(a*r,b*r,c,k)
            dz2=(x-y)**2*r*r
            length=np.sqrt(d2+dz2)
            # Endpoints keep their spatial coordinates as time passes.
            rate=(ha*d2+hc*dz2)/(d2+dz2)
            rows.append([i,j,s,t,length,rate,d2,dz2])
    return np.array(rows)


def feasibility(edges,r):
    """Gram test. Replace only the three unused opposite distances by r.
    All twelve active edges then saturate their upper bounds simultaneously.
    """
    d=np.zeros((6,6))
    for i in range(3):
        d[2*i,2*i+1]=d[2*i+1,2*i]=r
    for i,j,s,t,length,*_ in edges:
        a,b=int(2*i+(s>0)),int(2*j+(t>0))
        d[a,b]=d[b,a]=length
    center=np.eye(6)-np.ones((6,6))/6
    G=-center@(d/r)**2@center/2
    vals,vec=np.linalg.eigh(G)
    assert abs(vals[0])<1.e-10 and vals[1]>.001 and np.diag(G).max()<1.
    points=r*vec[:,1:]*np.sqrt(vals[1:])
    err=np.max(abs(np.linalg.norm(points[:,None]-points[None,:],axis=-1)-d))/r
    return vals[1],np.max(np.diag(G))**.5,err


def invert(edges,r,ol=OL):
    """Use the aggregate price for scalar curvature. Use rates for shape."""
    price=sum(edges[:,4])
    scalar=72/r**2*(1-price/(12*np.sqrt(2)*r))
    avg=np.zeros(3)
    theta=np.zeros((3,3))
    for n,(i,j) in enumerate(PAIRS):
        subset=edges[(edges[:,0]==i)&(edges[:,1]==j)]
        velocity=subset[:,5]
        avg[n]=velocity.mean()
        theta[i,j]=theta[j,i]=-np.mean(subset[:,2]*subset[:,3]*velocity)
    for i in range(3):
        theta[i,i]=avg[i]+avg[i-1]-avg[(i+1)%3]
    omega=(scalar+np.trace(theta)**2-np.trace(theta@theta))/6-ol
    return price,scalar,theta,omega


def experiment(k,r,axis=AXIS,ha=HA,hc=HC):
    edges=distances(k,r,axis,ha,hc)
    ev,radius,error=feasibility(edges,r)
    price,R,theta,omega=invert(edges,r)
    truth=ha*np.eye(3)+(hc-ha)*np.outer(axis,axis)
    exact=(ha*ha+2*ha*hc+k)/3-OL
    return [k,r,price,price/(12*np.sqrt(2)*r),R,2*k,omega,exact,
            np.linalg.norm(theta-truth),ev,radius,error]


def finite_rate(edges,dt,ha=HA,hc=HC):
    def log(t):
        return np.log(np.exp(2*ha*t)*edges[:,6]+np.exp(2*hc*t)*edges[:,7])/2
    return (log(dt)-log(-dt))/(2*dt)


def main():
    table=[]
    raw=[]
    perturb=[]
    for k in (-.36,0.,.36):
        for r in (.8,.4,.2,.1,.05,.025,.0125,.00625):
            row=experiment(k,r)
            table.append(row)
            edges=distances(k,r)
            raw.extend([[k,r,*e[:6]] for e in edges])
            for eps in (0.,1.e-8,1.e-6):
                for sign in (-1,1):
                    e=edges.copy()
                    e[:,4]+=sign*eps
                    e[:,5]=finite_rate(edges,.01)
                    _,R,T,w=invert(e,r)
                    perturb.append([k,r,sign*eps,.01,R,w,w-row[7]])
    save('octahedron','kappa r price relative R_est R_exact omega_est omega_exact '
         'theta_error eig_margin radius_ratio length_error',table)
    save('edges','kappa r i j sign_i sign_j length rate',raw)
    save('resolution','kappa r length_bias time_step R_est omega_est error',perturb)


if __name__=='__main__':
    main()
