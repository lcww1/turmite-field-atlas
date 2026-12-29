// Stream every chain of at least four 00 pairs joined by RR,
// with all chronological record intervals as independent checkpoints.
#include "scan.cpp"
#include <algorithm>
#include <cassert>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;
struct Mark {
  T t;
  int d, x, y;
  bool operator<(const Mark &a) const { return t < a.t; }
};
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  assert(argc == 2 && j % 2 == 0 && j >= 0 && j <= 98);
  ifstream f("marks");
  vector<Mark> targets;
  Mark a;
  T lo = j * 1000000000LL, hi = lo + 2000000000;
  while (f >> a.t >> a.d >> a.x >> a.y)
    if (a.t >= lo && a.t < hi)
      targets.push_back(a);
  start(j);
  int p = R + anchors[j].x + W * (R + anchors[j].y), h = anchors[j].h;
  T t = lo;
  auto back = [&]() {
    p -= D[h];
    assert(p > W && p < N - W);
    int c = (grid[p] + 6) % 7;
    grid[p] = c;
    h = (h + (rule[c] == 'L' ? 1 : 3)) & 3;
    --t;
  };
  // Overlap up to 100,000 moves, more than twice any straight run
  // possible inside this box. Emit by the clock of the fourth LL.
  if (j)
    for (int z = 0; z < 100000; z++)
      back();
  struct Action {
    int delta, x, y;
    unsigned char c, h, b;
  };
  Action lut[4][7];
  for (int a = 0; a < 4; a++)
    for (int c = 0; c < 7; c++) {
      int q = (a + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[a][c] = {D[q],
                   D[q] == 1    ? 1
                   : D[q] == -1 ? -1
                                : 0,
                   D[q] == W    ? 1
                   : D[q] == -W ? -1
                                : 0,
                   B((c + 1) % 7),
                   B(q),
                   B(c == 0           ? 0
                     : rule[c] == 'R' ? 1
                                      : 2)};
    }
  char name[64];
  snprintf(name, 64, "depth%02d", j);
  FILE *dep = fopen(name, "w");
  assert(dep);
  bool overlap = j != 0;
  int x = p % W - R, y = p / W - R;
  unsigned hist = ~0u;
  T first = -1, last = -10;
  int count = 0, mn = W, mx = 0;
  size_t index = 0;
  T st = 0;
  int sx = 0, sy = 0, sd = 0;
  auto save = [&]() {
    if (first >= lo && first < hi)
      cout << st << ' ' << sd << ' ' << sx << ' ' << sy << ' ' << count << '\n';
  };
  // The first contact of each global record divides the trajectory into
  // half-open intervals.
  while (true) {
    T until = index < targets.size() ? targets[index].t : hi;
    if (overlap)
      until = lo;
    if (t == hi && index >= targets.size())
      until = hi + 100000;
    for (; t < until; t++) {
      auto c = grid[p];
      const auto &v = lut[h][c];
      int fx = x + int(h >= 2), fy = y + int(h == 1 || h == 2);
      int height = max(abs(fx), abs(fy));
      mn = min(mn, height);
      mx = max(mx, height);
      hist = (hist << 2) | v.b;
      if ((hist & 0x0fffffffu) == 0x00505050u) {
        // Last 14 symbols 00 RR 00 RR 00 RR 00.
        if (last + 4 != t) {
          save();
          first = t;
          st = t - 13;
          sd = (4 - h) & 3;
          int normal[] = {x, y, -x, -y};
          sx = normal[sd];
          sy = normal[(sd + 1) & 3] - 7;
          count = 4;
        } else
          count++;
        last = t;
      }
      grid[p] = v.c;
      p += v.delta;
      h = v.h;
      x += v.x;
      y += v.y;
    }
    assert(mx < R - 2);
    if (overlap) {
      overlap = false;
      mn = W;
      mx = 0;
      continue;
    }
    if (index < targets.size()) {
      auto m = targets[index++];
      int b[] = {x, y, -x, -y};
      assert(b[m.d] == m.x && b[(m.d + 1) & 3] == m.y && ((h + m.d) & 3) == 1 &&
             grid[p] == 0);
      fprintf(dep, "%lld %lld %d %d\n", t,
              index > 1 ? targets[index - 2].t : lo, mn, mx);
      mn = W;
      mx = 0;
    } else if (t == hi) {
      assert(p == R + R * W + anchors[j + 2].x + W * anchors[j + 2].y &&
             h == anchors[j + 2].h);
      fprintf(dep, "%lld %lld %d %d\n", hi,
              targets.size() ? targets.back().t : lo, mn, mx);
      if (j == 98 || last < t - 4)
        break;
    } else
      break;
  }
  save();
  assert(!fclose(dep));
}
