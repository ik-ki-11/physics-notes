"""Joint identification from the first 12 frames only, for continuous angles.

This is the slow exact pass. Each candidate has an arbitrary 36-vector
at tick 5. We use integer interpolation and the common factors of minors,
without optimising over a grid of possible turn angles. All coefficients
are integers. One input unit is an arbitrary common scale for the movie.
"""
from flint import fmpz_mat, fmpz_poly as Poly
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import csv, time
from certificate import all_p, sensor, lab
from store import emit, RAW, TAB

DEGREE = 216  # 2*3*(5+4+3+2+1+0+1+2+3+4+5+6)


def numerator(p, u):
    """D U(u), where D=1+u^2, u=tan(theta/2)."""
    a = [[0] * 36 for _ in range(36)]
    for x in range(9):
        for sign, off in [(1, 0), (-1, 18)]:
            y = (x + sign) % 9
            z = p.index((p[x] + sign) % 9)
            a[off + y][off + x], a[off + y][off + x + 9] = 1 - u * u, -2 * u
            a[off + z + 9][off + x], a[off + z + 9][off + x + 9] = 2 * u, 1 - u * u
    return fmpz_mat(a)


def augmented(T, D, y):
    """Read backwards by transpose for 5 steps, forwards for 6.
    At signed displacement j multiply the whole row by D**abs(j).
    A common factor 2 at the sensors is absorbed in the unknown state.
    """
    a = b = sensor()
    M = a.tolist()
    tr = T.transpose()
    for k in range(1, 7):
        a = a * T
        M.extend(a.tolist())
        if k <= 5:
            b = b * tr
            M[:0] = b.tolist()
    for i, row in enumerate(M):
        row.append(int(y[i]) * D ** abs(i // 3 - 5))
    return M


def pivots(A):
    rows = A.rref()[0].tolist()
    return [next(i for i, v in enumerate(row) if v) for row in rows if any(row)]


def interpolate(values, lo):
    """Newton interpolation on consecutive integers in the monomial basis."""
    a = list(values)
    terms = []
    factorial = 1
    while a:
        assert a[0] % factorial == 0
        terms.append(a[0] // factorial)
        factorial *= len(terms)
        a = [b - c for b, c in zip(a[1:], a)]
    poly = Poly([])
    for i in reversed(range(len(terms))):
        poly = poly * Poly([-lo - i, 1]) + terms[i]
    return poly


def examine(job):
    p, y = job
    # This fixed rational evaluation just chooses a basis of rows and
    # columns. It imposes no bound or grid on the unknown continuous turn.
    ref = augmented(numerator(p, 2), 5, y)
    B = fmpz_mat([row[:-1] for row in ref])
    I = pivots(B.transpose())
    J = pivots(B)
    E = [i for i in range(36) if i not in I]
    r = len(I)
    assert len(J) == r and r <= 34
    values = [[] for _ in E]
    low = -DEGREE // 2
    for u in range(low, low + DEGREE + 1):
        M = augmented(numerator(p, u), 1 + u * u, y)
        # Two opposite, spatially uniform packets always cancel.
        # When r<34, certify that every larger minor vanishes identically
        # by checking rank at more points than its degree bound.
        if r < 34:
            assert fmpz_mat([row[:-1] for row in M]).rank() <= r, (p, u, r)
        A = [[M[k][j] for j in J] + [M[k][-1]] for k in I + E]
        for idx in range(len(E)):
            values[idx].append(fmpz_mat(A[:r] + [A[r + idx]]).det())
    G = Poly([])
    for v in values:
        H = interpolate(v, low)
        assert H.degree() <= DEGREE and H(1) == v[1 - low] and H(-100) == v[-100 - low]
        G = G.gcd(H)
    assert not G.is_zero()
    factors = sorted((tuple(map(int, f.coeffs())), int(k)) for f, k in G.factor()[1])
    return lab(p), r, int(G.degree()), factors


def input_series(folder):
    with (folder / "counts.csv").open() as f:
        rows = list(csv.reader(f))[1:]
    assert len(rows) == 12 and [int(r[0]) for r in rows] == list(range(12))
    return tuple(int(x) for row in rows for x in row[1:])


def sweep(folder=RAW, out=TAB, workers=3):
    y = input_series(folder)
    start = time.monotonic()
    jobs = [(p, y) for p in all_p()]
    rows = []
    with ProcessPoolExecutor(max_workers=workers) as pool:
        for i, row in enumerate(pool.map(examine, jobs, chunksize=2), 1):
            rows.append(row)
            if i % 60 == 0:
                print(i, "of 720, seconds", round(time.monotonic() - start), flush=True)
    ids = sorted(set(f for *_, group in rows for f, k in group))
    emit(
        out,
        "minor_factors",
        "id coefficients",
        [[i, " ".join(str(c) for c in f)] for i, f in enumerate(ids)],
    )
    emit(
        out,
        "minors",
        "pairing rank_bound degree factors",
        [
            [name, r, d, " ".join(str(ids.index(f)) + "^" + str(k) for f, k in group)]
            for name, r, d, group in rows
        ],
    )
    print("Distinct factors", len(ids))


if __name__ == "__main__":
    import argparse

    if not __debug__:
        raise RuntimeError("Do not disable assertions.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workers", type=int, default=3)
    parser.add_argument("--output", type=Path, default=TAB)
    args = parser.parse_args()
    sweep(RAW, args.output, args.workers)
