"""Exact worst-case message alphabets. All inputs here are counts of real triples."""

from counts import cost
from model import TABLES, save


def fibres(size):
    """For fixed sum s, the most even split maximizes the clipped rectangle."""
    for s in range(size // 3 + 1):
        m, n = (s + 1) // 2, s // 2
        d = size - 3 * s
        if d < m:
            break
        t = max(0, s - d)
        yield (m + 1) * (n + 1) - t * (t + 1) // 2, m, n, d


def section(radius, n):
    # For n >= 0 the right endpoint has m >= 0. At m < 0 the cost
    # is the larger of 4|m|+3n and 3|m|+4n.
    return -min((radius - 3 * n) // 4, (radius - 4 * n) // 3), radius // 4 - n


def ball(radius):
    return 2 * sum(r - l + 1 for l, r in (section(radius, n) for n in range(radius // 4 + 1))) - (
        2 * (radius // 4) + 1
    )


def witness(size, a, b, c):
    """Find a short nonzero vector in <(a,0),(b,c)>."""
    if 4 * a <= size:
        return a, 0
    for n in range(c, size // 4 + 1, c):
        l, r = section(size, n)
        m = l + (b * (n // c) - l) % a
        if m <= r:
            assert cost(m, n) <= size
            return m, n
    return None


def run(folder=TABLES):
    size = 400
    f = list(fibres(size))
    assert max(f) == (2678, 52, 51, 91)
    assert sum(i + j <= 91 for i in range(53) for j in range(52)) == 2678
    save(folder, "fibres", "width_sum M K D max_count", [(m + n, m, n, d, t) for t, m, n, d in f])
    for radius in [200, 400]:
        pts = [
            (m, n)
            for m in range(-radius // 4, radius // 4 + 1)
            for n in range(-radius // 4, radius // 4 + 1)
            if cost(m, n) <= radius
        ]
        assert len(pts) == ball(radius)
    lower = ball(200)
    assert lower == 5423
    # Each kernel lattice has this unique triangular form. When 4a<=size,
    # the first generator already proves failure, for every b.
    rows = []
    for index in range(lower, 5430):
        for c in range(1, index + 1):
            if index % c:
                continue
            a = index // c
            for b in range(a if 4 * a > size else 1):
                m, n = witness(size, a, b, c)
                rows.append((index, a, b if 4 * a > size else "*", c, m, n))
    save(folder, "short_vectors", "index a b c m n", rows)
    assert witness(size, 1810, 1600, 3) is None
    assert all((3 * m - 1600 * n) % 5430 for m, n in pts if m or n)
    assert cost(-80, 27) == 401 and (-80 * 3 - 27 * 1600) % 5430 == 0
    # A fixed family of cubic residues, not an optimum over all checksums.
    a, b = 22515409399, 2682625199
    assert (
        max(((a * m - b * n) & -(a * m - b * n)).bit_length() - 1 for m, n in pts if m or n) == 19
    )
    assert (-26 * a - 54 * b) % 2**19 == 0
    compare = []
    for N in range(1, 861):
        F = max(fibres(N))[0]
        C = ball(N // 2)
        compare.append((N, F, C, (F - 1).bit_length(), (C - 1).bit_length()))
    assert max(N for N, F, C, *_ in compare if C <= 2 * F) == 463
    assert 465 * (860 - 8) ** 2 > 448 * (860 + 8) ** 2
    save(folder, "budgets", "N max_fibre clique bits lower_bits_additive", compare)
    print("400 trials, exact alphabets", max(f)[0], 5430, "lower-index witnesses", len(rows))


if __name__ == "__main__":
    run()
