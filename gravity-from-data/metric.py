"""Local Fisher geometry of distance predictions and explicit linear combinations."""
import numpy as np
from scipy.linalg import solve_triangular

from observations import load, save
from histories import Problem, X, predict


def derivative(d,theta):
    """Complex-step Jacobian of the original distances at nonzero p and n; flat geometry."""
    xx = np.log1p(d.z)
    roots,weights = np.polynomial.legendre.leggauss(112)
    nodes = xx[:,None]*(roots+1)/2
    def mu(v):
        p,n,T,logL = v
        amp = np.expm1(p*T)/np.expm1(n*X)
        def u(x):
            return np.exp(logL-np.log1p(amp*np.expm1(n*x))/p)
        m = xx/2 * np.sum(weights * np.exp(nodes) * u(nodes),axis=1)
        h = u(xx)
        return np.select([d.kind=="DH",d.kind=="DM"],[h,m],np.exp(np.log(d.z*m*m*h)/3))
    def real(v):
        return predict(d.z,d.kind,v[:3],np.exp(v[3]),order=80)
    assert np.allclose(mu(theta),real(theta),rtol=1e-12)
    D = np.column_stack([mu(theta+1j*1e-20*v).imag/1e-20 for v in np.eye(4)])
    test = np.column_stack([(real(theta-2*v)-8*real(theta-v)+8*real(theta+v)-real(theta+2*v))
                            /.0012 for v in np.eye(4)*.0001])
    assert np.max(abs(test-D))<2e-8
    return D,mu(theta)


def project(J,ix):
    U,R = np.linalg.qr(J[:,ix])
    assert np.min(abs(np.diag(R)))>1e-7
    return np.eye(len(J))-U@U.T


def run(d):
    a = Problem(d)
    Lc = np.linalg.cholesky(d.C)
    results,weights = [],[]
    for name,best in [("fixed23",a.fit(p=2,n=3)),("free",a.fit()),("n3",a.fit(n=3))]:
        theta = np.array([*best.theta,np.log(best.L)])
        D,mu = derivative(d,theta)
        J = solve_triangular(Lc,D,lower=True)
        shape = project(J,[2,3])@J[:,:2]
        G = shape.T@shape
        lam = np.linalg.eigvalsh(G)
        inv = np.linalg.inv(G)
        cosine = G[0,1]/np.sqrt(G[0,0]*G[1,1])
        sigma_known = 1/np.sqrt(G[0,0])
        sigma_free = np.sqrt(inv[0,0])
        assert np.allclose(inv,np.linalg.inv(J.T@J)[:2,:2],atol=1e-10)
        score=[]
        for tag,ix in [("fixed_n",[2,3]),("free_n",[1,2,3])]:
            z = project(J,ix)@J[:,0]
            w = solve_triangular(Lc.T,z/np.linalg.norm(z),lower=False)
            assert np.isclose(w@d.C@w,1.)
            assert np.max(abs(w@D[:,ix]))<5e-10
            assert np.isclose(w@D[:,0],1/(sigma_known if tag=="fixed_n" else sigma_free))
            score.append(w@(d.y-mu))
            for j in range(len(d.y)):
                weights.append((name,tag,j+1,d.z[j],d.kind[j],mu[j],w[j],
                                w[j]*(d.y[j]-mu[j]), *D[j]))
        results.append((name,G[0,0],G[0,1],G[1,1],cosine,*lam,sigma_known,sigma_free,
                        sigma_free/sigma_known,1-cosine**2,*score))
    # On a pure power, p->p+d, n->n+(T/X)d leaves every reading invariant.
    dp,_ = derivative(d,np.array([1.2,1.2*.8,X*.8,np.log(30.)]))
    assert np.max(abs(dp[:,0]+.8*dp[:,1])) < 1e-12
    save("metric.csv","anchor Gpp Gpn Gnn cosine eigen_small eigen_large sigma_fixed_n "
         "sigma_free_n ratio info_left Z_fixed_n Z_free_n",results)
    save("contrasts.csv","anchor test row z observable mu weight contribution "
         "d_p d_n d_T d_logL",weights)


if __name__=="__main__":
    run(load())
