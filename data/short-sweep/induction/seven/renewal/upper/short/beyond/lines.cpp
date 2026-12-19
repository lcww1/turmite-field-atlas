// LRL peak test with delayed initial colours and last line visits.
#include <algorithm>
#include <atomic>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <thread>
#include <vector>
using namespace std;
using U = unsigned long long;
constexpr int T = 2048, X = T / 2 + 1, Y = T + 17, P = 32;
struct Counts {
  U calls = 0, N = 0, exits = 0, stops = 0, fails = 0;
  int depth = 0, duration = 0;
};
enum State : int { unknown, zero, one, two, either };
struct Node {
  uint16_t time;
  uint16_t ink;
};
struct Search {
  Node board[X][Y]{};
  int ax[X + 2 * P]{}, ay[Y + 2 * P]{};
  int parent[8192]{};
  int width, peak, r, cut, idx;
  Counts C;
  inline int root(int i) const {
    int bit = 0;
    while (parent[i]) {
      int j = parent[i];
      bit ^= j & 1;
      i = j >> 1;
    }
    return (i << 1) ^ bit;
  }
  inline int bind(int x, int y, int bit) {
    if (x >= 60 || y < -60 || y >= 60) abort();
    int p = (x + 1) * 128 + (y + 64), h = 1 - ((x + y) & 1);
    int a = root(p - h), b = root(p - 129 + h);
    if ((a >> 1) == (b >> 1)) return ((a ^ b ^ bit) & 1) ? -1 : 0;
    parent[a >> 1] = b ^ ((a ^ bit) & 1);
    return a >> 1;
  }
  inline bool owner(int dep) { return dep >= cut || !(idx >> dep); }
  // 0 before peak, 1 after peak, 2 after a subsequent visit to
  // column zero, 3 after using old paint outside the initial width.
  void go(int x, int y, int dx, int dy, int n, int dep, int mode = 0) {
    if (mode == 0 && x >= peak) mode = 1;
    if (mode == 1 && x == 0) mode = 2;
    if (x < (mode == 3)) {
      if (owner(dep)) C.exits++;
      return;
    }
    if (n > T) {
      fprintf(stderr, "guard %d %d\n", idx, dep);
      abort();
    }
    C.depth = max(C.depth, x);
    C.duration = max(C.duration, n - 1);
    if (owner(dep)) C.calls++;
    Node& a = board[x][y + Y / 2];
    Node b = a;
    int *tx = ax + (x + P), *ty = ay + (y + Y / 2 + P), h = r + 1;
    bool far =
        tx[h] > b.time || tx[-h] > b.time || ty[h] > b.time || ty[-h] > b.time;
    if ((b.ink == one || b.ink == two) && far) {
      if (owner(dep)) C.stops++;
      return;
    }
    int oldx = *tx, oldy = *ty;
    *tx = *ty = n;
    // In state 2 old paint beyond the permitted columns proves the
    // initial gap is over. Test both nonzero colours with x >= 1
    // forever. The zero continuation below keeps the option open.
    if (mode == 2 && b.ink == unknown && !far && x >= width && x < r &&
        abs(y) <= r) {
      if (owner(dep)) C.N += 2;
      int k = bind(x, y, 1);
      if (k < 0) {
        if (owner(dep)) C.fails += 2;
      } else {
        a = {uint16_t(n), two};
        go(x + dy, y - dx, dy, -dx, n + 1, dep, 3);
        a = {uint16_t(n), zero};
        go(x - dy, y + dx, -dy, dx, n + 1, dep, 3);
        parent[k] = 0;
      }
    }
    // A first left turn can be either initial 0 or initial 2.
    // Delay the decision until the next visit. If stale, only the
    // latter could have left a zero for that visit.
    bool fork = (b.ink == unknown || b.ink == either) && !far &&
                (b.ink != unknown ||
                 (x < r && abs(y) <= r && (x < width || mode == 3)));
    if (fork) {
      if (owner(dep)) C.N++;
      bool both = dep >= cut;
      int pc = both ? 0 : ((idx >> dep) & 1);
      if (both || !pc) {
        int v = bind(x, y, b.ink == unknown);
        if (v < 0) {
          if (owner(dep + 1)) C.fails++;
        } else {
          a = {uint16_t(n), two};
          go(x + dy, y - dx, dy, -dx, n + 1, dep + 1, mode);
          parent[v] = 0;
        }
      }
      if (both || pc) {
        int v = b.ink == unknown ? 0 : bind(x, y, 1);
        if (v < 0) {
          if (owner(dep + 1)) C.fails++;
        } else {
          a = {uint16_t(n), uint16_t(b.ink == unknown ? either : one)};
          go(x - dy, y + dx, -dy, dx, n + 1, dep + 1, mode);
          parent[v] = 0;
        }
      }
    } else if (b.ink == one) {
      a = {uint16_t(n), two};
      go(x + dy, y - dx, dy, -dx, n + 1, dep, mode);
    } else {
      int v = (b.ink == unknown || b.ink == either)
                  ? bind(x, y, b.ink == either)
                  : 0;
      if (v < 0) {
        if (owner(dep)) C.fails++;
      } else {
        a = {uint16_t(n), uint16_t(b.ink == two ? zero : one)};
        go(x - dy, y + dx, -dy, dx, n + 1, dep, mode);
        parent[v] = 0;
      }
    }
    a = b;
    *tx = oldx;
    *ty = oldy;
  }
};

int main(int argc, char** argv) {
  if (argc != 8) return 1;
  // r, workers, split depth, first job, exclusive end, number of allowed
  // columns, required peak
  const int r = atoi(argv[1]), n = atoi(argv[2]), cut = atoi(argv[3]),
            start = atoi(argv[4]), stop = atoi(argv[5]);
  if (r < 1 || r > 10 || n < 1 || n > 32 || cut < 0 || cut > 22 || start < 0 ||
      stop <= start || stop > (1 << cut))
    return 2;
  if (atoi(argv[6]) < 1 || atoi(argv[6]) > r || atoi(argv[7]) < 1) return 2;
  atomic<int> next{start};
  vector<thread> threads;
  for (int i = 0; i < n; i++)
    threads.emplace_back([&]() {
      auto s = make_unique<Search>();
      s->r = r;
      s->width = atoi(argv[6]);
      s->peak = atoi(argv[7]);
      s->cut = cut;
      for (;;) {
        int k = next++;
        if (k >= stop) break;
        s->idx = k;
        s->C = {};
        s->go(0, 0, 1, 0, 1, 0);
        auto a = s->C;
        printf("%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%d,%d\n", r, cut, k, a.calls,
               a.N, a.exits, a.stops, a.fails, a.depth, a.duration);
        fflush(stdout);
      }
    });
  for (auto& t : threads) t.join();
  return ferror(stdout) ? 3 : 0;
}
