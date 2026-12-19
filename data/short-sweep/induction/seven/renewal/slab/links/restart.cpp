// Replay from entry after each attachment, tracking distances by direct scans.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <stdexcept>
#include <string>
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
    bool terminal = false, boundary = false, reads = false;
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
            auto cell = s.cells[p];
            if (!cell.stamp) {
                if (cell.phase == 0 && t >= floor && (terminal || allowance > 0) && x < 7 &&
                    s.near(p, 0, t)) {
                    int base = count;
                    // Reserve one unit if the incoming link will itself cost one.
                    for (int g = allowance + (terminal || (boundary && x > 0)); g > 0; --g) {
                        auto &lib = cache.shelf[g];
                        for (auto id : lib.anchors[x + 7 * (y & 1)]) {
                            if (overlay(lib.data[id >> 4], y - int(id & 15), s))
                                run(allowance - g + 1, t + 1, depthIndex + 1);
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
            // The triggering query at floor-1 still needs its charge.
            if (!terminal && (!boundary || !x) && (reads || !cell.stamp) && cell.phase &&
                t + 1 >= floor && --allowance < 0) {
                ++overflow;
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
        if (x < 0) {
            if (terminal)
                ++returns;
            else if (!allowance)
                close(s, y, t);
        }
        s.reset();
    }
    // At most n paid attachments and eight disjoint free vertical pairs.
    void all(int n) {
        trail.resize(1 + n + 8);
        cache.shelf.resize(n + 2);
        for (budget = 1; budget <= n + 1; budget++) {
            calls = returns = alarms = overflow = 0;
            depth = latest = offset = 0;
            run(budget - 1, 0, 0);
            auto &lib = cache.shelf[budget];
            size_t cells = 0;
            for (auto &a : lib.anchors) {
                a.shrink_to_fit();
                cells += a.size();
            }
            printf("s,%d,%llu,%llu,%llu,%llu,%zu,%zu,%d,%d,%d\n", budget - 1, calls, returns,
                   alarms, overflow, lib.data.size(), cells, latest, depth, offset);
            fflush(stdout);
        }
        // Pre-place a supplier at x=5 or 6. The final excursion is free.
        terminal = true;
        for (budget = 1; budget <= n + 1; budget++) {
            calls = returns = alarms = overflow = 0;
            depth = latest = offset = 0;
            size_t align = 0, high = 0;
            for (auto &key : cache.shelf[budget].data) {
                unsigned lines = key[5] | key[6] | key[12] | key[13];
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
                    run(n - budget + 1, 0, 0);
                    while (count)
                        paint[corners[--count]] = 0;
                    trail[0].reset();
                }
            }
            if (returns + alarms != calls)
                throw runtime_error("terminal count");
            printf("t,%d,%llu,%llu,%llu,0,%zu,%zu,%d,%d,%d\n", budget - 1, calls, returns, alarms,
                   high, align, latest, depth, offset);
            fflush(stdout);
        }
    }
};
int main(int argc, char **argv) {
    if (argc != 3 || atoi(argv[1]) < 1 || atoi(argv[1]) > 36)
        return 1;
    if (string(argv[2]) != "all" && string(argv[2]) != "boundary" && string(argv[2]) != "reads")
        return 1;
    auto *s = new Driver;
    s->boundary = string(argv[2]) != "all";
    s->reads = string(argv[2]) == "reads";
    s->all(atoi(argv[1]));
    delete s;
}
