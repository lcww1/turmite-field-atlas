// Exact maximum norm about a strict record where the rising front agrees.
// Compare in world row order, including every colour, with the local origin
// fixed by the record. Never sample or hash a neighbourhood.
#include "scan.cpp"
#include <cassert>
#include <cstring>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;
constexpr int M = 3200, A = 2 * M + 1;
int ideal(int x, int y) {
  if (x >= 0)
    return 0;
  if (x == -1)
    return y < 0 ? 0 : y == 1 ? 2 : 1;
  if (y < 0)
    return x == -2 ? 1 : 2;
  return x + y == -2 ? 1 : x + y == 0 ? 3 : 2;
}
int main(int argc, char **argv) {
  int j = atoi(argv[1]), end = atoi(argv[2]);
  start(j);
  int p = R + R * W + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  T t = anchors[j].t;
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  vector<B> templ(4 * A * A);
  for (int y = -M; y <= M; y++)
    for (int x = -M; x <= M; x++) {
      int a[] = {x, y, -x, -y};
      for (int i = 0; i < 4; i++)
        templ[i * A * A + (M + y) * A + (M + x)] = ideal(a[i], a[(i + 1) % 4]);
    }
  ifstream f("marks");
  T v;
  int d, x, y;
  int k = j + 1;
  auto to = [&](T goal) {
    while (t < goal) {
      auto a = lut[h][grid[p]];
      grid[p] = a.c;
      h = a.h;
      p += a.step;
      t++;
    }
  };
  auto check = [&]() {
    to(anchors[k].t);
    assert(anchors[k].h == h &&
           p == R + W * R + anchors[k].x + W * anchors[k].y);
    k++;
  };
  while (f >> v >> d >> x >> y) {
    if (v < anchors[j].t)
      continue;
    if (v >= anchors[end].t)
      break;
    while (k <= end && anchors[k].t <= v)
      check();
    to(v);
    assert(p == R + R * W + x * D[(5 - d) & 3] + y * D[(4 - d) & 3] &&
           h == (5 - d) % 4 && grid[p] == 0);
    int cap = min(M, R - 1 - max(abs(x), abs(y))), rad = cap + 1, u = 0, w = 0,
        obs = -1;
    for (int z = 0; z < rad; z++) {
      for (int dy : {-z, z}) {
        int r = rad - 1;
        auto a1 = templ.data() + d * A * A + (dy + M) * A + M;
        auto a2 = grid + p + dy * W;
        if (!memcmp(a1 - r, a2 - r, 2 * r + 1))
          continue;
        int l = 0;
        while (a1[l] == a2[l] && a1[-l] == a2[-l])
          l++;
        int dx = a1[l] != a2[l] ? l : -l;
        int a[] = {dx, dy, -dx, -dy};
        u = a[d];
        w = a[(d + 1) % 4];
        obs = a2[dx];
        rad = max(z, l);
        if (rad == z)
          break;
      }
    }
    cout << v << " " << d << " " << x << " " << y << " " << rad - 1 << " " << u
         << " " << w << " " << obs << "\n";
  }
  while (k <= end)
    check();
}
