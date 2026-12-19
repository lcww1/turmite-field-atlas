// Replay from entry after each attachment, tracking distances by direct scans.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <memory>
#include <stdexcept>
#include <thread>
#include <vector>
using namespace std;
using Key = array<uint16_t, 14>;
using Id = uint32_t;
using U = unsigned long long;
constexpr int H = 128, B = 64, N = 64 * H, T = 4096;

struct Store {
    struct Pick {
        deque<Key> data;
        array<vector<Id>, 14> anchors;
    };
    vector<Pick> shelf;
    vector<pair<Id, Id>> index;
    size_t length = 0;
    int bound[24] = {}, ceiling = 0;
    U hash(const Key &k) const {
        U h = 0;
        for (auto v : k)
            h = (h ^ v) * 0x100000001b3ULL;
        return h ^ (h >> 28);
    }
    void grow() {
        vector<pair<Id, Id>> table(index.empty() ? 128 : 2 * index.size());
        size_t m = table.size() - 1;
        for (auto [g, i] : index)
            if (g) {
                size_t j = hash(shelf[g].data[i]) & m;
                while (table[j].first)
                    j = (j + 1) & m;
                table[j] = {g, i};
            }
        index.swap(table);
    }
    void save(int group, Key key) {
        if (3 * length >= 2 * index.size())
            grow();
        size_t m = index.size() - 1, j = hash(key) & m;
        while (index[j].first) {
            auto [g, i] = index[j];
            if (shelf[g].data[i] == key)
                return;
            j = (j + 1) & m;
        }
        auto &lib = shelf[group];
        if (lib.data.size() >= (1U << 27))
            throw runtime_error("index overflow");
        Id i = lib.data.size();
        lib.data.push_back(key);
        ++length;
        index[j] = {group, i};
        for (int col = 0; col < 7 && (group <= ceiling - group || col <= bound[ceiling - group]);
             col++) {
            int mask = key[col] | key[col + 7];
            while (mask) {
                int row = __builtin_ctz(mask);
                mask &= mask - 1;
                lib.anchors[col + 7 * (row & 1)].push_back((i << 4) | row);
            }
        }
    }
};
struct Profile {
    struct Colour {
        int phase = 0, stamp = 0;
    };
    Colour cells[N]{};
    uint16_t route[T + 2]{}, active[N]{};
    int size = 0;
    inline bool near(int p, int stamp, int n) {
        if (!stamp && p / H >= 7)
            return false;
        for (int i = stamp; i < n; i++) {
            int q = route[i];
            if (abs(p / H - q / H) > 7 || abs(p % H - q % H) > 7)
                return false;
        }
        return true;
    }
    void install(int p, int phase) {
        if (p < B - 55 || p >= N - B + 55)
            throw runtime_error("coordinate guard");
        cells[p] = {phase, 0};
        active[size++] = p;
    }
    void reset() {
        while (size)
            cells[active[--size]] = {0, 0};
    }
};
struct Driver {
    shared_ptr<Store> cache = make_shared<Store>();
    int worker = 0, threads = 1;
    void merge(const Driver &r) {
        calls += r.calls;
        returns += r.returns;
        alarms += r.alarms;
        depth = max(depth, r.depth);
        offset = max(offset, r.offset);
        latest = max(latest, r.latest);
    }
    bool counting(int n) const { return worker == 0 || n < budget - 5; }
    Driver *tail = nullptr;
    vector<Profile> trail;
    int paint[N]{}, marked[N]{}, corners[N]{}, count = 0;
    int budget, ceiling;
    int depth = 0, latest = 0, offset = 0;
    U calls = 0, returns = 0, alarms = 0;
    inline bool overlay(const Key &k, int delta, const Profile &parent) {
        for (int layer = 0; layer < 14; layer++) {
            int bits = k[layer];
            while (bits) {
                int row = __builtin_ctz(bits) + delta;
                bits &= bits - 1;
                if (row < 0 || row >= H)
                    throw runtime_error("placement guard");
                int p = H * (layer % 7) + row;
                if (paint[p] || parent.cells[p].stamp)
                    return false;
                paint[p] = 1 + layer / 7;
                corners[count++] = p;
            }
        }
        return true;
    }
    void close(Profile &s, int y, int t) {
        ++returns;
        if (budget == ceiling)
            return;
        int bottom = H, top = -1;
        int kept[112], k = 0;
        for (int j = 0; j < s.size; j++) {
            int p = s.active[j];
            auto cell = s.cells[p];
            if (cell.phase && p / H < 7 && abs(p % H - y) <= 7 && s.near(p, cell.stamp, t)) {
                if (k >= 112)
                    throw runtime_error("support guard");
                kept[k++] = p;
                bottom = min(bottom, p % H);
                top = max(top, p % H);
            }
        }
        if (!k)
            return;
        bottom -= bottom % 2;
        if (top - bottom > 15)
            throw runtime_error("span");
        Key key{};
        for (int j = 0; j < k; j++) {
            int p = kept[j];
            key[p / H + 7 * (s.cells[p].phase - 1)] |= 1U << ((p % H) - bottom);
        }
        if (budget + 1 == ceiling) {
            int lines = key[0] | key[7];
            while (lines) {
                int h = __builtin_ctz(lines) & ~1;
                if (!tail->overlay(key, B - h, tail->trail[0]))
                    throw runtime_error("overlap");
                tail->run(0, 0);
                while (tail->count)
                    tail->paint[tail->corners[--tail->count]] = 0;
                lines &= ~(3 << h);
            }
        } else
            cache->save(budget, key);
    }
    void run(int left, int floor) {
        if (counting(left))
            ++calls;
        auto &s = trail[left];
        for (int i = 0; i < count; i++) {
            int p = corners[i];
            s.install(p, paint[p]);
        }
        int x = 0, y = B, dx = 1, dy = 0, t = 0;
        while (x >= 0) {
            if (x >= 64 || abs(y - B) >= B || t >= T)
                throw runtime_error("search guard");
            depth = max(depth, x);
            offset = max(offset, abs(y - B));
            latest = max(latest, t);
            int p = H * x + y;
            auto cell = s.cells[p];
            if (!cell.stamp) {
                if (cell.phase == 0 && t >= floor && left && x < 7 && s.near(p, 0, t)) {
                    int base = count;
                    for (int g = left; g > 0; --g) {
                        auto &lib = cache->shelf[g];
                        for (auto id : lib.anchors[x + 7 * (y & 1)]) {
                            if (left >= budget - 5 && left - g < budget - 5 &&
                                int((id >> 4) % threads) != worker)
                                continue;
                            if (overlay(lib.data[id >> 4], y - int(id & 15), s))
                                run(left - g, t + 1);
                            while (count > base)
                                paint[corners[--count]] = 0;
                        }
                    }
                }
                if (!cell.phase)
                    s.install(p, 0);
            }
            if (cell.phase && !s.near(p, cell.stamp, t)) {
                if (counting(left))
                    ++alarms;
                break;
            }
            s.route[t++] = p;
            s.cells[p] = {(cell.phase + 1) % 3, t};
            swap(dx, dy);
            if (cell.phase == 1)
                dy = -dy;
            else
                dx = -dx;
            x += dx;
            y += dy;
        }
        if (x < 0 && !left)
            close(s, y, t);
        s.reset();
    }
    void all(int n, int jobs) {
        cache->ceiling = n;
        ceiling = n;
        tail = new Driver();
        tail->trail.resize(1);
        tail->ceiling = n;
        tail->budget = n;
        trail.resize(n);
        cache->shelf.resize(n + 1);
        for (budget = 1; budget <= n; budget++) {
            calls = returns = alarms = 0;
            depth = offset = latest = 0;
            if (budget + 1 < n || budget < 6 || jobs == 1)
                run(budget - 1, 0);
            else {
                vector<unique_ptr<Driver>> work;
                vector<thread> pool;
                for (int w = 0; w < jobs; w++) {
                    work.emplace_back(new Driver);
                    auto a = work.back().get();
                    a->worker = w;
                    a->threads = jobs;
                    a->budget = budget;
                    a->ceiling = n;
                    a->trail.resize(n);
                    a->cache = cache;
                    a->tail = new Driver;
                    a->tail->trail.resize(1);
                    a->tail->ceiling = a->tail->budget = n;
                    pool.emplace_back([a] { a->run(a->budget - 1, 0); });
                }
                for (auto &t : pool)
                    t.join();
                for (auto &a : work) {
                    merge(*a);
                    tail->merge(*a->tail);
                    delete a->tail;
                }
            }
            cache->bound[budget] = max(cache->bound[budget - 1], depth);
            if (budget == n - 2)
                vector<pair<Id, Id>>().swap(cache->index);
            if (budget == n) {
                calls += tail->calls;
                returns += tail->returns;
                alarms += tail->alarms;
                depth = max(depth, tail->depth);
                latest = max(latest, tail->latest);
                offset = max(offset, tail->offset);
                delete tail;
            }
            auto &lib = cache->shelf[budget];
            size_t cells = 0;
            for (auto &a : lib.anchors) {
                a.shrink_to_fit();
                cells += a.size();
            }
            printf("%d,%llu,%llu,%llu,%zu,%zu,%d,%d,%d\n", budget, calls, returns, alarms,
                   lib.data.size(), cells, latest, depth, offset);
            fflush(stdout);
        }
    }
};
int main(int argc, char **argv) {
    if (argc != 3 || atoi(argv[2]) < 1 || atoi(argv[2]) > 8 || atoi(argv[1]) < 3 ||
        atoi(argv[1]) > 20)
        return 1;
    auto *s = new Driver;
    s->all(atoi(argv[1]), atoi(argv[2]));
    delete s;
}
