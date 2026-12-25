// Test the complete set of departure counts on the initial frozen target cycle.
// For active blocks, replay every move, logging the first field of each
// potentially relevant trip. The independent Python walk checks all switches.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using U = uint64_t;
constexpr int W = 132, N = W * 152, H = 76 * W + 55, K = H + 10 * W + 48,
              C = H + 44, WEST = H + 46 * W - 45;
constexpr int step[] = {W, 1, -W, -1};
constexpr int turn[] = {1, 3, 3, 3, 3, 1, 1, 1, 1, 1};
using Field = array<unsigned char, N>;
using Counts = array<U, N>;
void need(bool b) {
  if (!b)
    throw runtime_error("cycle or endpoint invariant");
}
struct Site {
  U count, last;
};
static_assert(sizeof(Site) == 16);
struct Home {
  U t = 0;
  Counts a;
  Field d;
  void read(ifstream &in, U off, U clock, int x, int y, int h) {
    t = clock;
    array<Site, N> buf;
    in.seekg(off);
    in.read((char *)buf.data(), sizeof(buf));
    need(bool(in));
    U sum = 0;
    for (int j = 0; j < N; j++) {
      sum += a[j] = buf[j].count;
      need(buf[j].last <= t);
    }
    need(sum == t);
    int k = H + x + W * y;
    while (k != H || h != 0) {
      k -= step[h];
      need(unsigned(k) < N && a[k] && clock - t < 2 * N);
      h = (h + 4 - turn[--a[k] % 10]) & 3;
      --t;
    }
    for (int j = 0; j < N; j++) {
      d[j] = a[j] % 10;
      need(a[j] == a[(151 - j / W) * W + j % W]);
    }
  }
};
