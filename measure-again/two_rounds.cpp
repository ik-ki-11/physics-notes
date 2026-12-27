// Independent exhaustive lower bound for two batches and 12 binary replies.
// Standard C++17.  Input is the 69 nonconstant distinct 720-bit columns,
// each in twelve little-endian decimal words, from rounds.py --two.
// We do not identify cases under relabelling, reflection or track exchange.
#include <algorithm>
#include <array>
#include <bitset>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <vector>

namespace {
constexpr int budget = 12;
constexpr int questions = 69;
using Word = std::uint64_t;
using Indices = std::vector<int>;

struct Set {
    std::array<Word, 12> words{};

    int size() const {
        int n = 0;
        for (Word w : words) n += int(std::bitset<64>(w).count());
        return n;
    }

    Set keep(const Set &test) const {
        Set answer;
        for (int i = 0; i < 12; ++i) answer.words[i] = words[i] & test.words[i];
        return answer;
    }

    Set omit(const Set &test) const {
        Set answer;
        for (int i = 0; i < 12; ++i) answer.words[i] = words[i] & ~test.words[i];
        return answer;
    }
};

struct Group {
    Set maps;
    int count;
};
using Partition = std::vector<Group>;
std::array<Set, questions> column;
std::array<std::uint64_t, budget + 1> first_counts{};

// Any unused question in this batch could be moved to the next position.
// If a child would already be too large for the remaining answer strings,
// this question cannot belong to the batch. A question constant on every
// current group stays useless as the partition is refined.
Indices eligible(const Partition &groups, int left, const Indices &options) {
    const int capacity = 1 << (left - 1);
    Indices result;
    for (int j : options) {
        bool useful = false, fits = true;
        for (const Group &group : groups) {
            int yes = group.maps.keep(column[j]).size();
            int no = group.count - yes;
            if (std::max(yes, no) > capacity) {
                fits = false;
                break;
            }
            if (yes && no) useful = true;
        }
        if (useful && fits) result.push_back(j);
    }
    return result;
}

// Singletons cannot conflict later and never constrain a future question.
Partition add_question(const Partition &groups, int j) {
    Partition result;
    for (const Group &group : groups) {
        Set yes = group.maps.keep(column[j]);
        int a = yes.size(), b = group.count - a;
        if (a > 1) result.push_back({yes, a});
        if (b > 1) result.push_back({group.maps.omit(column[j]), b});
    }
    return result;
}

// The second batch must be common to every group formed inside this call.
// Requiring a fixed column order enumerates each subset at most once.
bool final_batch(const Partition &groups, int left, const Indices &options) {
    if (groups.empty()) return true;
    if (left == 0) return false;
    auto legal = eligible(groups, left, options);
    while (!legal.empty()) {
        int j = legal.back();
        legal.pop_back();
        if (final_batch(add_question(groups, j), left - 1, legal)) return true;
    }
    return false;
}

bool can_finish(const Group &group, int left) {
    if (left <= 0 || group.count > (1 << left)) return false;
    Indices options;
    std::array<int, questions> score{};
    for (int j = 0; j < questions; ++j) {
        int a = group.maps.keep(column[j]).size();
        score[j] = std::min(a, group.count - a);
        if (score[j] && group.count - score[j] <= (1 << (left - 1)))
            options.push_back(j);
    }
    // A balanced split first may be faster, but all eligible choices are tried.
    std::sort(options.begin(), options.end(),
              [&](int a, int b) { return score[a] < score[b]; });
    return final_batch({group}, left, options);
}

void first_batch(const Partition &groups, int left, const Indices &options) {
    auto legal = eligible(groups, left, options);
    for (auto it = legal.begin(); it != legal.end(); ++it) {
        auto children = add_question(groups, *it);
        ++first_counts[budget - left + 1];
        std::sort(children.begin(), children.end(),
                  [](const Group &a, const Group &b) { return a.count > b.count; });
        // Each possible first reply gets a separate, nonadaptive second batch.
        bool succeeds = true;
        for (const Group &child : children) {
            if (!can_finish(child, left - 1)) {
                succeeds = false;
                break;
            }
        }
        if (succeeds) {
            std::cerr << "Found a two-batch strategy within the claimed lower bound.\n";
            std::exit(1);
        }
        if (left > 1)
            first_batch(children, left - 1, Indices(it + 1, legal.end()));
    }
}
}  // namespace

int main() {
    Set all;
    all.words.fill(~Word{0});
    all.words.back() = 65535;  // 11 * 64 + 16 = 720
    Indices options;
    for (int i = 0; i < questions; ++i) {
        for (auto &w : column[i].words) {
            if (!(std::cin >> w)) return 2;
        }
        if (column[i].words.back() > 65535) return 2;
        options.push_back(i);
    }
    first_batch({{all, 720}}, budget, options);
    constexpr std::array<std::uint64_t, budget + 1> expected = {
        0, 69, 2346, 51555, 479579, 1434090, 1116575, 125184, 228, 0, 0, 0, 0};
    std::cout << "First batches by size:";
    for (int i = 1; i <= budget; ++i) std::cout << ' ' << first_counts[i];
    std::cout << '\n';
    if (first_counts != expected) return 3;
    std::cout << "No two-batch strategy with 12 questions.\n";
}
