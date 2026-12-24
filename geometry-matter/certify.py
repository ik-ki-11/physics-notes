"""Finite-wavelength examples with a sign check independent of SciPy.

Use piecewise Taylor polynomials, Arb residuals, monotonic energy norms
and analytic infinite tails. Only the *radiation-limit coefficient* is
enclosed. No interval claim is made for a fitted cosmology or a Boltzmann run.
"""
from flint import arb, acb, arb_poly, ctx
from common import dump

ZERO=arb(0)
ONE=arb(1)


def shell(a,h,beta,source,gamma,state,order):
    """Return right endpoint balls and uniform defect bounds on one step.
    t=(x-a)/h, U=x B. Polynomial products use Arb, including cancellations.
    """
    g=beta**2
    gs=source**2
    c=2*gs/3
    w=[a*a+g,2*a*h,h*h]
    v,u,z,b=([state[i],h*state[i+1]] for i in (0,2,4,6))
    ux=[]
    uxx=[]
    fv=[]
    fz=[]
    for j in range(order-1):
        scale=h*h/((j+1)*(j+2))
        def osc(y):
            return sum(w[l]*y[j-l] for l in range(min(j+1,3)))
        def quotient(y,leading,f):
            k=j+1 if a.is_zero() else j
            product=sum(leading[i]*y[k-i] for i in range(k+1))
            if not a.is_zero():
                return (product-h*(f[-1] if j else 0))/a
            return product/h
        fv.append(quotient(b,b,fv))
        fz.append(quotient(u,v,fz))
        if not a.is_zero():
            ux.append((u[j]-h*(ux[-1] if j else 0))/a)
            uxx.append((ux[-1]-h*(uxx[-1] if j else 0))/a)
        v.append(-scale*osc(v))
        if a.is_zero():
            u.append(scale*c*fv[-1]/(1+gamma/((j+1)*(j+2))))
        else:
            u.append(scale*(c*fv[-1]-gamma*uxx[-1]))
        b.append(-scale*(osc(b)+(gs-g)*b[j]))
        z.append(scale*(2*g*fz[-1]-osc(z)))
    x=arb_poly([a,h])
    w2=arb_poly(w)
    V,U,Z,T=map(arb_poly,(v,u,z,b))
    def second(y):
        return y.derivative().derivative()*(1/h**2)
    def sup(y,divide=0):
        cs=y.coeffs()
        if divide and a.is_zero():
            assert all(c.is_zero() for c in cs[:divide])
            cs=cs[divide:]
        s=sum((i.abs_upper() for i in cs),ZERO)
        return (s/(h if a.is_zero() else a)**divide).upper() if divide else s.upper()
    defects=(sup(second(V)+w2*V),
             sup(x*x*second(U)+gamma*U-c*x*T*T,2),
             sup(x*(second(Z)+w2*Z)-2*g*U*V,1),
             sup(second(T)+(w2+gs-g)*T))
    return [t for y in (V,U,Z,T) for t in (y(1),y.derivative()(1)/h)],defects


def integrate(beta,source,gamma,cut,steps_per_unit=32,order=32):
    """A posteriori propagation of componentwise endpoint errors.
    Errors in v,Z use sqrt(e^2+e'^2/omega^2). U uses the decreasing-frequency energy norm when gamma is nonzero.
    """
    h=ONE/steps_per_unit
    st=[ZERO,ONE,ZERO,ZERO,ZERO,ZERO,ZERO,ONE]
    dv=du=dup=dz=db=ZERO
    for n in range(cut*steps_per_unit):
        a=n*h
        right=a+h
        lo=(a**2+beta**2).sqrt()
        hi=(right**2+beta**2).sqrt()
        low=(a**2+source**2).sqrt()
        high=(right**2+source**2).sqrt()
        vals,(rv,ru,rz,rb)=shell(a,h,beta,source,gamma,st,order)
        eb=db+h*rb/low
        st=[v.mid() for v in vals]
        jump=[(u-v).abs_upper() for u,v in zip(st,vals)]
        ev=dv+h*rv/lo
        # |v_j| <= 1/source, |v_j|/x <= high/source.
        # At x=0 both exact and polynomial data coincide.
        two_per_x=(2*high/source+(eb/a if n else high*eb))
        source_u=ru+2*source**2/3*eb*two_per_x
        ep=dup+h*source_u
        eu=du+h*ep
        eu_per_x=eu/a if n else ep
        # |G(s)| <= 1-exp(-s), so |B_j| <= x^2 * high^2/9 on [0,right].
        source_z=rz+2*beta**2*(right**2*high**2/9*ev+(1/beta+ev)*eu_per_x)
        db=(eb+jump[6]+jump[7]/high).upper()
        dv=(ev+jump[0]+jump[1]/hi).upper()
        du=(eu+jump[2]).upper()
        dup=(ep+jump[3]+gamma.sqrt()*jump[2]/right).upper()
        dz=(dz+h*source_z/lo+jump[4]+jump[5]/hi).upper()
    err=[dv,hi*dv,du,dup,dz,hi*dz,db,high*db]
    assert all(e.is_finite() and e>=0 for e in err)
    return [v+arb(0,e) for v,e in zip(st,err)],max(err)


