#include "logic.hpp"
#include <fstream>
#include <unordered_map>
struct Row {
  T s;
  int x, y, h;
  T r;
  int z, d, n, m, strip;
  T success;
  int len;
  bool seen = false, home = false;
  Trial a() const { return {R + x + W * (R + y), h, s}; }
};
string core(Trial a) {
  string s;
  for (auto [x, y] : {pair(-3, 4),
                      {-2, 2},
                      {-2, 3},
                      {-2, 4},
                      {-1, 1},
                      {-1, 2},
                      {-1, 3},
                      {-1, 4}})
    s += char('0' + (grid[a.at(x, y)] & 7));
  return s;
}
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  T t = anchors[j].t, end = anchors[j + 2].t;
  ifstream in("postplan");
  vector<Row> all;
  Row w;
  unordered_map<int, vector<pair<int, int>>> table;
  while (in >> w.s >> w.x >> w.y >> w.h >> w.r >> w.z >> w.d >> w.n >> w.m >>
         w.strip >> w.success >> w.len) {
    if (w.r >= end || w.success < t)
      continue;
    auto a = w.a();
    for (int k = w.strip ? -15 : 0; k < 9; k++) {
      int q =
          k < 0 ? a.at(u[-k - 1], v[-k - 1]) : a.at(min(0, 5 - k), min(5, k));
      grid[q] |= 8;
      table[q].push_back({all.size(), k});
    }
    all.push_back(w);
  }
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  for (; t < end; t++) {
    int c = grid[p];
    if (c >= 8) {
      bool keep = false;
      for (auto [idx, k] : table.at(p)) {
        Row &a = all[idx];
        if (a.r > t) {
          keep = true;
          continue;
        }
        if (t > a.success)
          continue;
        if (a.seen && (k != 0 || a.home))
          continue;
        int dir = (h + 4 - a.h) % 4;
        if (k < 0) {
          printf("P %lld %lld %d %d %d\n", a.s, t, -k - 1, dir, c & 7);
          keep = true;
          continue;
        }
        bool launch = k == 0 && dir == 0;
        if (!a.seen || launch) {
          Trial q = a.a();
          auto f = q.forecast();
          printf("%c %lld %lld %d %d %d %s %s\n", launch ? 'L' : 'E', a.s, t, k,
                 dir, c & 7, core(q).c_str(), f.c_str());
        }
        a.seen = true;
        if (launch)
          a.home = true;
        if (k == 0 && !a.home)
          keep = true;
      }
      if (!keep)
        c &= 7;
    }
    auto m = lut[h][c & 7];
    grid[p] = m.c | (c & 8);
    p += m.step;
    h = m.h;
    if (t + 1 == anchors[j + 1].t)
      assert(p == R + W * R + anchors[j + 1].x + W * anchors[j + 1].y &&
             h == anchors[j + 1].h);
  }
  assert(p == R + W * R + anchors[j + 2].x + W * anchors[j + 2].y &&
         h == anchors[j + 2].h);
}
