// Record every departure on a predicted supply through the return forecast.
#include "scan.cpp"
#include <fstream>
#include <iostream>
#include <unordered_map>
#include <vector>
using namespace std;
struct Gain {
  T s;
  int x, y, h, n;
  T end;
  int m;
};
struct Mark {
  int id, index;
};
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  T t = anchors[j].t, stop = anchors[j + 2].t;
  vector<Gain> a;
  ifstream f("gains");
  Gain w;
  unordered_map<int, vector<Mark>> table;
  while (f >> w.s >> w.x >> w.y >> w.h >> w.n >> w.end >> w.m) {
    if (w.s + 43 >= stop || w.end <= t)
      continue;
    for (int i = 0; i <= w.m + 4; i++)
      for (int k = 0; k < 11; k++) {
        int l = k == 10 ? -1 : k;
        int u = i + min(0, 5 - l), v = i + min(l, 5);
        int q = R + W * R + w.x + W * w.y + D[w.h] * u + D[(w.h + 1) % 4] * v;
        assert(q > W && q < N - W);
        table[q].push_back({(int)a.size(), 11 * i + k});
        grid[q] |= 8;
      }
    a.push_back(w);
  }
  if (a.empty())
    return 0;
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  long long left = t;
  int hist = 0;
  for (; t < stop; t++) {
    int b = grid[p], c = b & 7;
    auto m = lut[h][c];
    int r = (rule[c] == 'R');
    if (t >= anchors[j].t + 2 && (hist >> 1) == r)
      left = t - 1;
    hist = ((hist & 1) << 1) + r;
    if (b >= 8)
      for (auto z : table.at(p)) {
        auto &a0 = a[z.id];
        if (t >= a0.s + 43 && t < a0.end)
          printf("%lld %d %lld %d %d %lld\n", a0.s, z.index, t, c,
                 (h + 4 - a0.h) % 4, t - left + 1);
      }
    grid[p] = m.c | (b & 8);
    h = m.h;
    p += m.step;
    if (t + 1 == anchors[j + 1].t)
      assert(p == R + W * R + anchors[j + 1].x + W * anchors[j + 1].y &&
             h == anchors[j + 1].h);
  }
  assert(p == R + W * R + anchors[j + 2].x + W * anchors[j + 2].y &&
         h == anchors[j + 2].h);
}
