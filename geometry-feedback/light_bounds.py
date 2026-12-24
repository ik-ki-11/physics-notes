"""Independent sky coefficients from analytic path moments in real balls.

This file imports neither optics.py nor optical_series.py. The only spatial
kernel used is the k=2 tensor line from enclosure.py. Scope: z in (0,0.7],
mR=1, observation at u=2. Integration uses explicit polynomial primitives
with a logarithm for the -1 power. All values refer to the quadratic limit.
"""
import json
from math import comb
from flint import arb as R,arb_poly as Poly,ctx

from enclosure import (PREC,DEG,ROOT,S,A,check,calculate,tensor_series,compact,inflate)

ORDER=96


def path_integral(p,a,b,k):
    """Integrate p(x) [sqrt(2)/(x(2-x))]^k, for k=1 or 3."""
    check(k in (1,3) and a>R('0.149') and a<b and b==R(1)/2,'Optical interval')
    size=sum(abs(u)*R(2)**(-i) for i,u in enumerate(p.coeffs()))
    check(size<10**6,'Optical polynomial norm')
    inv=Poly([R(comb(j+k-1,k-1))/R(2)**(j+k) for j in range(ORDER)])
    q=p*inv
    res=R(0)
    for j in range(k):
        if j==k-1:
            res+=q[j]*(b/a).log()
        else:
            power=j+1-k
            res+=q[j]*(b**power-a**power)/power
    base=Poly(q.coeffs()[k:]).integral()
    res=(res+base(b)-base(a))*R(2).sqrt()**k
    # Ratio of terms of the positive (2-x)^(-k) tail is <1/2.
    trunc=2*R(comb(ORDER+k-1,k-1))*R(4)**(-ORDER)/R(2)**k
    check(size*trunc< R('1e-36'),'Rational tail')
    # 1e-28 covers supplied integrand numerator truncations, incl. B^2.
    return res+R(0,((b-a)*(R(2).sqrt()/a)**k*(size*trunc+R('1e-28'))).upper())


def point(z):
    with ctx.workprec(PREC):
        red=R(z)
        check(0<red and red<R('0.701'),'Redshift range')
        u=2/(1+red)
        a,b=1-1/u,R(1)/2
        unit=R(3)
        radii=[(R(21)/20)**j for j in range(DEG+5)]
        Y=calculate(unit,2,2,radii)[0]*(R(4)/9)
        B=tensor_series(unit,8)[2]*(-R(2)/3)
        E,O=inflate(B(a)),inflate(B(b))
        derivative=inflate((1-a)*B.derivative()(a))
        G=R(2).sqrt()/(u-1/u)
        Gp=-G*(u*u+1)/(u*u-1)
        chi=((b*(2-a))/(a*(2-b))).log()/R(2).sqrt()
        C=chi.cot()
        I=path_integral(B,a,b,1)
        J=path_integral(B*B,a,b,1)
        volume=-C*path_integral(A*Y,a,b,3)/2

        def angular(t):
            # t = xi^2. V=log(u_e/u_*), T=phase, L=(1-c^2)*twist.
            q=(1-3*t)/2
            d=9*t*(1-t)/4
            r=(1+3*t)/2
            c1=3*O*t*(1-t)
            v=q*(E-O)
            v2=q*derivative*v+d*(E-O)**2
            t1=r*I-G*v
            t2=(r*r/2-d)*J+3*c1*I/2-r*G*E*v-G*v2-Gp*v*v/2
            l=-3*(1-t)*I
            l2=(1-t)*((3-27*t/2)*J+3*G*E*v)+3*c1*I
            f=3*v/2+2*q*O+(t1+l/2)*C
            g=3*v2/2-2*d*O**2+(t2+l2/2)*C
            g-=(1+C**2)*(t1*t1+l*t1)/2+C*C*l*l/4
            return f,g+f*f/2,f*f

        values=[angular(t) for t in (R(0),R(1)/2,R(1))]
        m,shape,variance=[(6*x+8*y+v)/15 for x,y,v in zip(*values)]
        check(m.contains(0),'Linear quadrupole')
        check(variance>0,'Positive directional dispersion')
        out=dict(z=red,chi=chi,I1=I,I2=J,Cmatch=volume,Csky=volume+shape,
                 gap=shape,rms1=variance.sqrt())
        return {k:compact(v,18) for k,v in out.items()}


def certify():
    result=[point(s) for s in ('0.3','0.6','0.6343710917118','0.6343710917119','0.7')]
    with ctx.workprec(PREC):
        check(R(result[2]['gap'])>0 and R(result[3]['gap'])<0,'Optical sign bracket')
        full=point('0.63437109171185 +/- 5.1e-14')
        check(R(full['rms1'])>R('0.03376'),'Directional signal survives')
        result.append(full)
    return result


if __name__=='__main__':
    raw=json.dumps(certify(),indent=2)+'\n'
    (ROOT/'data'/'light_bounds.json').write_text(raw)
    print(raw)
