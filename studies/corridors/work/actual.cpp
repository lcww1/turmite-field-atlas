// Independent replay of the measured words from first-read colours.
#include <algorithm>
#include <cassert>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>
using namespace std;
using B = unsigned char;
using T = long long;
constexpr int R = 7100, W = 2 * R + 1, D[4] = {W, 1, -W, -1}, A = 5201;
const string rule = "LRRRLLR";
int K(int x, int y) {
  if (x >= 0)
    return 0;
  if (x == -1)
    return y < 0 ? 0 : y == 1 ? 2 : 1;
  if (y < 0)
    return x == -2 ? 1 : 2;
  return x + y == -2 ? 1 : x + y == 0 ? 3 : 2;
}
int writes(int x, int y) {
  if (y < 0)
    return (x == -2 || x == -1 || (x == 0 && y == -1));
  return x == 0 && y == 0 ? 2 : x == -1 || x == 0;
}
int main() {
  vector<B> g(W * W, 7), patch(A * A);
  FILE *source = fopen("literal", "rb"), *word = fopen("word", "rb"),
       *orig = fopen("patch", "rb");
  assert(source && word && orig &&
         fread(patch.data(), 1, A * A, orig) == A * A);
  auto offset = [](int u, int v) {
    assert(u >= -2000 && u <= 3200 && v >= -3200 && v <= 2000);
    return (v + 3200) * A + 2000 + u;
  };
  T t = 24795324935LL;
  int h = 3, x = -6082, y = 115, p = x + R + (y + R) * W;
  fseek(word, t - 24795138377LL, SEEK_SET);

  for (int i = 6082; i < 6874; i++) {
    int s = i - 6082;
    assert(x == -i && y == i - 5967 && h == 3);
    T begin = t;
    int r = min(i - 5332, 1277);
    auto cell = [&](int u, int v) { return int(patch[offset(s + u, v - s)]); };
    if (i == 6082 || i == 6610 || i == 6873)
      for (int u = -r; u <= r; u++)
        for (int v = -r; v <= r; v++)
          assert(cell(u, v) == K(u, v));
    int bad = 0;
    for (int j = -r; j < 0; j++)
      for (int k = -r - 2; k < -r; k++)
        if (cell(j, k) != K(j, k)) {
          bad++;
          assert(j == -1277 && k == -1279 && cell(j, k) == 4);
        }
    int hits = 0, extra = 0, exact = 0;
    int stamps[6000][3] = {};
    int oldh = h;
    do {
      int u = -x - i, v = i - 5967 - y;
      int c = g[p];
      if (c == 7)
        c = fgetc(source) - '0';
      assert(c >= 0 && c < 7 && c + '0' == fgetc(word));
      if (u >= -r && u <= r + 2 && v >= -r - 2 && v <= r) {
        auto &k = patch[offset(s + u, v - s)];
        assert(k == c);
        k = (c + 1) % 7;
        hits++;
        int charge = writes(u, v);
        if (!charge)
          extra++;
        else if (++stamps[v + r + 2][u + 2] == charge)
          exact += charge;
        else if (stamps[v + r + 2][u + 2] > charge)
          extra++;
      } else if (-x - 6082 >= -2000 && -x - 6082 <= 3200 && 115 - y >= -3200 &&
                 115 - y <= 2000) {
        auto &k = patch[offset(-x - 6082, 115 - y)];
        assert(k == c);
        k = (c + 1) % 7;
      }
      g[p] = (c + 1) % 7;
      oldh = h;
      h = (h + (rule[c] == 'R' ? 1 : 3)) % 4;
      p += D[h];
      x += (h == 1) - (h == 3);
      y += (h == 0) - (h == 2);
      t++;
      assert(max(abs(x), abs(y)) < R);
    } while (x >= -i);
    cout << i << " " << begin << " " << t - begin << " " << r << " " << bad
         << " " << hits << " " << extra << " " << exact << " " << (4 * r + 8)
         << "\n";
    assert(bad == (i >= 6609) && hits == 4 * r + 8 && extra == 0 &&
           exact == hits);
    assert(oldh == 0);
  }
  assert(t == 24901455975LL && fgetc(source) == EOF && fgetc(word) == EOF);
}
