"""Exact polynomial checks of exchange, the pressure coefficient and the KG source."""
import sympy as sy


def scalar_tensor(spin):
    n,L,s,f,v,h,j,r,t = sy.symbols('n L s f v h j r t')
    H = (1/s-s)/sy.sqrt(2)
    d = L-3
    K = n*n-1
    a = s*s
    Ds = -s*H
    Q0 = 2*n-1/n
    Q = Q0+(a-1)/n
    S = (Q0-n+L/(4*n))/d
    if spin==0:
        psi = -a*(n-L/(4*n)+(1-a)/(2*n)+f-3*H*v)/d
        phi = psi-a*S
        g = -a*(v+H/(2*n))
        dpsi = g-H*phi
        dphi = dpsi+2*H*a*S
        df,dv = 3*dpsi+L*v,-f/3-phi
        eg = a*(-2*d*psi**2-12*H*phi*g-6*g*g)
        ag = 4*a*(2*a*phi*(Q+2*f)+(d+3*a)*phi**2-3*g*g+6*H*a*S*g)
        er = a*a*(2*f*f/3+2*L*v*v)
        dh = dj = tx = 0
    else:
        psi = phi = dpsi = dphi = g = df = dv = er = 0
        eg = a*(L*h*h+j*j)/4
        ag = a*j*j
        dh,dj,tx = j,4*a/n-2*H*j-L*h,h
    A = -3*psi-phi
    Ap = -3*dpsi-dphi
    B = (phi-psi)*(K-L/2)+(phi-3*psi)/a-tx
    J = -B+(1/a+K-2*n*n)*A+H*Ap
    derivative = {s:Ds,f:df,v:dv,h:dh,j:dj,r:t,t:J-4*n*n*r}

    def dd(y):
        return sum(sy.diff(y,i)*q for i,q in derivative.items())

    def zero(x):
        z = sy.cancel(sy.together(x))
        if z!=0:
            raise ArithmeticError(str(z))
    if spin==0:
        zero(dd(psi)-dpsi)
        zero(dd(phi)-dphi)
        zero(J-((4*n*n+2*a)*psi-4*H*g+(-1+(4-L/2)*a-3*a*a)*S))
    else:
        zero(J-h)
        zero(dd(eg)+H*(2*eg+ag)-2*a*a*j/n)
    kin = 2*(H*H-n*n)*r-2*H*t+(H*H-n*n)*A-(H*H+n*n)*phi
    grad = 2*K*r-psi*(K-L/2)-tx
    pot = (2*r-3*psi)/a
    em = 2*a*a*(kin+grad+pot)/n
    pm = 2*a*a*(kin-grad/3-pot)/n
    total = eg+em+er
    pressure = (ag-eg)/3+pm+er/3
    zero(dd(total)+3*H*(total+pressure))
    # At s=0 the coefficient of the first derivative of the energy is C3.
    # h'=O(s) for tensor modes. The phase-space functions are regular.
    e2 = sy.cancel(total/a)
    v0 = (6*r/n if spin==0 else 6*r/n+L*h*h/4)
    v1 = -8*sy.sqrt(2)*t/n
    if spin==0:
        v1 -= 8*(3*v/(sy.sqrt(2)*d))/n
    zero(e2.subs({s:0,j:0})-v0)
    zero(sy.cancel((dd(e2)/Ds).subs(j,s*sy.Symbol("j0"))).subs(s,0)-v1)


def bianchi():
    u,h,b,z,Y,q,C,Cb,lam,lb,n,eps,rad,mu = sy.symbols(
        'u h b z Y q C Cb lam lb n eps rad mu')
    T = (q-h*Y)**2+n*n/Y**2
    D = (T+(mu*mu*u*u+lam)*Y*Y)/(2*n*n*u**4)
    P = (T-(mu*mu*u*u+lam/3)*Y*Y)/(2*n*n*u**4)
    U = u*u-C-z*z/4+eps*u*u*(D-3*P)/2
    velocities = {u:u*h,h:U-h*h,b:z,C:Cb*z,lam:lb*z,
                  z:2*Cb-eps*lb*Y**2/(n*n*u*u)-2*h*z,
                  Y:q,q:(U-mu*mu*u*u-lam)*Y+n*n/Y**3}
    # Friedmann residual decays as u^(-4) under trace-only evolution.
    constraint = (h/u)**2-sy.Rational(1,2)-rad/(2*u**4)-eps*D-(z*z/4-C)/u**2
    test = sum(sy.diff(constraint,i)*v for i,v in velocities.items())+4*h*constraint
    if sy.cancel(test)!=0:
        raise ArithmeticError("Constraint propagation")


if __name__=='__main__':
    scalar_tensor(0)
    scalar_tensor(2)
    bianchi()
    print("All symbolic residuals vanish.")
