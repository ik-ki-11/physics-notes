// World essay, finite-round certificate. Build with GCC or Clang in C++17 mode.
// Default: lower and upper witnesses. "lower", "upper" or "trace" selects one.
// "trace" saves the policy in RAM, verifies it again and runs one synthetic game.
// Floating-point calculations select candidates only. Accepted bounds use integers.
#include <algorithm>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <vector>
#include <string>
#include <random>
#ifdef NDEBUG
#error Please enable assertions
#endif

using U = std::uint64_t;
using W = __uint128_t;
using std::vector;

// Error probabilities live on multiples of 1/S. Coin probabilities use 1/Q.
constexpr U S = U(1) << 40, Q = U(1) << 22;
constexpr int left = -24, right = 16;
constexpr int L = 512, count = L * (right - left), horizon = 1281;
static_assert((L & (L - 1)) == 0 && L >= 32 && L <= 1024);
static_assert(S * Q == (U(1) << 62));
static_assert(count + 4 < 65535);
constexpr int target = (49 - 32) * L / 32 - left * L; // t=49/32
double grid(int i) { return std::ldexp(1. + (i % L) / double(L), left + i / L); }
U choose_coin(double f) { return static_cast<U>(std::llround(Q * std::clamp(f, 0., 1.))); }

struct Lower {
    static constexpr U R = U(1) << 24;
    vector<U> low, next;
    vector<double> f;
    Lower() : low(count + 1), next(count + 1), f(count + 1) {
        // At horizon zero the weighted testing risk is min(t,1).
        // The grid points below one are exact dyadic fractions on the error grid.
        for (int i = 0; i <= count; i++)
            low[i] = (i / L + left >= 0 ? S : S / L * (L + i % L) >> (-left - i / L));
    }
    // Interpolate down at grid(i)*num/den. Ratios lie in [1/2,2].
    U at(int i, U num, U den) const {
        assert(num * 2 >= den && num <= den * 2);
        // num <= 5*(R+R/8)^2, den <= 6*(R^2+(R/8)^2). Both < 2^51.
        assert(num < (U(1) << 51) && den < (U(1) << 51) && den > 0);
        // Multiplying by 2*(2L) stays below 2^63. Interpolation uses 128 bits.
        U a = (L + U(i % L)) * num, b = den;
        int j = i - i % L;
        if (a < L * b) {
            if (!j)
                return U(W(low[0]) * a / (L * b));
            a *= 2;
            j -= L;
        } else if (a >= 2 * L * b) {
            b *= 2;
            j += L;
        }
        if (j >= count) {
            assert(W(L + i % L) * num >= (W(L) * den << (count / L - i / L)));
            return low[count];
        }
        int offset = int(a / b);
        assert(offset >= L && offset < 2 * L);
        int k = j + offset - L;
        U rem = a - offset * b;
        // Independently check the identity t_i*num/den = t_k + rem/b * grid_step_k.
        // Unit(t_k) / unit(t_i) differs by at most a factor two.
        int diff = k / L - i / L;
        assert(diff >= -1 && diff <= 1);
        assert((W(L + i % L) * num * b << (diff < 0)) ==
               (((W(L + k % L) * b + rem) * den) << (diff > 0)));
        return U((W(low[k]) * (b - rem) + W(low[k + 1]) * rem) / b);
    }
    double guess(int i, double ratio) const {
        double v = (1. + (i % L) / double(L)) * ratio;
        int j = i - i % L;
        if (v < 1) {
            if (!j)
                return v * f[0];
            v *= 2;
            j -= L;
        } else if (v >= 2) {
            v *= .5;
            j += L;
        }
        if (j >= count)
            return f[count];
        v = (v - 1) * L;
        int k = std::clamp(int(v), 0, L - 1);
        return f[j + k] + (v - k) * (f[j + k + 1] - f[j + k]);
    }
    // A feasible null table at a single state of the recursion.
    U witness(int i) {
        double a = 0, b = .2;
        for (int j = 0; j < 23; j++) {
            double y = (a + b) * .5;
            double g = guess(i, .5 + .5 * std::sqrt(1 - y * y));
            double e = .6 * guess(i, (1 + y) / 1.2) + .4 * guess(i, (1 - y) / .8);
            if (g > e)
                a = y;
            else
                b = y;
        }
        double y = (a + b) * .5;
        U r = U(std::llround(R * y / (1 + std::sqrt(1 - y * y))));
        assert(r <= R / 8);
        return r;
    }
    void step() {
        for (int i = 0; i <= count; i++)
            f[i] = double(low[i]) / S;
        for (int i = 0; i <= count; i++) {
            U r = witness(i);
            U den = R * R + r * r;
            U d = at(i, R * R, den);
            U w = at(i, 5 * (R + r) * (R + r), 6 * den);
            U l = at(i, 5 * (R - r) * (R - r), 4 * den);
            next[i] = std::min(d, (3 * w + 2 * l) / 5);
            assert(next[i] <= S);
        }
        low.swap(next);
    }
};

