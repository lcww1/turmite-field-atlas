#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <zstd.h>
using namespace std;
constexpr int W = 24576, R = W / 2, D[] = {W, 1, -W, -1}, N = W * W;
using B = unsigned char;
struct Move {
  int step;
  B h, c;
};
int main() {
  FILE *ref = fopen("reference", "r");
  assert(ref);
  Move lut[4][7];
  for (int h = 0; h < 4; h++)
    for (int c = 0; c < 7; c++) {
      int l = (h + ("LRRRLLR"[c] == 'L' ? 3 : 1)) % 4;
      lut[h][c] = {D[l], B(l), B((c + 1) % 7)};
    }
  B *g = (B *)calloc(N, 1);
  assert(g);
  int h = 0, p = R * W + R;
  for (int j = 1; j <= 100; j++) {
    for (int i = 0; i < 1000000000; i++) {
      Move m = lut[h][g[p]];
      g[p] = m.c;
      p += m.step;
      h = m.h;
      if ((unsigned)(p % W - 32) >= W - 64 ||
          (unsigned)(p - 32 * W) >= N - 64 * W)
        abort();
    }
    long long T;
    int x, y, z;
    assert(fscanf(ref, "%lld,%d,%d,%d", &T, &x, &y, &z) == 4 &&
           T == 1000000000LL * j && x + R + (y + R) * W == p && z == h);
    if (j % 2 == 0 && j < 100) {
      char name[60];
      snprintf(name, sizeof name, "snap/%02d", j);
      FILE *f = fopen("snap/tmp", "wb");
      assert(f);
      const int step = W * 256;
      size_t cap = ZSTD_compressBound(step);
      auto buf = new B[cap];
      for (int k = 0; k < N; k += step) {
        size_t n = ZSTD_compress(buf, cap, g + k, step, 1);
        assert(!ZSTD_isError(n));
        assert(fwrite(&n, sizeof(size_t), 1, f) == 1 &&
               fwrite(buf, 1, n, f) == n);
      }
      delete[] buf;
      assert(!fclose(f));
      assert(!rename("snap/tmp", name));
    }
    printf("%lld,%d,%d,%d\n", T, x, y, z);
    fflush(stdout);
  }
}
