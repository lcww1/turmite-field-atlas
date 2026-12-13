// A dense independent blank replay. Each byte is zero before the first visit,
// otherwise it encodes 1 + colour. Dimensions are checked before every move.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <stdexcept>
using Count = std::int64_t;
using Byte = std::uint8_t;
using namespace std;
static void need(bool b, const char *why) {
    if (!b)
        throw runtime_error(why);
}
struct Plane {
    int x = 0, y = 0, h = 0, lo = 0, hi = 0, bt = 0, tp = 0;
    Count t = 0, a = 1, returns = 0, last = 0;
    const int W, H;
    Byte *map = nullptr;
    int turn[17]{}, write[17]{};
    explicit Plane(string w, int width) : W(width), H(width / 2) {
        map = (Byte *)calloc(size_t(W) * W, 1);
        need(map != nullptr, "allocation");
        need(w.size() > 0 && w.size() < 17 && w.find_first_not_of("LR") == string::npos, "rule");
        for (int i = 1; i <= int(w.size()); ++i) {
            turn[i] = w[i - 1] == 'L' ? 3 : 1;
            write[i] = i == int(w.size()) ? 1 : i + 1;
        }
        at(0, 0) = 1;
    }
    ~Plane() { free(map); }
    Plane(const Plane &) = delete;
    Byte &at(int i, int j) { return map[size_t(j + H) * W + (i + H)]; }
    void to(Count time) {
        need(t <= time, "backwards");
        constexpr int X[] = {0, 1, 0, -1}, Y[] = {1, 0, -1, 0};
        int i = x, j = y, d = h;
        Count area = a, origin = returns, recent = last;
        int l = lo, r = hi, b = bt, u = tp;
        auto p = &at(x, y);
        const ptrdiff_t offsets[] = {W, 1, -W, -1};
        for (Count k = t; k < time; ++k) {
            Byte old = *p;
            d = (d + turn[old]) & 3;
            *p = write[old];
            i += X[d];
            j += Y[d];
            if (unsigned(i + H) >= unsigned(W) || unsigned(j + H) >= unsigned(W))
                throw runtime_error("overflow");
            p += offsets[d];
            if (!*p) {
                ++area;
                *p = 1;
            }
            l = min(i, l);
            r = max(i, r);
            b = min(j, b);
            u = max(j, u);
            if (!(i | j)) {
                ++origin;
                recent = k + 1;
            }
        }
        x = i;
        y = j;
        h = d;
        t = time;
        a = area;
        lo = l;
        hi = r;
        bt = b;
        tp = u;
        returns = origin;
        last = recent;
    }
    void report(ostream &o) const {
        o << t << ',' << x << ',' << y << ',' << h << ',' << a << ',' << lo << ',' << hi << ','
          << bt << ',' << tp << ',' << returns << ',' << last << '\n';
    }
    // rim ordered south to north then west to east, inner cells omitted
    void rim(const string &name, int layers, int extra, bool atlas = false) {
        int l = lo - extra, b = bt - extra, r = hi + extra, u = tp + extra;
        need(l >= -H && b >= -H && r < H && u < H, "rim overflow");
        ofstream f(name, ios::binary);
        vector<Byte> row;
        for (int j = b; j <= u; ++j) {
            row.clear();
            for (int i = l; i <= r; ++i) {
                if (i == l + layers && min(j - b, u - j) >= layers && i <= r - layers)
                    i = r - layers + 1;
                int v = at(i, j);
                row.push_back(atlas && v ? v + 7 : v);
            }
            f.write((char *)row.data(), row.size());
        }
        f.close();
        need(bool(f), "rim not saved");
    }
};
