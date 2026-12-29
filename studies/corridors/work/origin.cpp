#include "scan.cpp"
#include <cassert>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;
const T lo = 24795324935LL, stop = 24905361803LL;
int main() {
  start(24);
  int p = R + R * W + anchors[24].x + W * anchors[24].y, h = anchors[24].h;
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  for (T t = anchors[24].t; t < lo; t++) {
    auto a = lut[h][grid[p]];
    grid[p] = a.c;
    p += a.step;
    h = a.h;
  }
  assert(p == R + R * W - 6082 + 115 * W && h == 3);
  // At first visits to the forecast trajectory, save the literal old colour,
  // using a bitmap in the upper bits of the blank-replayed tile.
  vector<B> buf(1 << 16);
  T t = lo;
  while (t < stop) {
    int n = fread(buf.data(), 1, buf.size(), stdin);
    assert(n > 0);
    for (int i = 0; i < n && t < stop; i++, t++) {
      if (grid[p] < 7) {
        putchar('0' + grid[p]);
        grid[p] += 8;
      }
      auto a = lut[h][buf[i] - '0'];
      p += a.step;
      h = a.h;
    }
  }
}
