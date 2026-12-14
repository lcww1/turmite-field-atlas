// Sparse physical-coordinate walker. Raw departure counts also distinguish virgin cells.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using Num = uint64_t;
static void insist(bool check, const char *context) {
    if (!check)
        throw runtime_error(context);
}
struct Sparse {
    static constexpr int d = 128;
    using Key = pair<int, int>;
    map<Key, unique_ptr<Num[]>> a;
    int side(int x) { return x < 0 ? (x + 1) / d - 1 : x / d; }
    Num *tile(int i, int j) {
        auto &p = a[{i, j}];
        if (!p) {
            insist(a.size() < 10000, "memory cap");
            p = make_unique<Num[]>(d * d);
        }
        return p.get();
    }
    void save(const string &f) {
        ofstream out(f);
        for (auto &it : a)
            for (int j = 0; j < d; j++)
                for (int i = 0; i < d; i++)
                    if (auto v = it.second[j * d + i])
                        out << it.first.first * d + i << ',' << it.first.second * d + j << ',' << v
                            << '\n';
    }
};
struct Path {
    int x = 0, y = 0, d = 0, l = 0, r = 0, b = 0, u = 0;
    Num t = 0, A = 1, origin = 0, last = 0, peak = 0;
    string w;
    Sparse board;
    static constexpr int dx[4] = {0, 1, 0, -1}, dy[4] = {1, 0, -1, 0};
    int step[256]{};
    Path(const string &rule) : w(rule) {
        insist(!w.empty() && w.size() <= 256 && w.find_first_not_of("LR") == string::npos, "rule");
        for (int i = 0; i < 256; i++)
            step[i] = w[i % w.size()] == 'L' ? 3 : 1;
    }
    void record(ostream &out, Num old, Num maxindex) {
        out << t << ',' << A << ',' << x << ',' << y << ',' << d << ',' << l << ',' << r << ',' << b
            << ',' << u << ',' << origin << ',' << last << ',' << old << ',' << maxindex << ','
            << peak << '\n';
    }
    void go(int target, Num cap, string path, bool save) {
        ofstream ex(path + ".extents.csv"), samples(path + ".samples.csv");
        for (auto f : {&ex, &samples})
            *f << "t,area,x,y,d,west,east,south,north,returns,last_return,prior_read,max_read,peak_"
                  "read\n";
        Num next = 1000, m = 0, power = 1024;
        int word = w.size();
        while (u < target && t < cap) {
            constexpr int D = Sparse::d;
            int bx = board.side(x) * D, by = board.side(y) * D;
            auto grid = board.tile(bx / D, by / D);
            while (unsigned(x - bx) < D && unsigned(y - by) < D) {
                Num &c = grid[(y - by) * D + x - bx];
                Num raw = c++;
                d = (d + step[word == 16 ? (raw & 15) : (raw % word)]) & 3;
                x += dx[d];
                y += dy[d];
                ++t;
                if (!(x | y)) {
                    origin++;
                    last = t;
                }
                m = max(m, raw);
                peak = max(peak, raw);
                bool more =
                    unsigned(x - bx) < D && unsigned(y - by) < D
                        ? !grid[(y - by) * D + x - bx]
                        : !board.tile(
                              board.side(x),
                              board.side(y))[(unsigned(y) & (D - 1)) * D + (unsigned(x) & (D - 1))];
                A += more;
                if (x < l || x > r || y < b || y > u) {
                    l = min(l, x);
                    r = max(r, x);
                    b = min(b, y);
                    u = max(u, y);
                    record(ex, raw, m);
                    if (d == 0 && !(y & 63))
                        ex.flush();
                    m = 0;
                }
                if (t == next || t == power || t == cap || u == target) {
                    record(samples, raw, m);
                    samples.flush();
                    record(cout, raw, m);
                    cout.flush();
                    if (t == next)
                        next *= 10;
                    if (t == power)
                        power *= 2;
                }
                if (u == target || t == cap)
                    break;
                if (max({-l, r, -b, u}) > 4096) {
                    cerr << "extent cap\n";
                    return;
                }
            }
        }
        if (save)
            board.save(path + ".start.csv");
    }
};
int main(int argc, char **argv) {
    if (argc < 5 || argc > 6)
        return 1;
    Path q(argv[1]);
    q.go(stoi(argv[2]), stoull(argv[3]), argv[4], argc == 6);
}