// A constructive test. a bounds the miss probability, b the false alarm.
struct Node {
    int i = -1, j = -1, k = -1;
    U w = 0;
};
struct Rule {
    U a, b;
    Node action{};
    double value(double t) const { return (a + t * b) / S; }
};

U up(W a, U b) { return U((a + b - 1) / b); }
U ceil_root(W s) {
    // Only use the hardware root to seed the exact integer comparison.
    U t = static_cast<U>(std::sqrt(double(s)));
    while (W(t) * t < s)
        ++t;
    while (t && W(t - 1) * (t - 1) >= s)
        --t;
    return t;
}

Rule combine(const Rule &d, const Rule &w, const Rule &l, U p) {
    assert(p <= Q && d.a <= S && d.b <= S && w.a <= S && w.b <= S && l.a <= S && l.b <= S);
    U q = Q - p;
    U a = up(W(5 * p) * d.a + W(q) * (3 * w.a + 2 * l.a), 5 * Q);
    U x = up(W(p) * d.b, Q);
    U y = up(W(q) * (std::max(w.b, l.b) - std::min(w.b, l.b)), Q);
    U z = ceil_root(W(x) * x + W(y) * y);
    U b = up(W(p) * d.b + W(q) * (w.b + l.b) + W(Q) * z, 2 * Q);
    b = std::min(b, S);
    // Check the two Bellman inequalities directly, including the square root.
    // S*Q = 2^62 keeps each component of the norm at most 2^62.
    assert(W(5 * Q) * a >= W(5 * p) * d.a + W(q) * (3 * w.a + 2 * l.a));
    if (b < S) {
        U base = p * d.b + q * (w.b + l.b);
        assert(2 * Q * b >= base);
        U gap = 2 * Q * b - base, dx = p * d.b, dy = q * (std::max(w.b, l.b) - std::min(w.b, l.b));
        assert(W(gap) * gap >= W(dx) * dx + W(dy) * dy);
    }
    return {a, b};
}

// Select lines for the next stage. No optimality of this search is assumed.
struct Hull {
    vector<Rule> r;
    vector<double> start;
    explicit Hull(vector<Rule> &V) {
        std::sort(V.begin(), V.end(),
                  [](Rule u, Rule v) { return u.b > v.b || (u.b == v.b && u.a < v.a); });
        for (auto line : V) {
            if (!r.empty() && r.back().b == line.b)
                continue;
            double cut = 0;
            while (!r.empty()) {
                auto v = r.back();
                cut = (double(line.a) - v.a) / double(v.b - line.b);
                if (cut > start.back())
                    break;
                r.pop_back();
                start.pop_back();
            }
            r.push_back(line);
            start.push_back(r.size() == 1 ? 0. : cut);
        }
    }
    int get(double t) const {
        return int(std::upper_bound(start.begin(), start.end(), t) - start.begin()) - 1;
    }
    // Reuse the preceding lookup while bisecting.
    int near(double t, int k) const {
        while (k > 0 && t < start[k])
            --k;
        while (k + 1 < int(r.size()) && t >= start[k + 1])
            ++k;
        return k;
    }
    Node proposal(double t) const {
        double a = 0, b = .2, D = 0, E = 0;
        int i = 0, j = 0, k = 0;
        for (int step = 0; step < 25; step++) {
            E = (a + b) * .5;
            D = std::sqrt(1 - E * E);
            double td = t * (1 + D) / 2, tw = t * (1 + E) / 1.2, tl = t * (1 - E) / .8;
            if (step < 5) {
                i = get(td);
                j = get(tw);
                k = get(tl);
            } else {
                i = near(td, i);
                j = near(tw, j);
                k = near(tl, k);
            }
            double u = r[i].value(td), v = .6 * r[j].value(tw) + .4 * r[k].value(tl);
            if (u > v)
                a = E;
            else
                b = E;
        }
        double h = D * (double(r[j].b) - r[k].b), v = E * r[i].b;
        U p = choose_coin(h + v > 0 ? h / (h + v) : .5);
        return {i, j, k, p};
    }
    void generate(vector<Rule> &next) const {
        next.clear();
        next.push_back({0, S});
        next.push_back({S, 0});
        for (int i = 0; i <= count; i += 2) {
            auto action = proposal(grid(i));
            auto [a, b, c, p] = action;
            assert(a >= 0 && b >= 0 && c >= 0);
            auto chosen = combine(r.at(a), r.at(b), r.at(c), p);
            chosen.action = action;
            next.push_back(chosen);
        }
    }
    Rule mix() const {
        for (int j = 1; j < int(r.size()); j++) {
            Rule x = r[j - 1], y = r[j];
            if (y.a >= y.b && x.a <= x.b) {
                U p = choose_coin(double(y.a - y.b) / double((y.a - y.b) + (x.b - x.a)));
                return {up(W(p) * x.a + W(Q - p) * y.a, Q),
                        up(W(p) * x.b + W(Q - p) * y.b, Q),
                        {j - 1, j, -1, p}};
            }
        }
        return {S, S};
    }
};

