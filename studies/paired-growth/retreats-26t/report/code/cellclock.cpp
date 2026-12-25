// Replay only blocks with a nonzero count change in a watched set.
// Check every count, last-departure timestamp, clock and endpoint heading.
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using U = uint64_t;
constexpr int W = 132, N = W * 152, O = 76 * W + 55;
constexpr int delta[] = {W, 1, -W, -1}, turn[] = {1, 3, 3, 3, 3, 1, 1, 1, 1, 1};
struct Site {
  U count, last;
  bool operator==(const Site &) const = default;
};
static_assert(sizeof(Site) == 16);
using Ledger = array<Site, N>;
Ledger a, b;
uint8_t d[N], watch[N];
void check(bool ok) {
  if (!ok)
    throw runtime_error("bad replay");
}
int main(int argc, char **argv) {
  check(argc == 2);
  ifstream f(argv[1], ios::binary);
  f.exceptions(ios::badbit | ios::failbit);
  int x, y, h, X, Y, H;
  U t, T, off, off2;
  check(bool(cin >> off >> t >> x >> y >> h >> off2 >> T >> X >> Y >> H));
  f.seekg(off);
  f.read((char *)a.data(), sizeof a);
  f.seekg(off2);
  f.read((char *)b.data(), sizeof b);
  int j = O + y * W + x;
  while (cin >> x >> y) {
    watch[O + y * W + x] = 1;
  }
  for (int i = 0; i < N; i++)
    d[i] = a[i].count % 10;
  U home = t;
  int k = j, g = h;
  auto undo = a;
  while (k != O || g != 0) {
    k -= delta[g];
    check((unsigned)k < N && undo[k].count && t - home < 2 * N);
    g = (g + 4 - turn[(--undo[k].count) % 10]) & 3;
    --home;
  }
  for (; t < T; ++t) {
    check((unsigned)j < N);
    if (j == O && !h)
      home = t;
    int c = d[j];
    if (watch[j])
      cout << home << ',' << t << ',' << j % W - 55 << ',' << j / W - 76 << ','
           << h << ',' << a[j].count << ',' << c << '\n';
    ++a[j].count;
    a[j].last = t + 1;
    d[j] = c == 9 ? 0 : c + 1;
    h = (h + turn[c]) & 3;
    j += delta[h];
  }
  check(j == O + Y * W + X && h == H);
  if (a != b) {
    for (int i = 0; i < N; i++)
      if (a[i] != b[i]) {
        cerr << i << " expected " << b[i].count << ' ' << b[i].last << " got "
             << a[i].count << ' ' << a[i].last << '\n';
        break;
      }
    return 2;
  }
}
