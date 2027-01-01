"""Finite four-path model. Columns carry amplitudes. No gravitational data."""
from pathlib import Path
from math import sqrt, pi, sin, cos, acos
import csv
import numpy as np

HERE = Path(__file__).resolve().parent
a, theta = 1/sqrt(3), pi/12
star = sqrt(3)/2
cap = (2 + sqrt(3))/4
omega = np.exp(2j*pi/3)
V = np.array([[1, a, a, a], [0, sqrt(2)*a, sqrt(2)*a*omega, sqrt(2)*a*omega**2]])
G = V.conj().T @ V
I = np.eye(4)
P = G/2
Z = np.round(sqrt(3)*G+(1-sqrt(3))*I)
# Z = sqrt(3) G + (1 - sqrt(3)) I. The matrices below store four unit columns.
F = Z/2
A = G/sqrt(2)
B = (G-2*I)/sqrt(2)
J = np.ones((4,4))
H = a*J + (1-a)*I

def target(v):
    return (v*G+(1-v)*I)/4

def through(rho):
    return float(np.trace(P@rho).real)

def defect(x):
    return 1-(np.abs(x).sum()/2)**2

def minimum(s):
    """Lower bound from the score alone. Attained along the target line, s >= 1/2."""
    if s <= cap:
        return 0.0
    return (sqrt(s*(1-cap))-sqrt((1-s)*cap))**2

def ensemble(v):
    """Unit vectors as columns and their probabilities. Valid for 0 <= v <= 1."""
    if not 0 <= v <= 1:
        raise ValueError("visibility")
    if v <= star:
        # Identity/4 from the four rows of a real Hadamard matrix.
        t = v/star
        W = np.kron([[1,1],[1,-1]], [[1,1],[1,-1]]) / 2
        return np.column_stack([F, W]), np.repeat([t/4, (1-t)/4], 4)
    s = (1+v)/2
    return sqrt(s)*A + sqrt(1-s)*B, np.full(4, .25)

def batch_error(n):
    """Squared Frobenius error among N equal-weight *saturating* trials."""
    r = n % 4
    return 3*r*(4-r)/(16*n*n)

def save(name, header, rows):
    with (HERE/"tables"/name).open("w", encoding="utf-8", newline="") as h:
        w = csv.writer(h, lineterminator="\n")
        w.writerow(header)
        for row in rows:
            w.writerow([format(x, ".15g") if isinstance(x, float) else x for x in row])

if __name__ == "__main__":
    (HERE/"tables").mkdir(exist_ok=True)
    def records():
        for v in sorted({i/1000 for i in range(1001)} | {star}):
            X, w = ensemble(v)
            err = np.max(np.abs((X*w)@X.conj().T-target(v)))
            assert err < 1e-13
            s = (1+v)/2
            yield [v, s, minimum(s), "yes" if v <= star else "no"]
    save("visibility.csv", ["v","pass","min_mean_defect","flat_mixture"], records())
    save("masks.csv", ["mask","phase_1","phase_2","phase_3","phase_4"],
         ([k+1]+[int(round(np.angle(z)*2/pi))%4 for z in F[:,k]] for k in range(4)))
    save("batches.csv", ["N","N_mod_4","min_squared_F_error_at_cap"],
         ([n,n%4,batch_error(n)] for n in range(1,101)))
    print("Wrote 1002 visibilities, 4 masks and 100 batch sizes.")
