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
// Compare an optional pair of TMK1 checkpoints on the original little-endian host.
struct Native {
    FILE *f;
    uint64_t hash = 0xcbf29ce484222325ULL;
    void take(void *p, size_t n) {
        need(fread(p, 1, n, f) == n, "native truncated");
        for (size_t i = 0; i < n; ++i)
            hash = (hash ^ ((Byte *)p)[i]) * 0x100000001b3ULL;
    }
    template <typename T> T read() {
        T u{};
        take(&u, sizeof u);
        return u;
    }
    void compare(Plane &g, const string &file, bool load = false) {
        f = fopen(file.c_str(), "rb");
        need(f, "native file");
        need(read<uint32_t>() == 0x544d4b01u, "TMK1");
        uint32_t n = read<uint32_t>();
        need(n == 396, "rule json length");
        string header(n, ' ');
        take(&header[0], n);
        string spec = R"({"stateCount":1,"symbolCount":6,"table":[)";
        for (int i = 0; i < 6; ++i) {
            if (i)
                spec += ",";
            spec += R"({"action":{"turn":{"_0":)" + to_string(string("LRRRLR")[i] == 'R' ? 1 : 3) +
                    R"(}},"nextState":1,"writeSymbol":)" + to_string((i + 1) % 6) + "}";
        }
        need(header == spec + "]}", "rule mismatch");
        need(read<Count>() == g.t && read<Count>() > 0 && read<unsigned>() == 1, "time");
        auto head = [&](int x, int y, int d) {
            need(read<unsigned>() == 0 && read<int>() == x && read<int>() == y &&
                     read<Byte>() == d && read<Byte>() == 1,
                 "head");
        };
        head(g.x, g.y, g.h);
        need(read<Byte>() == 1, "initial");
        head(0, 0, 0);
        need(read<Count>() == g.a && read<Count>() == 0 && read<Count>() == 0, "counts");
        need(read<unsigned>() == 1 && read<unsigned>() == 6, "ids");
        Count expected[6], found[6]{};
        take(expected, sizeof expected);
        need(read<Byte>() == 1 && read<int>() == g.lo && read<int>() == g.bt &&
                 read<int>() == g.hi && read<int>() == g.tp,
             "bbox");
        unsigned tiles = read<unsigned>();
        Count seen = 0;
        int lx = 0, ly = 0;
        for (unsigned k = 0; k < tiles; ++k) {
            Byte block[4616];
            take(block, sizeof block);
            int col = 0, row = 0;
            memcpy(&col, block, 4);
            memcpy(&row, block + 4, 4);
            need(!k || row > ly || (row == ly && col > lx), "tile overlap");
            lx = col;
            ly = row;
            need(col >= -g.H / 64 && col < g.H / 64 && row >= -g.H / 64 && row < g.H / 64,
                 "tile range");
            for (int j = 0; j < 64; ++j) {
                Byte *p = &g.at(64 * col, 64 * row + j);
                for (int i = 0; i < 64; ++i) {
                    int idx = 64 * j + i, v = block[8 + idx],
                        visited = (block[4104 + idx / 8] >> (idx % 8)) & 1;
                    if (load)
                        p[i] = v + visited;
                    need(v < 6 && (!v || visited) && p[i] == v + visited, "cell mismatch");
                    seen += visited;
                    if (v)
                        ++found[v];
                }
            }
        }
        uint64_t check = 0;
        need(fread(&check, 8, 1, f) == 1 && check == hash && fgetc(f) == EOF, "checksum");
        fclose(f);
        need(seen == g.a && equal(found, found + 6, expected), "symbol census");
        cerr << "Native match " << g.t << " tiles " << tiles << " cells " << Count(tiles) * 4096
             << " visited " << seen << " FNV " << hex << hash << dec << "\n";
    }
};
#ifndef IMPORT_PLANE
int main(int argc, char **argv) {
    if (argc < 2) {
        cerr << "Usage: blank WORD [native1 native2] < sorted-times.txt\n";
        return 2;
    }
    string w = argv[1];
    bool six = w == "LRRRLR";
    Plane g(w, six ? 98304 : 73728);
    cout << "t,x,y,heading,area,west,east,south,north,returns,last_return\n";
    Count t;
    while (cin >> t) {
        g.to(t);
        g.report(cout);
        if (t % 1000000000 == 0 || t % 1073741824 == 0) {
            cout.flush();
            if (t % 10000000000LL == 0)
                g.report(cerr);
        }
        if (six && (t == 100008984576LL || t == 137220849664LL)) {
            g.report(cerr);
            if (argc == 4)
                Native().compare(g, argv[t == 100008984576LL ? 2 : 3]);
        }
        if (six && t == 137220849664LL)
            g.rim("checkpoint.rim", 192, 0);
        if (!six && t == 14997281622LL)
            g.rim("eight.bin", 96, 19, true);
    }
}
#endif
