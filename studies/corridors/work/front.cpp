#include "scan.cpp"
#include <cassert>
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  assert(!(j % 2) && j >= 0 && j <= 98);
  start(j);
  int p = R + anchors[j].x + W * (R + anchors[j].y), h = anchors[j].h;
  int hi = p % W, lo = hi, up = p / W, dn = up;
  const int length = 2000000000;
  Move tr[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int nh = (i + (rule[c] == 'L' ? 3 : 1)) & 3;
      tr[i][c] = {D[nh], B(nh), B((c + 1) % 7)};
    }
  int x = hi, y = up;
  int dx[] = {0, 1, 0, -1}, dy[] = {1, 0, -1, 0};
  for (int i = 0; i < length; i++) {
    auto c = grid[p];
    auto z = tr[h][c];
    if (x >= hi || y >= up || x <= lo || y <= dn) {
      hi = max(x, hi);
      lo = min(x, lo);
      up = max(y, up);
      dn = min(y, dn);
      assert(hi < W - 2 && lo > 1 && up < W - 2 && dn > 1);
      printf("%lld %d %d %d %d\n", anchors[j].t + i, x - R, y - R, h, c);
    }
    grid[p] = z.c;
    h = z.h;
    p += z.step;
    x += dx[h];
    y += dy[h];
  }
  assert(h == anchors[j + 2].h &&
         p == R + anchors[j + 2].x + W * (R + anchors[j + 2].y) && x == p % W &&
         y == p / W);
}
