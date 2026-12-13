#pragma once
#include <algorithm>
#include <array>
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <stdexcept>
using namespace std;
using Step = int64_t;
using Cell = uint8_t;
inline void require(bool b, const string &msg) {
    if (!b)
        throw runtime_error(msg);
}
constexpr int DX[] = {0, 1, 0, -1}, DY[] = {1, 0, -1, 0};
struct Box {
    int l, r, b, u;
    int width() const { return r - l + 1; }
    int height() const { return u - b + 1; }
    int depth(int x, int y) const { return min(min(x - l, r - x), min(y - b, u - y)); }
    Box pad(int n) const { return {l - n, r + n, b - n, u + n}; }
    void add(int x, int y) {
        l = min(l, x);
        r = max(r, x);
        b = min(b, y);
        u = max(u, y);
    }
};
struct Head {
    Step t;
    int x, y, d;
    Step area;
    Box box;
};
struct Band {
    Box outer, inner;
    vector<Cell> cells;
    Band(Box bounds, int layers) : outer(bounds), inner(bounds.pad(-layers)) {
        require(inner.width() > 0 && inner.height() > 0, "invalid layers");
        cells.resize(size_t(bounds.width()) * bounds.height() -
                     size_t(inner.width()) * inner.height());
    }
    size_t key(int x, int y) const {
        if (outer.depth(x, y) < 0 || inner.depth(x, y) >= 0)
            throw runtime_error("outside stored band at " + to_string(x) + "," + to_string(y));
        size_t offset = size_t(y - outer.b) * outer.width() + x - outer.l;
        size_t past =
            clamp(y - inner.b + (x > inner.r && y <= inner.u && y >= inner.b), 0, inner.height());
        return offset - past * inner.width();
    }
    Cell &ref(int x, int y) { return cells[key(x, y)]; }
    Cell at(int x, int y) const { return cells[key(x, y)]; }
    template <typename F> void each(F f) const {
        for (int j = outer.b; j <= outer.u; ++j)
            for (int i = outer.l; i <= outer.r; ++i) {
                if (i == inner.l && j >= inner.b && j <= inner.u)
                    i = inner.r + 1;
                f(i, j);
            }
    }
    void load(Band const &src) {
        require(this != &src, "self load");
        // A previous traversal may have written in extra layers outside the source.
        // Reset all halo cells, including on a second load of the initial rim.
        std::fill(cells.begin(), cells.end(), 0);
        each([&](int x, int y) {
            if (src.outer.depth(x, y) >= 0)
                ref(x, y) = src.at(x, y);
        });
    }
    void input(string filename) {
        ifstream f(filename, ios::binary);
        require(bool(f), "input");
        f.read((char *)cells.data(), cells.size());
        require(f.good() && f.peek() == EOF, "input size");
    }
    void save(string filename) const {
        ofstream f(filename, ios::binary);
        f.write((const char *)cells.data(), cells.size());
        f.close();
        require(bool(f), "output");
    }
};
struct Walk {
    string word;
    Head p;
    Band field;
    Walk(string rule, Head start, int layers, int extra)
        : word(rule), p(start), field(p.box.pad(extra), layers + extra) {}
    int go() {
        int code = field.at(p.x, p.y);
        if (!code || code > int(word.size()))
            throw runtime_error("bad colour");
        p.d = (p.d + (word[code - 1] == 'L' ? 3 : 1)) & 3;
        field.ref(p.x, p.y) = code % word.size() + 1;
        p.x += DX[p.d];
        p.y += DY[p.d];
        p.t++;
        Cell &next = field.ref(p.x, p.y);
        if (!next) {
            next = 1;
            ++p.area;
        }
        bool grows = p.box.depth(p.x, p.y) < 0;
        p.box.add(p.x, p.y);
        return grows ? p.d : -1;
    }
};
inline constexpr Head SIX{
    137220849664LL, 15538, 46012, 2, 8476606453LL, {-46057, 46077, -46012, 46013}};
