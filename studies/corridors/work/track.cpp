#include <algorithm>
#include <cassert>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;
const int W = 14337, R = W / 2, N = W * W, D[4] = {W, 1, -W, -1};
using T = long long;
const T zero = 24795324935LL, warn = 24900832582LL, fail = 24901084376LL;
const char w[] = "LRRRLLR";
int main() {
  // Start with every colour possible at every site.
  vector<unsigned char> mask(N, 127), phase(N, 7), seen(N);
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
  int h = 3, p = R + W * R - 6082 + 115 * W;
  T t = zero;
  bool clean = true;
  char buf[65536];
  while (size_t n = fread(buf, 1, sizeof(buf), stdin)) {
    for (size_t j = 0; j < n; j++, t++) {
      int c = buf[j] - '0';
      assert(c >= 0 && c < 7);
      int e = phase[p], m = mask[p];
      if (t == warn || t == fail || t == 24900916935LL || t == 24901026869LL)
        cout << "checkpoint " << t << " " << p % W - R << " " << p / W - R
             << " " << h << " " << c << " " << e << " " << m << endl;
      if (clean && e < 7 && e != c) {
        clean = false;
        cout << "first colour conflict " << t << " " << p % W - R << " "
             << p / W - R << " " << h << " " << c << " " << e << endl;
      }
      if (t >= warn && p % W - R >= 5973 && p % W - R <= 6064 &&
          p % W - p / W == 7312 && t <= fail + 200) {
        if (!seen[p]++)
          cout << "stripe " << t << " " << p % W - R << " " << h << " " << c
               << " " << e << " " << m << "\n";
        else
          cout << "again " << t << " " << p % W - R << " " << h << " " << c
               << " " << e << " " << m << "\n";
      }
      if (!(mask[p] = table[m][c])) {
        cout << "first turn conflict " << t << " " << p % W - R << " "
             << p / W - R << " " << h << " " << c << " " << e << " " << m
             << endl;
        return 0;
      }
      phase[p] = (c + 1) % 7;
      h = dir[h][c];
      p += D[h];
      assert(abs(p % W - R) < R && abs(p / W - R) < R);
    }
  }
  cout << "end " << t << " " << p % W - R << " " << p / W - R << " " << h
       << endl;
}
