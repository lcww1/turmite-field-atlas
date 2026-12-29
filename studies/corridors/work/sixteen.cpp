// Same normalized shape, independent sixteen-letter blank simulation.
#include <algorithm>
#include <cassert>
#include <cstdio>
#include <cstring>
#include <vector>
using namespace std;
using B = unsigned char;
using T = long long;
const int W = 29000, H = W / 2, M = 2200, A = 2 * M + 1;
const int dx[] = {0, 1, 0, -1}, dy[] = {1, 0, -1, 0};
int model(int u, int v) {
  if (u >= 0)
    return 0;
  if (u == -1)
    return v < 0 ? 0 : v == 1 ? 2 : 1;
  if (v < 0)
    return 1 + (u < -2);
  if (u + v == 0)
    return 3;
  if (u + v == -2)
    return 1;
  return 2;
}
int main() {
  vector<B> g(W * W), view(4 * A * A);
  for (int d = 0; d < 4; d++)
    for (int j = -M; j <= M; j++)
      for (int i = -M; i <= M; i++)
        view[(d * A + M + j) * A + M + i] =
            model(i * dx[d] + j * dy[d], j * dx[d] - i * dy[d]);
  int x = 0, y = 0, h = 0, f[4] = {}, p = H * W + H;
  const char w[] = "LRRRRRRLLLLLRRLR";
  int next[4][16];
  for (int d = 0; d < 4; d++)
    for (int c = 0; c < 16; c++)
      next[d][c] = (d + (w[c] == 'R' ? 1 : 3)) % 4;
  T t = 0;
  int old = -1;
  for (T limit : {4265092644LL, 10652305407LL}) {
    for (; t < limit; t++) {
      if (y > f[0] || x > f[1] || -y > f[2] || -x > f[3]) {
        int n = x * dx[h] + y * dy[h], z = y * dx[h] - x * dy[h];
        assert(f[h] + 1 == n && g[p] == 0 && n + M + 5 < H);
        f[h] = n;
        int r = M + 1;
        for (int k = 0; k < r; k++)
          for (int j : {k, -k}) {
            auto b = &view[(h * A + j + M) * A + M], a = &g[p + j * W];
            if (!memcmp(a - r + 1, b - r + 1, 2 * r - 1))
              continue;
            int l = 0;
            while (a[l] == b[l] && a[-l] == b[-l])
              l++;
            r = max(k, l);
            if (r == k)
              break;
          }
        int span = 0;
        for (int q = p - (W * dy[h] + dx[h]) + W * dx[h] - dy[h];
             w[g[q]] == 'R'; q += W * dx[h] - dy[h])
          span++;
        printf("%lld %d %d %d %d %d %d\n", t, h, n, z, r - 1, span, old);
      }
      int c = g[p];
      h = next[h][c];
      old = (w[c] == 'R');
      g[p] = (c + 1) & 15;
      x += dx[h];
      y += dy[h];
      p += dx[h] + W * dy[h];
    }
    if (t == 4265092644LL)
      assert(x == -3122 && y == 4698 && h == 0);
    else
      assert(x == 4450 && y == 3167 && h == 1);
  }
}
