#include <algorithm>
#include <cassert>
#include <cstdio>
#include <iostream>
#include <vector>
using namespace std;
const int W = 14337, R = W / 2, N = W * W, D[4] = {W, 1, -W, -1};
using T = long long;
const T zero = 24795324935LL, stop = 24905361802LL;
const char w[] = "LRRRLLR", bit[] = "0010111";
int main(int argc, char **argv) {
  FILE *source = fopen(argv[1], "rb");
  assert(source);
  vector<unsigned char> mask(N, 127), phase(N, 7), lock(N), beta(N);
  unsigned char table[128][7];
  int dir[4][7];
  for (int h = 0; h < 4; h++)
    for (int c = 0; c < 7; c++)
      dir[h][c] = (h + (w[c] == 'R' ? 1 : 3)) % 4;
  for (int m = 0; m < 128; m++)
    for (int c = 0; c < 7; c++) {
      int z = 0;
      for (int i = 0; i < 7; i++)
        if ((m >> i & 1) && w[i] == w[c])
          z |= 1 << ((i + 1) % 7);
      table[m][c] = z;
    }
  int h = 3, p = R + W * R - 6082 + 115 * W, edits = 0, flips = 0;
  T t = zero;
  char buf[65536];
  int crit[] = {6076 + R + R * W - 1442 * W, 6079 + R + R * W - 1445 * W};
  while (size_t n = fread(buf, 1, sizeof(buf), stdin)) {
    for (size_t j = 0; j < n; j++, t++) {
      int c = buf[j] - '0';
      assert(0 <= c && c < 7);
      int m = mask[p];
      if (phase[p] == 7) {
        int k = fgetc(source) - '0';
        assert(k >= 0 && k < 7);
        phase[p] = k;
        for (int i = 0; i < 7; i++)
          if (bit[i] == bit[k])
            beta[p] |= 1 << i;
      }
      auto pos = [&]() {
        cout << t << " " << p % W - R << " " << p / W - R << " " << h << " "
             << c << " " << int(phase[p]) << " " << m << " " << edits << " "
             << flips << "\n";
      };
      if (p == crit[0] || p == crit[1]) {
        cout << "critical ";
        pos();
      }
      if (t == stop) {
        assert(table[m][c] == 0);
        cout << "stop ";
        pos();
        assert(fgetc(source) == EOF);
        return 0;
      }
      if (w[phase[p]] != w[c] && !lock[p]) {
        lock[p] = 1;
        edits++;
        cout << "edit ";
        pos();
      }
      if (beta[p] && !table[beta[p]][c]) {
        flips++;
        cout << "flip ";
        pos();
      }
      phase[p] = (phase[p] + 1) % 7;
      beta[p] = table[beta[p]][c];
      mask[p] = table[m][c];
      assert(mask[p]);
      h = dir[h][c];
      p += D[h];
      assert(abs(p % W - R) < R && abs(p / W - R) < R);
    }
  }
}
