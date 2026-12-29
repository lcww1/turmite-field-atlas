#include "scan.cpp"
#include <cassert>
#include <iostream>
#include <vector>
using namespace std;
int main() {
  for (int j : {24, 64}) {
    start(j);
    int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
    T t = anchors[j].t;
    Move lut[4][7];
    for (int a = 0; a < 4; a++)
      for (int c = 0; c < 7; c++) {
        int q = (a + (rule[c] == 'L' ? 3 : 1)) % 4;
        lut[a][c] = {D[q], B(q), B((c + 1) % 7)};
      }
    auto next = [&]() {
      auto z = lut[h][grid[p]];
      h = z.h;
      grid[p] = z.c;
      p += z.step;
      t++;
    };
    if (j == 24) {
      while (t < 24795324935LL)
        next();
      assert(p == R + W * R - 6082 + W * 115 && h == 3);
      FILE *f = fopen("patch", "wb");
      assert(f);
      for (int y = -3200; y <= 2000; y++)
        for (int x = -2000; x <= 3200; x++)
          putc(grid[p - x - W * y], f);
      fclose(f);
      f = fopen("literal", "wb");
      assert(f);
      while (t < 24901455975LL) {
        if (grid[p] < 7) {
          putc(grid[p] + '0', f);
          grid[p] += 8;
        }
        auto z = lut[h][grid[p] & 7];
        h = z.h;
        grid[p] = 8 + z.c;
        p += z.step;
        t++;
      }
      fclose(f);
    } else {
      for (T goal : {65324913786LL, 65325740256LL}) {
        while (t < goal)
          next();
        int lev = goal == 65324913786LL ? 9259 : 9260;
        assert(p == R + W * R + W * lev - (9708 - lev) && h == 0);
        FILE *f = fopen(lev == 9259 ? "northA" : "northB", "wb");
        assert(f);
        for (int y = -1876; y <= 1876; y++)
          for (int x = -1876; x <= 1876; x++)
            putc(grid[p + x * W - y], f);
        for (int y = 0; y < 3780; y++) {
          putc(grid[p - y], f);
          putc(grid[p - W - y], f);
        }
        fclose(f);
      }
    }
    free(grid);
  }
}
