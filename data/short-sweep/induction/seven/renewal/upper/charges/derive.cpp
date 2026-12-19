// Continue in place after each attachment. Undo on return.
#include <algorithm>
#include <array>
#include <charconv>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <stdexcept>
#include <unordered_set>
#include <vector>
using namespace std;
using U = unsigned long long;
using Key = array<U, 4>;
using Small = uint32_t;
constexpr int W = 64, H = 128, Q = H / 2;
struct Index {
    size_t operator()(const Key &a) const {
        U s = 0;
        for (U x : a) {
            s ^= x;
            s ^= s >> 30;
            s *= 0xbf58476d1ce4e5b9ULL;
            s ^= s >> 27;
            s *= 0x94d049bb133111ebULL;
            s ^= s >> 31;
        }
        return s;
    }
};
struct Group {
    vector<Key> v;
    array<vector<Small>, 14> library;
};
struct Grid {
    struct Sample {
        int time = -1, colour = -1;
    };
    Sample tape[W * H]{};
    int ax[W + 16]{}, ay[H + 16]{};
    int sites[W * H]{}, count = 0;

    inline Sample &at(int x, int y) {
        if (x >= W || y >= Q || y < -Q)
            throw runtime_error("guard");
        return tape[x * H + (y + Q)];
    }
    inline bool old(int z, int t) const {
        int x = z / H, y = z % H;
        return ax[x] > t || ax[x + 16] > t || ay[y] > t || ay[y + 16] > t;
    }
    inline void pop(int i) {
        while (count > i)
            tape[sites[--count]] = {};
    }
    inline bool add(const Key &key, int shift) {
        for (int l = 0; l < 4; l++) {
            U mask = key[l];
            while (mask) {
                int k = __builtin_ctzll(mask);
                int x = k / 8, y = 4 * l + (k % 8) / 2 + shift;
                auto &q = at(x, y);
                if (q.colour != -1)
                    return false;
                q = {0, 1 + (k & 1)};
                sites[count++] = int(&q - tape);
                mask &= mask - 1;
            }
        }
        return true;
    }
};
struct Search : Grid {
    vector<Group> groups;
    bool terminal = false;
    // Zero counts horizontal arrivals into column zero. Positive k
    // charges one per excursion and k for each nonzero return whose
    // intervening minimum column is zero in the excursion coordinates.
    int penalty;
    U overflow = 0;
    unordered_set<Key, Index> seen;
    U calls = 0, exits = 0, stops = 0;
    int level, depth = 0, time = 0, offset = 0;
    void save(int y) {
        exits++;

        int m = Q, upper = -Q;
        Key key{};
        int points[120], l = 0;
        for (int j = 0; j < count; ++j) {
            int z = sites[j], x = z / H, u = z % H - Q;
            auto s = tape[z];
            if (!s.colour || x >= 7 || abs(u - y) > 7 || old(z, s.time))
                continue;
            points[l++] = z;
            m = min(m, u);
            upper = max(upper, u);
        }
        if (!l)
            return;
        m &= ~1;
        if (upper - m > 15)
            throw runtime_error("normalization guard");
        for (int i = 0; i < l; i++) {
            int z = points[i], x = z / H, v = z % H - Q - m;
            key[v / 4] |= 1ULL << (8 * x + 2 * (v % 4) + tape[z].colour - 1);
        }
        if (!seen.insert(key).second)
            return;
        auto &g = groups[level];
        if (g.v.size() >= 1 << 27)
            throw runtime_error("key count guard");
        Small id = g.v.size();
        g.v.push_back(key);
        for (int i = 0; i < l; i++) {
            int z = points[i], x = z / H, v = z % H - Q - m;
            g.library[2 * x + (v & 1)].push_back((id << 4) | v);
        }
    }
    struct Change {
        int z, h, v;
        Sample sample;
    };
    Change undo[4096];
    void walk(int x, int y, int d, int t, int left) {
        calls++;
        int base = count, t0 = t;
        while (x >= 0) {
            if (t >= 4096)
                throw runtime_error("step guard");
            depth = max(depth, x);
            offset = max(offset, abs(y));
            time = max(time, t);
            if (!terminal && !penalty && !x && !(d & 1) && left <= 0) {
                ++overflow;
                break;
            }
            auto &a = at(x, y);
            int z = int(&a - tape);
            if (a.colour < 0) {
                if (x < 7 && !old(z, 0)) {
                    int b = count;
                    for (int j = 1; j <= (terminal ? left : min(left, level - 1)); j++) {
                        const auto &g = groups[j];
                        for (Small k : g.library[2 * x + (y & 1)]) {
                            if (add(g.v[k >> 4], y - int(k & 15)))
                                walk(x, y, d, t, left - j);
                            pop(b);
                        }
                    }
                }
                sites[count++] = z;
                a = {0, 0};
            }
            if (a.colour && old(z, a.time)) {
                stops++;
                x = -2;
                break;
            }
            if (!terminal && !penalty && !x && !(d & 1))
                --left;
            // ax[8] is column zero's last departure clock plus one.
            if (!terminal && penalty && a.time && (!x || ax[8] >= a.time) && a.colour &&
                (left -= penalty) < 0) {
                ++overflow;
                break;
            }
            undo[t] = {z, ax[x + 8], ay[y + Q + 8], a};
            d = (d + (a.colour == 1 ? 3 : 1)) & 3;
            ++t;
            a.colour = (a.colour + 1) % 3;
            a.time = ax[x + 8] = ay[y + Q + 8] = t;
            x += (d == 0) - (d == 2);
            y += (d == 1) - (d == 3);
        }
        if (x == -1) {
            if (terminal)
                exits++;
            else if (!left)
                save(y);
        }
        while (t > t0) {
            auto b = undo[--t];
            tape[b.z] = b.sample;
            ax[b.z / H + 8] = b.h;
            ay[b.z % H + 8] = b.v;
        }
        pop(base);
    }
    // Shelf g stores components at total cost g.
    void run(int n) {
        groups.resize(n + 2);
        ax[7] = 1;
        for (level = 1; level <= n; level++) {
            depth = time = offset = 0;
            calls = exits = stops = overflow = 0;
            walk(0, 0, 0, 0, level - (penalty != 0));
            if (count)
                throw runtime_error("undo error");
            auto &g = groups[level];
            size_t cells = 0;
            for (auto &v : g.library) {
                v.shrink_to_fit();
                cells += v.size();
            }
            g.v.shrink_to_fit();
            printf("s,%d,%llu,%llu,%llu,%llu,%zu,%zu,%d,%d,%d\n", level, calls, exits, stops,
                   overflow, g.v.size(), cells, time, depth, offset);
            fflush(stdout);
        }
        // Pre-place a supplier at x=5 or 6. The final excursion is free.
        terminal = true;
        for (level = 1; level <= n; level++) {
            depth = time = offset = 0;
            calls = exits = stops = overflow = 0;
            size_t align = 0, high = 0;
            for (auto &key : groups[level].v) {
                unsigned hit = 0;
                for (int i = 0; i < 4; i++) {
                    U mask = key[i] >> (8 * (5));
                    while (mask) {
                        int y = 4 * i + (__builtin_ctzll(mask) % 8) / 2;
                        for (int u = -22; u <= 7; u += 2)
                            if (abs(y + u) <= 7)
                                hit |= 1u << ((u + 22) / 2);
                        mask &= mask - 1;
                    }
                }
                if (hit)
                    high++;
                while (hit) {
                    int u = 2 * __builtin_ctz(hit) - 22;
                    ++align;
                    if (!add(key, u))
                        throw runtime_error("alignment");
                    walk(0, 0, 0, 0, n - level);
                    pop(0);
                    hit &= hit - 1;
                }
            }
            if (exits + stops != calls)
                throw runtime_error("unclosed terminal");
            printf("t,%d,%llu,%llu,%llu,0,%zu,%zu,%d,%d,%d\n", level, calls, exits, stops, high,
                   align, time, depth, offset);
            fflush(stdout);
        }
    }
};
int main(int argc, char **argv) {
    if (argc != 3)
        return 1;
    int a[2];
    for (int i = 0; i < 2; ++i) {
        auto start = argv[i + 1], end = start + strlen(start);
        auto parsed = from_chars(start, end, a[i]);
        if (parsed.ec != errc{} || parsed.ptr != end)
            return 2;
    }
    if (a[0] < 1 || a[0] > 34 || a[1] < 0 || a[1] > 4)
        return 2;
    auto *s = new Search;
    s->penalty = a[1];
    s->run(a[0]);
    delete s;
}
