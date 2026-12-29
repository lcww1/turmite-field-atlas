// First later contact with the protected old and new intervals.
// Upper five bits count active watches. The low three are the colour.
#include "scan.cpp"
#include <algorithm>
#include <cassert>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;
struct Watch {
  T t;
  int d, x, y, n;
  T alarm() const { return t + 4 * n - 2; }
  int normal() const { return D[(5 - d) & 3]; }
  int along() const { return D[(4 - d) & 3]; }
  int base() const { return R + R * W + x * normal() + y * along(); }
  int test(int a) {
    int p = base(), m = normal(), k = along(), bad = 0;
    assert(max(abs(x), max(abs(y), abs(y + 2 * n))) < R - 4);
    for (int j = -1; j <= 2 * n; j++) {
      if (j >= 0 && j < 2 * n) {
        auto &z = grid[p + j * k];
        bad += (z & 7) != 1;
        assert(int(z) + a < 256 && int(z) + a >= 0);
        z += a;
      }
      auto &v = grid[p + m + j * k];
      bad += (v & 7) != 0;
      assert(int(v) + a < 256 && int(v) + a >= 0);
      v += a;
    }
    return bad;
  }
};
int main(int argc, char **argv) {
  int j = atoi(argv[1]), end = atoi(argv[2]);
  assert(end <= 100 && end > j);
  T lo = j * 1000000000LL, hi = end * 1000000000LL;
  start(j);
  int p = R + anchors[j].x + W * (R + anchors[j].y), h = anchors[j].h;
  vector<Watch> list, active;
  Watch w;
  ifstream f("watch");
  while (f >> w.t >> w.d >> w.x >> w.y >> w.n)
    if (w.alarm() >= lo && w.alarm() < hi)
      list.push_back(w);
  sort(list.begin(), list.end(),
       [](auto a, auto b) { return a.alarm() < b.alarm(); });
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  T t = lo;
  size_t next = 0;
  for (int e = j + 1; e <= 100; e++) {
    T finish = anchors[e].t;
    while (t < finish) {
      T stop = next < list.size() ? min(list[next].alarm(), finish) : finish;
      for (; t < stop; t++) {
        auto v = grid[p];
        if (v >= 8) {
          int x = p % W - R, y = p / W - R, coord[] = {x, y, -x, -y};
          for (int i = int(active.size()) - 1; i >= 0; i--) {
            auto a = active[i];
            int u = coord[a.d] - a.x, r = coord[(a.d + 1) % 4] - a.y;
            if ((u == 0 && 0 <= r && r < 2 * a.n) ||
                (u == 1 && -1 <= r && r <= 2 * a.n)) {
              int below = grid[a.base() - a.along()] & 7;
              assert(!a.test(-8));
              cout << a.t << " " << t << " " << u << " " << r << " "
                   << ((h + a.d) & 3) << " " << below << "\n";
              active[i] = active.back();
              active.pop_back();
            }
          }
          v = grid[p];
          assert(v < 7);
          if (t >= hi && active.empty())
            return 0;
        }
        const auto &m = lut[h][v];
        grid[p] = m.c;
        p += m.step;
        h = m.h;
      }
      if (t < finish) {
        auto a = list[next++];
        assert(t == a.alarm() &&
               p == a.base() - a.normal() + (2 * a.n - 1) * a.along() &&
               ((h + a.d) & 3) == 3);
        int b = a.test(0);
        if (b)
          cout << a.t << " -1 " << b << " 0 0 0\n";
        else {
          a.test(8);
          active.push_back(a);
        }
      }
    }
    assert(p == R + R * W + anchors[e].x + W * anchors[e].y &&
           h == anchors[e].h);
    if (e >= end && active.empty())
      return 0;
    if (e >= end)
      cerr << j << " " << e << " " << active.size() << "\n";
  }
  for (auto &a : active)
    cout << a.t << " -2 0 0 0 0\n";
}
