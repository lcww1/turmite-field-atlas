// Upper envelope for the first k fresh entries of an LRL path quiet at seven.
// Connected sets of nonzero colours, discarding stale writes after exit.
#include <algorithm>
#include <array>
#include <cassert>

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <memory>
#include <stdexcept>
#include <thread>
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
    deque<Key> v;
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
    shared_ptr<vector<Group>> pg = make_shared<vector<Group>>();
    int worker = 0, threads = 1;
    int bound[24] = {};
    vector<Small> slots;
    size_t used = 0;
    void grow() {
        vector<Small> bigger(slots.empty() ? 1024 : slots.size() * 2);
        for (auto base : slots)
            if (base) {
                size_t i = Index{}((*pg)[base & 31].v[base >> 5]) & (bigger.size() - 1);
                while (bigger[i])
                    i = (i + 1) & (bigger.size() - 1);
                bigger[i] = base;
            }
        slots.swap(bigger);
    }
    bool fresh(const Key &k, unsigned id) {
        if (slots.size() * 4 <= used * 5)
            grow();
        size_t i = Index{}(k) & (slots.size() - 1);
        while (auto base = slots[i]) {
            if ((*pg)[base & 31].v[base >> 5] == k)
                return false;
            i = (i + 1) & (slots.size() - 1);
        }
        slots[i] = level + (id << 5);
        used++;
        return true;
    }
    bool owns(int left) const { return worker == 0 || left < level - 6; }
    void combine(const Search &q) {
        calls += q.calls;
        exits += q.exits;
        stops += q.stops;
        time = max(time, q.time);
        depth = max(depth, q.depth);
        offset = max(offset, q.offset);
    }
    Search *tail = nullptr;

    U calls = 0, exits = 0, stops = 0;
    int level, maxlevel, depth = 0, time = 0, offset = 0;
    void save(int y) {
        exits++;
        if (level == maxlevel)
            return;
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
        if (level + 1 == maxlevel) {
            for (int h = 0; h < 16; h += 2) {
                if (key[h / 4] & (15ULL << (2 * (h % 4)))) {
                    if (!tail->add(key, -h))
                        throw runtime_error("overlay");
                    tail->walk(0, 0, 0, 0, 0);
                    tail->pop(0);
                }
            }
            return;
        }

        auto &g = (*pg)[level];
        if (g.v.size() >= 1 << 27)
            throw runtime_error("key count guard");
        Small id = g.v.size();
        if (!fresh(key, id))
            return;
        g.v.push_back(key);
        for (int i = 0; i < l; i++) {
            int z = points[i], x = z / H, v = z % H - Q - m;
            if (maxlevel - level >= level || x <= bound[maxlevel - level])
                g.library[2 * x + (v & 1)].push_back((id << 4) | v);
        }
    }
    struct Change {
        int z, h, v;
        Sample sample;
    };
    Change undo[4096];
    void walk(int x, int y, int d, int t, int left) {
        if (owns(left))
            calls++;
        int base = count, t0 = t;
        while (x >= 0) {
            if (t >= 4096)
                throw runtime_error("step guard");
            depth = max(depth, x);
            offset = max(offset, abs(y));
            time = max(time, t);
            auto &a = at(x, y);
            int z = int(&a - tape);
            if (a.colour < 0) {
                if (left && x < 7 && !old(z, 0)) {
                    int b = count;
                    for (int j = 1; j <= left; j++) {
                        const auto &g = (*pg)[j];
                        for (Small k : g.library[2 * x + (y & 1)]) {
                            if (left >= level - 6 && left - j < level - 6 &&
                                int((k >> 4) % threads) != worker)
                                continue;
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
                if (owns(left))
                    stops++;
                x = -2;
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
        if (x == -1 && !left)
            save(y);
        while (t > t0) {
            auto b = undo[--t];
            tape[b.z] = b.sample;
            ax[b.z / H + 8] = b.h;
            ay[b.z % H + 8] = b.v;
        }
        pop(base);
    }
    void run(int n, int jobs) {
        maxlevel = n;
        pg->resize(n + 1);
        tail = new Search();
        tail->level = tail->maxlevel = n;
        tail->ax[7] = 1;
        ax[7] = 1; // (-1,0) just before entry. Queries are at nonnegative x.
        for (level = 1; level <= n; level++) {
            depth = time = offset = 0;
            calls = exits = stops = 0;

            if (level + 1 < n || level < 7 || jobs == 1) {
                walk(0, 0, 0, 0, level - 1);
            } else {
                vector<unique_ptr<Search>> workers;
                vector<thread> pool;
                for (int j = 0; j < jobs; j++) {
                    workers.emplace_back(new Search());
                    Search *q = workers.back().get();
                    q->worker = j;
                    q->threads = jobs;
                    q->level = level;
                    q->maxlevel = n;
                    q->pg = pg;
                    q->ax[7] = 1;
                    q->tail = new Search();
                    q->tail->level = q->tail->maxlevel = n;
                    q->tail->ax[7] = 1;
                    pool.emplace_back([q] { q->walk(0, 0, 0, 0, q->level - 1); });
                }
                for (auto &t : pool)
                    t.join();
                for (auto &q : workers) {
                    combine(*q);
                    tail->combine(*q->tail);
                    delete q->tail;
                }
            }
            if (level == n) {
                calls += tail->calls;
                exits += tail->exits;
                stops += tail->stops;
                time = max(time, tail->time);
                depth = max(depth, tail->depth);
                offset = max(offset, tail->offset);
                delete tail;
            }

            if (count)
                throw runtime_error("undo error");
            auto &g = (*pg)[level];
            size_t cells = 0;
            for (auto &v : g.library) {
                v.shrink_to_fit();
                cells += v.size();
            }
            bound[level] = max(depth, bound[level - 1]);
            printf("%d,%llu,%llu,%llu,%zu,%zu,%d,%d,%d\n", level, calls, exits, stops, g.v.size(),
                   cells, time, depth, offset);
            fflush(stdout);
            if (level + 2 == n)
                vector<Small>().swap(slots);
        }
    }
};
int main(int argc, char **argv) {
    if (argc != 3 || atoi(argv[2]) < 1 || atoi(argv[2]) > 8 || atoi(argv[1]) < 3 ||
        atoi(argv[1]) > 20)
        return 1;
    auto *s = new Search;
    s->run(atoi(argv[1]), atoi(argv[2]));
    delete s;
}
