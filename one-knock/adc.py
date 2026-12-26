"""Integrate each nominal 15-bit detector cell by vertical strips, with a tail bound."""

from flint import arb, ctx

from apparatus import NAMES, TABLES, design, points, save
from gaussian import distance2, fmt, tail
from practical import U


def inside(centres, i, h, sigma):
    a, b = centres[i]

    # Centres are in integer units of 1/h. The quantiser decodes code k
    # to (2 k - 32767)/32. Keep centres within 10 raw units on each axis.
    def strip(t):
        return (
            (32 * (t - 10 * h) + 32767 * h + 2 * h - 1) // (2 * h),
            (32 * (t + 10 * h) + 32767 * h) // (2 * h),
        )

    l, r = strip(a)
    bottom, top = strip(b)
    assert 0 < l <= r < 32767 and 0 < bottom <= top < 32767
    # Anything farther than twice the diagonal radius cannot win in this window.
    lines = []
    for j, (x, y) in enumerate(centres):
        if j == i or distance2((a, b), (x, y)) > 800 * h * h:
            continue
        # 4 h (x-a) k + 4 h (y-b) m <= rhs. The lower index wins ties.
        rhs = 32 * (x * x + y * y - a * a - b * b) + 2 * h * 32767 * (x - a + y - b) - int(j < i)
        lines.append((4 * h * (x - a), 4 * h * (y - b), rhs))
    if not lines:
        return None

    def cdf(t, k):
        return tail((arb(t) / h + 1024 - arb(k) / 16) / sigma)

    # The winning codes on a vertical line form an integer interval.
    prob = arb(0)
    last = cdf(a, l)
    cache = {}
    for k in range(l, r + 1):
        lo, hi = bottom, top
        for x, y, v in lines:
            s = v - x * k
            if y > 0:
                hi = min(hi, s // y)
            elif y < 0:
                lo = max(lo, -((-s) // y))
            elif s < 0:
                hi = lo - 1
                break
        end = cdf(a, k + 1)
        if lo <= hi:
            for m in (lo, hi + 1):
                if m not in cache:
                    cache[m] = cdf(b, m)
            prob += (end - last) * (cache[hi + 1] - cache[lo])
        last = end
    return prob


def run(folder=TABLES):
    bank, h = design()
    centres = points(bank, U)
    with ctx.workprec(100):
        s = arb("1.0064").sqrt()
        assert 10 - arb(1) / 32 > 9 * s
        eps = 4 * tail(9)
        product = arb(1)
        total, worst = arb(0), arb(0)
        rows = []
        for i, name in enumerate(NAMES):
            accepted = inside(centres, i, h, s)
            high = 1 - accepted if accepted is not None else eps
            assert high > 0 and high < arb("0.048023")
            product *= 1 - high
            total += high
            if high > worst:
                worst, hardest = high, name
            rows.append([name, fmt(high)])
        # The width for each risk is at most eps. A product of probabilities
        # changes by at most the sum of component-wise changes.
        assert product + 720 * eps < 1
        print("Nominal ADC", total, product, worst, hardest)
        save(folder, "nominal", "pairing error_estimate", rows)
        save(
            folder,
            "scores",
            "expected_errors all_correct worst_case hardest truncation_per_map",
            [[fmt(total), fmt(product), fmt(worst), hardest, fmt(eps)]],
        )


if __name__ == "__main__":
    run()