// A compact record of the entire policy. Node indices refer to the previous layer.
// A negative i is stored as 65535 for a constant decision, w=1 for rejection and 0 otherwise.
struct Packed {
    std::uint16_t i, j, k;
    std::uint32_t w;
    explicit Packed(Rule r) {
        auto n = r.action;
        i = static_cast<std::uint16_t>(n.i);
        j = static_cast<std::uint16_t>(n.j);
        k = static_cast<std::uint16_t>(n.k);
        w = static_cast<std::uint32_t>(n.i < 0 ? (r.a == 0) : n.w);
        if (n.i < 0)
            assert((r.a == 0 && r.b == S) || (r.a == S && r.b == 0));
        else
            assert(n.i == i && n.j == j && n.k == k && n.w == w);
    }
};
using Tree = vector<vector<Packed>>;
void save(Tree &tree, const Hull &h) {
    tree.emplace_back();
    tree.back().reserve(h.r.size());
    for (auto s : h.r)
        tree.back().emplace_back(s);
}

// Unpack every retained node. This version rounds only after taking the norm.
void verify(const Tree &tree, const Rule &root) {
    vector<Rule> r, next;
    std::size_t nodes = 0;
    for (const auto &layer : tree) {
        next.clear();
        for (auto n : layer) {
            ++nodes;
            if (n.i == 65535) {
                next.push_back(n.w ? Rule{0, S} : Rule{S, 0});
                continue;
            }
            auto d = r.at(n.i), w = r.at(n.j), l = r.at(n.k);
            U p = n.w, q = Q - p;
            assert(p <= Q);
            U a = up(W(p) * 5 * d.a + W(q) * (3 * w.a + 2 * l.a), 5 * Q);
            U dx = p * d.b, dy = q * (std::max(w.b, l.b) - std::min(w.b, l.b));
            U b = up(W(dx) + W(q) * (w.b + l.b) + ceil_root(W(dx) * dx + W(dy) * dy), 2 * Q);
            next.push_back({a, std::min(S, b)});
        }
        r.swap(next);
    }
    auto [i, j, k, w] = root.action;
    assert(k == -1 && w <= Q);
    U a = up(W(w) * r.at(i).a + W(Q - w) * r.at(j).a, Q);
    U b = up(W(w) * r.at(i).b + W(Q - w) * r.at(j).b, Q);
    assert(a <= root.a && b <= root.b);
    std::cout << "Replayed " << nodes << " nodes. Root upper bounds " << a << " " << b << " / " << S
              << std::endl;
}

// Synthetic illustration only. No claim about the randomness of a real experiment.
void simulate(const Tree &tree, Node root) {
    std::mt19937 random(1281);
    auto coin = [&](U p) { return (random() & (Q - 1)) < p; };
    int i = coin(root.w) ? root.i : root.j;
    std::uniform_int_distribution<int> fifth(0, 4);
    std::cout << "remaining,diagonal_numerator,setting,win" << std::endl;
    for (int n = horizon; n >= 0; --n) {
        auto m = tree.at(n).at(i);
        if (m.i == 65535) {
            std::cout << "Terminal decision: " << (m.w ? "reject" : "do not reject") << std::endl;
            return;
        }
        bool diag = coin(m.w);
        bool flipped = random() & 1;
        bool win = diag || fifth(random) < 3;
        std::cout << n << "," << m.w << ","
                  << (diag ? (flipped ? "00" : "11") : (flipped ? "10" : "01")) << "," << win
                  << "\n";
        // A diagonal loss, impossible in this simulation, always ends with no rejection.
        i = diag ? m.i : (win ? m.j : m.k);
    }
    assert(false);
}

int main(int argc, char **argv) {
    bool lower = argc == 1 || std::string(argv[1]) == "lower";
    bool trace = argc == 2 && std::string(argv[1]) == "trace";
    bool upper = argc == 1 || std::string(argv[1]) == "upper" || trace;
    assert(lower || upper);
    if (lower) {
        Lower table;
        for (int n = 1; n < horizon; n++) {
            table.step();
            if (n % 200 == 0 || n > horizon - 4)
                std::cout << "L " << n << " " << std::setprecision(13)
                          << table.low[target] / double(S) * 32 / 81 << std::endl;
        }
        std::cout << "L " << table.low[target] << "/" << S << std::endl;
        assert(20 * 32 * table.low[target] > 81 * S);
    }
    if (upper) {
        Tree tree;
        vector<Rule> tests{{0, S}, {S, 0}};
        for (int n = 1; n <= horizon; n++) {
            Hull h(tests);
            if (trace)
                save(tree, h);
            if ((n - 1) % 200 == 0 || n > horizon - 3) {
                Rule s = h.mix();
                std::cout << "U " << n - 1 << " " << h.r.size() << " " << std::setprecision(13)
                          << double(std::max(s.a, s.b)) / S << std::endl;
            }
            h.generate(tests);
        }
        Hull h(tests);
        auto s = h.mix();
        std::cout << "U " << s.a << " " << s.b << " / " << S << " "
                  << double(std::max(s.a, s.b)) / S << std::endl;
        assert(20 * std::max(s.a, s.b) < S);
        if (trace) {
            save(tree, h);
            verify(tree, s);
            simulate(tree, s.action);
        }
    }
}
