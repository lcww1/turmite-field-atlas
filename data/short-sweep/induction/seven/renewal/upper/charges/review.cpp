// Replay from entry after each attachment, tracking distances by direct scans.
#include <algorithm>
#include <array>
#include <charconv>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <stdexcept>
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
        for (int col = 0; col < 7; col++) {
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
    Store cache;
    bool terminal = false;
    // Zero counts horizontal arrivals into column zero. Positive k
    // charges one per excursion and k for each nonzero return whose
    // intervening minimum column is zero in the excursion coordinates.
    int penalty;
    U overflow = 0;
    vector<Profile> trail;
    int paint[N]{}, corners[N]{}, count = 0;
    int budget;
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
        cache.save(budget, key);
    }
    void run(int left, int floor, int depthIndex) {
        ++calls;
        if (depthIndex >= int(trail.size()))
            throw runtime_error("recursion guard");
        auto &s = trail[depthIndex];
        for (int i = 0; i < count; i++) {
            int p = corners[i];
            s.install(p, paint[p]);
        }
        int x = 0, y = B, dx = 1, dy = 0, t = 0;
        int allowance = left;
        while (x >= 0) {
            if (x >= 64 || abs(y - B) >= B || t >= T)
                throw runtime_error("search guard");
            depth = max(depth, x);
            offset = max(offset, abs(y - B));
            latest = max(latest, t);
            int p = H * x + y;
            if (!terminal && !penalty && !x && dx && t + 1 >= floor && allowance <= 0) {
                ++overflow;
                break;
            }
            auto cell = s.cells[p];
            if (!cell.stamp) {
                if (cell.phase == 0 && t >= floor && (terminal || allowance > 0) && x < 7 &&
                    s.near(p, 0, t)) {
                    int base = count;
                    for (int g = (terminal ? allowance : min(allowance, budget - 1)); g > 0; --g) {
                        auto &lib = cache.shelf[g];
                        for (auto id : lib.anchors[x + 7 * (y & 1)]) {
                            if (overlay(lib.data[id >> 4], y - int(id & 15), s))
                                run(allowance - g, t + 1, depthIndex + 1);
                            while (count > base)
                                paint[corners[--count]] = 0;
                        }
                    }
                }
                if (!cell.phase)
                    s.install(p, 0);
            }
            if (cell.phase && !s.near(p, cell.stamp, t)) {
                ++alarms;
                break;
            }
            if (!terminal && !penalty && !x && dx && t + 1 >= floor)
                --allowance;
            // A restart replays the earlier prefix for free. The first
            // newly charged departure has clock floor-1 (or zero).
            if (!terminal && penalty && t + 1 >= floor && cell.phase && cell.stamp) {
                bool hit = !x;
                for (int j = cell.stamp; j < t && !hit; ++j)
                    if (s.route[j] < H)
                        hit = true;
                if (hit && (allowance -= penalty) < 0) {
                    ++overflow;
                    break;
                }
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
        if (x < 0) {
            if (terminal)
                ++returns;
            else if (!allowance)
                close(s, y, t);
        }
        s.reset();
    }
    // Each attached group costs at least one, including on a terminal trial.
    void all(int n) {
        trail.resize(1 + n);
        cache.shelf.resize(n + 2);
        for (budget = 1; budget <= n; budget++) {
            calls = returns = alarms = overflow = 0;
            depth = latest = offset = 0;
            run(budget - (penalty != 0), 0, 0);
            auto &lib = cache.shelf[budget];
            size_t cells = 0;
            for (auto &a : lib.anchors) {
                a.shrink_to_fit();
                cells += a.size();
            }
            printf("s,%d,%llu,%llu,%llu,%llu,%zu,%zu,%d,%d,%d\n", budget, calls, returns, alarms,
                   overflow, lib.data.size(), cells, latest, depth, offset);
            fflush(stdout);
        }
        // Pre-place a supplier at x=5 or 6. The final excursion is free.
        terminal = true;
        for (budget = 1; budget <= n; budget++) {
            calls = returns = alarms = overflow = 0;
            depth = latest = offset = 0;
            size_t align = 0, high = 0;
            for (auto &key : cache.shelf[budget].data) {
                unsigned lines = 0;
                for (int dx = 5; dx <= 6; dx++)
                    lines |= key[dx] | key[dx + 7];
                if (!lines)
                    continue;
                high++;
                for (int y = -6; y <= 22; y += 2) {
                    bool may = false;
                    for (int j = max(0, y - 7); j <= min(15, y + 7); ++j)
                        if (lines & (1 << j)) {
                            may = true;
                            break;
                        }
                    if (!may)
                        continue;
                    ++align;

                    if (!overlay(key, B - y, trail[0]))
                        throw runtime_error("initial overlap");
                    run(n - budget, 0, 0);
                    while (count)
                        paint[corners[--count]] = 0;
                    trail[0].reset();
                }
            }
            if (returns + alarms != calls)
                throw runtime_error("terminal count");
            printf("t,%d,%llu,%llu,%llu,0,%zu,%zu,%d,%d,%d\n", budget, calls, returns, alarms, high,
                   align, latest, depth, offset);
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
    auto *s = new Driver;
    s->penalty = a[1];
    s->all(a[0]);
    delete s;
}
