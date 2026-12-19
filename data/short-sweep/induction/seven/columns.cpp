// LRL last-entry tests with restricted rows, columns or support size.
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
constexpr int T = 4096, X = T / 2 + 1, Y = T + 17, P = 32;
struct Counts {
  U calls = 0, N = 0, exits = 0, stops = 0, fails = 0;
  int depth = 0, duration = 0;
  void add(const Counts &a) {
    calls += a.calls;
    N += a.N;
    exits += a.exits;
    stops += a.stops;
    fails += a.fails;
    depth = max(depth, a.depth);
    duration = max(duration, a.duration);
  }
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
  int columns, rows, r, cut, idx, quota = 0;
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
    if (x >= 60 || y < -60 || y >= 60)
      return 0;
    int p = (x + 1) * 128 + (y + 64), h = 1 - ((x + y) & 1);
    int a = root(p - h), b = root(p - 129 + h);
    if ((a >> 1) == (b >> 1))
      return ((a ^ b ^ bit) & 1) ? -1 : 0;
    parent[a >> 1] = b ^ ((a ^ bit) & 1);
    return a >> 1;
  }
  inline bool owner(int dep) { return dep >= cut || !(idx >> dep); }
  void go(int x, int y, int dx, int dy, int n, int dep) {
    if (x < 0) {
      if (owner(dep))
        C.exits++;
      return;
    }
    if (n > T) {
      fprintf(stderr, "guard %d %d\n", idx, dep);
      abort();
    }
    C.depth = max(C.depth, x);
    C.duration = max(C.duration, n - 1);
    C.calls++;
    Node &a = board[x][y + Y / 2];
    Node b = a;
    int *tx = ax + (x + P), *ty = ay + (y + Y / 2 + P), h = r + 1;
    bool far =
        tx[h] > b.time || tx[-h] > b.time || ty[h] > b.time || ty[-h] > b.time;
    if ((b.ink == one || b.ink == two) && far) {
      if (owner(dep))
        C.stops++;
      return;
    }
    int oldx = *tx, oldy = *ty;
    *tx = *ty = n;
    // In quota mode dep counts old nonzero cells on their first query.
    // Resolve all three colours immediately, even when L would leave two
    // choices.
    if (quota && b.ink == unknown) {
      bool allow = !far && x < r && abs(y) <= r && dep < quota;
      for (int c = 0; c <= (allow ? 2 : 0); c++) {
        if (c)
          ++C.N;
        int j = bind(x, y, c != 0);
        if (j < 0) {
          ++C.fails;
          continue;
        }
        a = {uint16_t(n), uint16_t(c == 0 ? one : c == 1 ? two : zero)};
        if (c == 1)
          go(x + dy, y - dx, dy, -dx, n + 1, dep + 1);
        else
          go(x - dy, y + dx, -dy, dx, n + 1, dep + (c != 0));
        parent[j] = 0;
      }
      a = b;
      *tx = oldx;
      *ty = oldy;
      return;
    }
    bool fork =
        (b.ink == unknown || b.ink == either) && !far &&
        (b.ink != unknown || (x < r && abs(y) <= r && (columns & (1 << x)) &&
                              (rows & (1 << (y + r)))));
    if (fork) {
      if (owner(dep))
        C.N++;
      bool both = dep >= cut;
      int pc = both ? 0 : ((idx >> dep) & 1);
      if (both || !pc) {
        int v = bind(x, y, b.ink == unknown);
        if (v < 0) {
          if (owner(dep + 1))
            C.fails++;
        } else {
          a = {uint16_t(n), two};
          go(x + dy, y - dx, dy, -dx, n + 1, dep + 1);
          parent[v] = 0;
        }
      }
      if (both || pc) {
        int v = b.ink == unknown ? 0 : bind(x, y, 1);
        if (v < 0) {
          if (owner(dep + 1))
            C.fails++;
        } else {
          a = {uint16_t(n), uint16_t(b.ink == unknown ? either : one)};
          go(x - dy, y + dx, -dy, dx, n + 1, dep + 1);
          parent[v] = 0;
        }
      }
    } else if (b.ink == one) {
      a = {uint16_t(n), two};
      go(x + dy, y - dx, dy, -dx, n + 1, dep);
    } else {
      int v = (b.ink == unknown || b.ink == either)
                  ? bind(x, y, b.ink == either)
                  : 0;
      if (v < 0) {
        if (owner(dep))
          C.fails++;
      } else {
        a = {uint16_t(n), uint16_t(b.ink == two ? zero : one)};
        go(x - dy, y + dx, -dy, dx, n + 1, dep);
        parent[v] = 0;
      }
    }
    a = b;
    *tx = oldx;
    *ty = oldy;
  }
};

int main(int argc, char **argv) {
  if (argc == 3) {
    auto p = make_unique<Search>();
    p->r = atoi(argv[1]);
    p->quota = atoi(argv[2]);
    p->cut = 0;
    p->idx = 0;
    if (p->r < 1 || p->r > 10 || p->quota < 1)
      return 2;
    p->go(0, 0, 1, 0, 1, 0);
    auto a = p->C;
    printf("%d,%d,0,%llu,%llu,%llu,%llu,%llu,%d,%d\n", p->r, p->quota, a.calls,
           a.N, a.exits, a.stops, a.fails, a.depth, a.duration);
    return ferror(stdout) ? 3 : 0;
  }
  if (argc != 8)
    return 1;
  // r, workers, split depth, first job, exclusive end, columns mask, rows mask
  const int r = atoi(argv[1]), n = atoi(argv[2]), cut = atoi(argv[3]),
            start = atoi(argv[4]), stop = atoi(argv[5]);
  if (r < 1 || r > 10 || n < 1 || n > 32 || cut < 0 || cut > 22 || start < 0 ||
      stop < start || stop > (1 << cut))
    return 2;
  atomic<int> next{start};
  vector<thread> threads;
  for (int i = 0; i < n; i++)
    threads.emplace_back([&]() {
      auto s = make_unique<Search>();
      s->r = r;
      s->columns = atoi(argv[6]);
      s->rows = atoi(argv[7]);
      s->cut = cut;
      for (;;) {
        int k = next++;
        if (k >= stop)
          break;
        s->idx = k;
        s->C = {};
        s->go(0, 0, 1, 0, 1, 0);
        auto a = s->C;
        printf("%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%d,%d\n", r, cut, k, a.calls,
               a.N, a.exits, a.stops, a.fails, a.depth, a.duration);
        fflush(stdout);
      }
    });
  for (auto &t : threads)
    t.join();
  return ferror(stdout) ? 3 : 0;
}
