// Diagnostic from the physical blank walk. Count out-and-back trips at the
// origin.
#include <algorithm>
#include <array>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
constexpr int L = 32768;
using I = long long;
struct Board {
  static constexpr int B = 128;
  array<vector<unsigned char>, (L / B) * (L / B)> v;
  unsigned char &at(int x, int y) {
    x += L / 2;
    y += L / 2;
    if (x < 0 || x >= L || y < 0 || y >= L)
      throw runtime_error("spatial guard");
    auto &p = v[(x / B) * (L / B) + y / B];
    if (p.empty())
      p.resize(B * B);
    return p[(x % B) * B + y % B];
  }
};
void run(string w, I stop) {
  Board b;
  int x = 0, y = 0, d = 0, far = 0;
  int dx[] = {0, 1, 0, -1}, dy[] = {1, 0, -1, 0};
  vector<I> hist(L / 2 + 1);
  for (I t = 1; t <= stop; t++) {
    auto &c = b.at(x, y);
    d = (d + (w[c] == 'L' ? 3 : 1)) % 4;
    if (++c == w.size())
      c = 0;
    x += dx[d];
    y += dy[d];
    far = max(far, max(abs(x), abs(y)));
    if (!x && !y) {
      hist.at(far)++;
      far = 0;
    }
    if (t == stop) {
      for (int i = L / 2; i >= 1; i--)
        hist[i - 1] += hist[i];
      for (int h = 1; 2 * h <= L / 2 && hist[2 * h] >= 4 * h; h++)
        cout << w << ',' << stop << ',' << h << ',' << hist[2 * h] << ','
             << hist[2 * h] - 4 * h + 1 << '\n';
    }
  }
}
int main(int argc, char **argv) {
  if (argc != 2)
    return 2;
  for (auto w : {"LRL", "LRR", "LLLRR", "LLRRL", "LRRLL", "LLRRR", "LRRRL"})
    run(w, stoll(argv[1]));
}
