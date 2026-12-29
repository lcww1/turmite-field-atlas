#include "scan.cpp"
#include <fstream>
#include <iostream>
#include <unordered_map>
#include <vector>
using namespace std;
struct Spot {
  T t;
  int i, k, h;
};
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  T t = anchors[j].t;
  unordered_map<int, vector<Spot>> watch;
  ifstream in("all_direct");
  T s;
  int x, y, h0, n;
  while (in >> s >> x >> y >> h0 >> n) {
    if (s <= t)
      continue;
    for (int i = 0; i < n; i++)
      for (int k = 0; k <= 8; k++) {
        int pos = (R + y) * W + R + x + (i + min(0, 5 - k)) * D[h0] +
                  (i + min(k, 5)) * D[(h0 + 1) % 4];
        grid[pos] |= 8;
        watch[pos].push_back({s, i, k, h0});
      }
  }
  if (watch.empty())
    return 0;
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int h = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[h], B(h), B((c + 1) % 7)};
    }
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  for (int l = j + 1; l <= j + 2; l++) {
    for (; t < anchors[l].t; t++) {
      int c = grid[p];
      if (c >= 8)
        for (auto a : watch.at(p))
          if (t < a.t)
            printf("%lld %lld %d %d %d %d\n", a.t, t, a.i, a.k,
                   (h + 4 - a.h) % 4, c & 7);
      auto m = lut[h][c & 7];
      grid[p] = m.c | (c & 8);
      p += m.step;
      h = m.h;
    }
    assert(p == R + W * R + anchors[l].x + W * anchors[l].y &&
           h == anchors[l].h);
  }
}
