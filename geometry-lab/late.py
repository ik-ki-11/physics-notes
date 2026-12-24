"""Future limits on the particular mR=1 expanding branch of the notes.

This independent calculation does not extrapolate the u<=8 evolution table.
The endpoint of a TT response is obtained from an Abel-regularised Wronskian
identity. The complex integral is evaluated with a geometric tail enclosure.
"""
import json
from pathlib import Path
from flint import acb, arb as R, ctx

TERMS = 120


def transform(q, terms=TERMS):
    """Integral of z^(-i q/2)/(1+z) on [0,1], with a rigorous complex tail."""
    z = acb(1,-q/2)
    term = 1/(2*z)
    total = term
    for n in range(1,terms):
        term = term*n/(2*(z+n))
        total += term
    error = R(0,R(2)**(-terms)/(terms+1))
    return total+acb(error,error)


def frozen(ell, s, nu=0):
    """Limit of the full TT amplitude, including the carrier, per angular overlap."""
    if ell < 2 or s <= 0:
        raise ValueError("Use a physical TT harmonic and positive s.")
    omega = R(2*ell*(ell+2)).sqrt()
    beta = R(2).sqrt()*nu
    if nu**2 == ell*(ell+2):
        raise ValueError("The past boundary would be resonant.")
    return 8/(s*(1+omega**2))*(acb(1,beta)/(omega**2-beta**2)
                                +(transform(beta+omega)+transform(beta-omega))/2)


def degenerate_ratio(a):
    """h_infinity / h_static for degree 2a. The ratio is independent of s."""
    return frozen(2*a,R(1)).real*(a*(a+1))


def ultraviolet_coefficients(last=2047, k=4):
    """Two asymptotic coefficients with the late limit taken first.

    For odd gaps delta>last integrate the transform six times by parts.
    Replace R(sqrt(2)*delta) by (delta^-2+delta^-4)/2 and enclose the
    *difference of squared moduli*. See Sections 27I-27K.
    """
    if last < 3 or last % 2 != 1 or k < 2:
        raise ValueError("Use an odd last gap >= 3 and k >= 2.")

    def kernel(delta):
        q = R(2).sqrt()*delta
        return transform(q)-acb(0,1/q)

    head = R(0)
    for delta in range(3,last+1,2):
        head += (delta**2-1)*abs(kernel(delta))**2/30

    def odd_tail(power):
        all_odd = (1-R(2)**(-power))*R(power).zeta()
        return all_odd-sum(R(d)**(-power) for d in range(1,last+1,2))

    estimate = (odd_tail(2)+odd_tail(4)-odd_tail(6)-odd_tail(8))/120
    error = R(964)/(150*last**5)
    asymptote = R.pi().sqrt()/4*(head+estimate+R(0,error))
    a = k+1
    coefficient = sum(((a*a-(m+1)**2)*(a*a-(m-1)**2))*abs(kernel(a-m))**2
                      for m in range(2-k,k-1,2))/(a*a)
    if not (asymptote > 0 and coefficient > 0):
        raise ArithmeticError("Positive late high-frequency limits expected.")
    return {"last_odd_gap":last, "vacuum_tau_cubed":asymptote.str(19),
            "occupied_degree":k, "excess_log":coefficient.str(24)}


def late_result():
    """Bounds on u^2 E/(N x) for the equal-energy filter and on u^2 E for one line."""
    with ctx.workprec(200):
        out = {"precision_bits":ctx.prec, "terms":TERMS,
               "short_clock":ultraviolet_coefficients()}
        shape = []
        for a in range(1,1025):
            ratio = degenerate_ratio(a)
            if not 1 < ratio*(1+8*a*(a+1)) < 3:
                raise ArithmeticError("Analytic bound on the frozen TT mode failed.")
            shape.append(R(2)/(2*a+1)*ratio**2)
        for k in [2,4,556,1024]:
            x = R((k+1)**2)
            pieces = [(1-a*a/x)*(1-(a+1)**2/x)*shape[a-1] for a in range(1,k)]
            value = sum(pieces)
            out[f"k{k}"] = {"scaled_limit":value.str(24),
                             "fraction_ell2":(pieces[0]/value).str(24)}
            if k==1024 and not R(".01176087417785") < value < R(".01176087417786"):
                raise ArithmeticError("Check the three-particle endpoint.")
        # The infinite-k limit of the coefficients after taking the future limit.
        # For each a the weight without the two factors (1-a^2/x) is <9/(64 a^5).
        tail = R(9)/(256*len(shape)**4)
        out["limit_after_k_to_infinity"] = (sum(shape)+R(tail/2,tail/2)).str(18)
        line = frozen(6,R(45).sqrt(),4)
        value = R(23760)/7*12*abs(line)**2
        if not R(".01645174301710") < value < R(".01645174301711"):
            raise ArithmeticError("Check the pressureless line endpoint.")
        out["line_4_8"] = {"real":line.real.str(24),"imag":line.imag.str(24),
                            "unscaled_limit":value.str(24)}
        return out


def save():
    path = Path(__file__).resolve().parent/"data"
    path.mkdir(exist_ok=True)
    results = json.dumps(late_result(),indent=2,sort_keys=True)+"\n"
    (path/"late.json").write_text(results,encoding="utf-8")
    return results


if __name__ == "__main__":
    print(save(),end="")
