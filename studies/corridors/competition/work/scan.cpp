#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <zstd.h>
using namespace std;
using B = uint8_t;
using T = long long;
constexpr int W = 24576, R = W / 2, N = W * W, D[] = {W, 1, -W, -1},
              block = 256 * W;
struct Move {
  int step;
  B h, c;
};
struct Pose {
  T t;
  int x, y, h;
};
Pose anchors[101];
B *grid;
void start(int j) {
  grid = (B *)calloc(N, 1);
  assert(grid);
  FILE *f = fopen("reference", "r");
  assert(f);
  for (int k = 1; k <= 100; k++) {
    auto &a = anchors[k];
    assert(fscanf(f, "%lld,%d,%d,%d", &a.t, &a.x, &a.y, &a.h) == 4 &&
           a.t == 1000000000LL * k);
  }
  fclose(f);
  if (!j)
    return;
  char name[64];
  snprintf(name, sizeof name, "snap/%02d", j);
  f = fopen(name, "rb");
  assert(f);
  size_t cap = ZSTD_compressBound(block), n;
  auto b = new B[cap];
  for (int i = 0; i < N; i += block) {
    assert(fread(&n, sizeof n, 1, f) == 1 && n <= cap &&
           fread(b, 1, n, f) == n);
    assert(ZSTD_decompress(grid + i, block, b, n) == block);
  }
  fclose(f);
  delete[] b;
}
constexpr char rule[] = "LRRRLLR";