def enclosure(beta,cut=24,steps=32,order=32,source=None,free=False,sharp_free=False):
    """Control the infinite oscillatory remainder in the Liouville coordinate."""
    x=arb(cut)
    g=beta**2
    assert x*x>3*g/2 and x>1
    if source is None:
        source=beta
    fs=arb(7)/8*(arb(4)/11)**(arb(4)/3)*arb(3044)/1000
    gamma=arb(8)/5*fs/(1+fs) if free else ZERO
    (v,p,u,d,z,e,_,_),err=integrate(beta,source,gamma,cut,steps,order)
    w=(x*x+g).sqrt()
    def exact(g):
        return arb.pi()/2*(-arb.pi()*g/4).exp()/abs(acb(arb(3)/4,g/4).gamma())**2
    I=exact(g)
    Is=exact(source**2)
    def norm(v,p):
        return w.sqrt()*v,(p+x*v/(2*w**2))/w.sqrt()
    y,yp=norm(v,p)
    f,fp=norm(z,e)
    R=arb(3)/(8*x**2)
    E=R.exp()
    B=u/x
    P=x*d-u
    tail=4*source**2/3*Is*E/x
    if free:
        nu=(gamma-ONE/4).sqrt()
        amp=(B**2+(P/x+B/2)**2/nu**2).sqrt()
        Bmax=amp+tail
        Bvar=2*gamma.sqrt()*(amp+tail/nu)
    else:
        Bmax=d+tail
        assert B>0 and P>0 and Bmax<2*B and x>beta
        # V'=dV/dt is nonpositive from this cut onward for the perfect bath.
    V=2*g*B/w**2
    r=(3*x*x-2*g)/(4*w**6)
    estimate=(1+r)*y*f+yp*fp-V*(y*y-I)/2
    # H' = r' y f - V' y^2/2. Integrate once more for y^2-I.
    er=r*(E*2*I*(f*f+fp*fp)).sqrt()+2*I*E*3*g*Bmax/(8*x**4)
    if free:
        variation=2*g/w**2*(Bvar+Bmax)
        ev=I*(E-ONE/2)*variation
        if sharp_free:
            # Integrate the oscillatory y^2-I once by parts even though V
            # is not monotone. In log x, L=B_s and L_s=F-L-gamma B.
            env=amp+tail/nu
            lmax=gamma.sqrt()*env
            lvar=tail+Bvar+2*gamma*env
            variation_dot=2*g*((2*lmax+lvar)/(x*w**3)+2*x*(2*Bmax+Bvar)/w**5)
            ev=I*E*(variation_dot/4+r*variation)
    else:
        variation=2*g*(2*(P/(x*x*w**3)+4*source**2*Is*E/(15*x**5))+4*Bmax*x/w**5)
        ev=I*E*(variation/4+r*V)
    J=estimate+arb(0,er+ev)
    def interval(z,digits=11):
        scale=10**digits
        return [int((z.lower()*scale).floor().unique_fmpz())/scale,
                int((z.upper()*scale).ceil().unique_fmpz())/scale]
    return dict(beta=float(beta),source=float(source),free=free,cut=cut,order=order,steps=steps,
                max_finite_error_upper=float(err.upper())*1.001,
                I=interval(I),J=interval(J),ratio=interval(J/I),kernel=interval(J/(I*Is)),
                shape=None if free else [interval(d)[0],interval(Bmax)[1]],
                estimate=interval(estimate),r_tail=interval(er),V_tail=interval(ev))


def main():
    ctx.prec=260
    result=[]
    for numerator in (90000,111765,111770,120000):
        row=enclosure(arb(numerator)/100000,64,32,42)
        print(row,flush=True)
        assert row['J'][0]>0 if numerator<=111765 else row['J'][1]<0
        result.append(row)
    dump('enclosures',result)
    mix=[]
    for free in (False,True):
        total=ZERO
        for i in (12,40):
            for j in (12,40):
                a=arb(i)/10
                b=arb(j)/10
                row=enclosure(a,64,32,42,b,free)
                print(i,j,free,row['kernel'],flush=True)
                if i==j:
                    assert row['J'][1]<0
                w=(3 if i==12 else 1)*(3 if j==12 else 1)
                lo,hi=row['kernel']
                # Convert outwards rounded decimal endpoints with exact decimal input.
                total+=w*arb(f'{lo:.11f}').union(arb(f'{hi:.11f}'))/16
                mix.append(row)
        assert total>0
        print('Positive 3:1 mixture',total,flush=True)
    dump('mix_bounds',mix)


if __name__=='__main__':
    main()
