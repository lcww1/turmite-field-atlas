#include "scan.cpp"
#include <fstream>
#include <iostream>
using namespace std;
int K(int x, int y) {
  if (x >= 0)
    return 0;
  if (x == -1)
    return y < 0 ? 0 : y == 1 ? 2 : 1;
  if (y < 0)
    return x == -2 ? 1 : 2;
  return x + y == -2 ? 1 : x + y == 0 ? 3 : 2;
}
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  T t = anchors[j].t, T0, st;
  int d, n, z, r, k;
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  ifstream f("targets");
  while (f >> T0 >> d >> n >> z >> r >> k >> st) {
    if (T0 < anchors[j].t || T0 >= anchors[j + 2].t)
      continue;
    auto go = [&](T goal) {
      assert(t <= goal);
      while (t < goal) {
        auto m = lut[h][grid[p]];
        grid[p] = m.c;
        h = m.h;
        p += m.step;
        t++;
      }
    };
    int U = D[(5 - d) % 4], V = D[(4 - d) % 4], o = R + W * R + n * U + z * V;
    go(T0);
    assert(p == o - r * U + (r - 2 * k) * V && (d + h) % 4 == 1);
    go(T0 + 42 * (r - 2));
    assert(p == o - 2 * U + (2 - 2 * k) * V && (h + d) % 4 == 1);
    string s;
    for (int a = 0; a < 4 * k + 50; a++) {
      s += char('0' + grid[p]);
      go(t + 1);
    }
    int dist = k + 2, ux = 0, uy = 0, c = -1;
    for (int x = -k - 1; x <= k + 1; x++)
      for (int y = -k - 1; y <= k + 1; y++) {
        int b = grid[o + (1 + x) * U + (y - 1) * V];
        if (b != K(x, y) && max(abs(x), abs(y)) < dist) {
          dist = max(abs(x), abs(y));
          ux = x;
          uy = y;
          c = b;
        }
      }
    cout << T0 << " " << t << " " << (p == o + U - V && (h + d) % 4 == 1) << " "
         << dist - 1 << " " << ux << " " << uy << " " << c << " " << s << "\n";
  }
}
