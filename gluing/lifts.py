"""Polynomial equations versus congruences on the fixed tick-two alphabet."""

from itertools import combinations_with_replacement
from math import comb, gcd, prod
from random import Random

from flint import fmpz_mat as Z
from flint import nmod_mat as F

from model import TABLES, join, records, save

PRIMES = (2, 3, 5, 7, 11, 17, 79)
FIELD = 1000003


def monomials(points, d):
    slots = list(combinations_with_replacement(range(4), d))
    return [[prod(v[i] for i in term) for term in slots] for v in [(1, *p) for p in points]]


def survivors(real, candidates, p):
    """Take a full basis of mod-p equations. All nullspace columns are used."""
    u, k = F(real, p).nullspace()
    good = [i for i, v in enumerate((F(candidates, p) * u).tolist()) if not any(v)]
    return u, k, good


def residual(real, primes):
    # The full determinantal divisor divides every nonzero maximal minor.
    # Row sampling only accelerates the proof. An inconclusive gcd aborts.
    n, m = len(real), len(real[0])
    rng = Random(777)
    g = 0
    for _ in range(8):
        g = gcd(g, int(Z(rng.sample(real, m)).det()))
        if not g:
            continue
        for p in primes:
            while g % p == 0:
                g //= p
        if g == 1:
            return
    for q in range(2, 600):
        if g and g % q == 0:
            assert F(real, q).rank() == m
            while g % q == 0:
                g //= q
    if g != 1:
        raise ArithmeticError((n, m, "unresolved minor gcd", g))


def saturate(d, real, fake, labels, rejected):
    stats = []
    for p in PRIMES:
        depth = exponent = 0
        while labels:
            u, k, keep = survivors(real, fake, p)
            if not k:
                break
            depth += 1
            exponent += k
            for i in set(range(len(labels))) - set(keep):
                rejected[labels[i]] = (d, p, depth)
            labels = [labels[i] for i in keep]
            fake = [fake[i] for i in keep]
            if not labels:
                break
            # k independent relations with an identity block at their pivots.
            r, rank = u.transpose().rref()
            assert rank == k
            relations = [list(map(int, row)) for row in r.tolist()[:k]]
            pivots = [next(i for i, x in enumerate(v) if x) for v in relations]
            a = real + fake
            terms = (Z(a) * Z(relations).transpose()).tolist()
            for row, values in zip(a, terms, strict=True):
                for col, value in zip(pivots, values, strict=True):
                    q, rem = divmod(int(value), p)
                    assert rem == 0
                    row[col] = q
        if exponent:
            stats.append((d, p, depth, exponent, len(labels), int(bool(labels))))
        if not labels:
            break
    return labels, stats


def run(folder=TABLES):
    actual = sorted(set(records(2)))
    ghosts = sorted(join(actual) - set(actual))
    alive = ghosts
    n = len(actual)
    tests, primes, rejected = [], [], {}
    for d in range(1, 11):
        rows = monomials(actual + ghosts, d)
        real, fake = rows[:n], rows[n:]
        width = comb(d + 3, 3)
        _, k, keep = survivors(real, fake, FIELD)
        rank = width - k
        assert rank == min(n, width)
        assert len(keep) == (348 if d < 10 else 0)
        if alive:
            if d <= 8:
                residual(real, PRIMES)
            alive, stats = saturate(
                d, real, [fake[ghosts.index(t)] for t in alive], alive, rejected
            )
            primes.extend(stats)
            if d == 8:
                assert alive == [(40, 0, 40), (80, 0, 0), (120, -40, 40)]
        tests.append((d, width, rank, len(keep), len(alive)))
        print("degree, width, rank, real survivors, integer survivors", *tests[-1], flush=True)
    assert [r[-1] for r in tests] == [138, 138, 138, 134, 88, 12, 3, 3, 0, 0]
    save(folder, "degrees", "degree width rank real_left integer_left", tests)
    save(
        folder,
        "places",
        "degree prime rounds index_exponent_so_far survivors finished_prime",
        primes,
    )
    save(
        folder,
        "first_test",
        "x y z first_degree rejecting_prime round_at_prime",
        [(*g, *rejected[g]) for g in ghosts],
    )


if __name__ == "__main__":
    run()
