"""Enclose the two sides of the aperture transition using interval Taylor bounds.

No root finder or quadrature rule enters this check. All decimal inputs are
read as intervals. The direction is a proposed support vector. It need not
be an exact stationary point.
"""
from mpmath import iv
from blind import DECIMALS

# One common direction suffices on both sides. Its arbitrary magnitude is
# retained because the lower bound uses the completed-square inequality.
TRIAL=[
    ["0.019462907","0.000778228","0.044249125","0.000913251"],
    ["0.029587282","0.001007484","0.052798489","0.000991453"]]


def times(x,y):
    return (x[0]*y[0]-x[1]*y[1],x[0]*y[1]+x[1]*y[0])


def setup():
    M,G,r,ae,am=map(iv.mpf,DECIMALS)
    s=iv.sqrt(M*M+G*G)
    eta=(M/s,G/s)
    def legs(a):
        t=a/(1+iv.sqrt(1-a*a))*M/(s+G)
        l,b=iv.sqrt((1+a)/(1+t*t)),iv.sqrt((1-a)/(1+t*t))
        return ((l,l*t),(-b,b*t))
    e,m=legs(ae),legs(am)
    coef=[]
    for h in range(2):
        buf=[]
        for t in range(2):
            a,b=times(e[h],m[h^t])
            buf.append(times(eta,(1+iv.sqrt(r)*a,iv.sqrt(r)*b)))
        coef.append(buf)
    return eta,coef


def series(z,c,d,n):
    """Scaled z-derivatives up to n at a point *or* on an interval."""
    def add(x,y):
        return [u+v for u,v in zip(x,y)]
    def scale(x,t):
        return [t*u for u in x]
    def mul(x,y):
        return [sum(x[j]*y[i-j] for j in range(i+1)) for i in range(n+1)]
    def div(x,y):
        assert y[0]>0
        result=[]
        for i in range(n+1):
            result.append((x[i]-sum(y[j]*result[i-j] for j in range(1,i+1)))/y[0])
        return result
    def sqrt(x):
        assert x[0]>0
        result=[iv.sqrt(x[0])]
        for i in range(1,n+1):
            result.append((x[i]-sum(result[j]*result[i-j] for j in range(1,i)))/
                          (2*result[0]))
        return result
    q=[scale([(1+t*z)**2,2*(t+z),iv.mpf(1)]+[0]*(n-2),iv.mpf(3)/32)
       for t in (1,-1)]
    Q=add(*q)
    qq=mul(*q)
    def statistics(v):
        centre=div(add(*(scale(q[i],v[i][0]) for i in (0,1))),Q)
        N=add(scale(qq,(v[0][0]-v[1][0])**2),
              mul(Q,add(*(scale(q[i],v[i][1]**2) for i in (0,1)))))
        return centre,N
    b,Nc=statistics(c)
    h,Nd=statistics(d)
    ratio=sqrt(div(Nc,Nd))
    x=add(b,scale(mul(ratio,h),-1))
    vals=[]
    for j in (0,1):
        a=mul(q[j],ratio)
        vals.extend([add(mul(q[j],x),scale(a,d[j][0])),scale(a,d[j][1])])
    return vals


def verify_one(bound,panels=80,order=12):
    eta,C=setup()
    K=sum(a*a+b*b for row in C for a,b in row)/4
    a=iv.mpf(bound)
    width=a/panels
    inside=(3*a+a**3)/16
    outside=iv.mpf(1)/4-inside
    low=4*inside*K
    high=low
    for h in range(2):
        c=C[h]
        raw=list(map(iv.mpf,TRIAL[h]))
        d=[raw[:2],raw[2:]]
        total=[iv.mpf(0) for _ in range(4)]
        for j in range(panels):
            mid=(2*j+1-panels)*width
            box=mid+iv.mpf([-1,1])*width
            centre=series(mid,c,d,order)
            enclosure=series(box,c,d,order)
            for k in range(4):
                val=sum(centre[k][i]*width**i/(i+1) for i in range(0,order,2))
                val+=enclosure[k][order]*width**order/(order+1)
                total[k]+=2*width*val
        for i,v in enumerate(total):
            r=eta[i%2]/4-v
            low+=(2*r*raw[i]-raw[i]**2)/outside
            high+=r*r/outside
    return K,low,high,K-high,K-low


def verify(put=None):
    save=iv.dps
    try:
        iv.dps=35
        result=[]
        for edge in ("0.897491","0.897493"):
            v=verify_one(edge)
            if edge=="0.897491":
                assert v[3]>iv.mpf("0.0000004")
            else:
                assert v[4]<iv.mpf("-0.0000005")
            # Save outward-rounded diagnostics on a 10^-11 reporting grid.
            import math
            result.append([edge,math.floor(float(v[3].a)*1.e11-1)/1.e11,
                           math.ceil(float(v[4].b)*1.e11+1)/1.e11])
        if put:
            put("enclosure","aperture spare_min spare_max",result)
        return result
    finally:
        iv.dps=save


if __name__=="__main__":
    print(verify())
