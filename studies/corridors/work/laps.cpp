#include "scan.cpp"
#include <cassert>
#include <iostream>
#include <vector>
using namespace std;
int main() {
  int j = 24;
  start(j);
  int p = R + R * W + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  const T lo = 24795138377LL, hi = 24901455975LL;
  vector<char> b(hi - lo);
  for (T t = anchors[j].t; t < hi; t++) {
    int c = grid[p];
    if (t >= lo)
      b[t - lo] = '0' + c;
    auto a = lut[h][c];
    grid[p] = a.c;
    p += a.step;
    h = a.h;
  }
  assert(h == 3 && p == R + R * W - 6874 + W * 907);
  fwrite(b.data(), 1, b.size(), stdout);
}
