// LRL. Maximum eastward peak with restricted incoming offsets.
// Adapted from renewal/pressure. Two last entrances share all assignments.
#include <algorithm>
#include <atomic>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <thread>
#include <vector>
using namespace std;
using U = unsigned long long;
constexpr int W = 128, O = 64, G = 2400;
struct Site {
  int time = 0, ink = 0;
};
struct Search {
  Site board[W][W];
  int ax[W]{}, ay[W]{}, parent[W * W]{};
  int job = 0, widthLimit = 0, peak = 0, split = 0;
  bool owns(int n) const { return n >= split || (job >> n) == 0; }
  bool choose(int n, int x, int t, int c) const {
    return n >= split || (c - 1) == (((job >> n) ^ x ^ t ^ (t >> 2)) & 1);
  }
  U enter = 0, branches = 0, exits = 0, stops = 0, conflicts = 0, tests = 0,
    after = 0;
  int depth = 0, duration = 0, extension = 0;
  int root(int v) {
    int bit = 0;
    while (parent[v]) {
      bit ^= parent[v] & 1;
      v = parent[v] >> 1;
    }
    return 2 * v + bit;
  }
  int bind(int x, int y, int bit) {
    int p = (x + 1) * W + y + O, h = 1 - ((x + y) & 1);
    int a = root(p - h), b = root(p - W - 1 + h);
    if ((a >> 1) == (b >> 1))
      return ((a ^ b ^ bit) & 1) ? -1 : 0;
    parent[a >> 1] = b ^ ((a ^ bit) & 1);
    return a >> 1;
  }
  bool stale(int x, int y, int n) {
    return ax[x + 16] > n || ax[x] > n || ay[y + O + 8] > n ||
           ay[y + O - 8] > n;
  }
  // start=-1 before a proposed last arrival at x=1. Afterwards start
  // records its time and the new lower bound on x is one.
  void go(int x, int y, int dx, int dy, int t, int used, int start) {
    if (x < (start >= 0)) {
      if (owns(used))
        ++exits;
      return;
    }
    if (t >= G || x > 54 || abs(y) > 54)
      abort();
    if (start >= 0) {
      if (owns(used))
        ++after;
      extension = max(extension, t - start);
    } else {
      if (owns(used))
        ++enter;
      depth = max(depth, x);
      duration = max(duration, t);
      if (x == 1 && dx == 1 && ax[peak + 8]) {
        if (owns(used))
          ++tests;
        go(x, y, 1, 0, t, used, t);
      }
    }
    Site &a = board[x][y + O];
    Site old = a;
    bool far = stale(x, y, old.time);
    if (old.ink && far) {
      if (owns(used))
        ++stops;
      return;
    }
    int X = ax[x + 8], Y = ay[y + O];
    ax[x + 8] = ay[y + O] = t + 1;
    bool allow = !old.time && !far && x <= 6 && abs(y) <= 7 &&
                 (start >= 0 || x < widthLimit);
    if (allow)
      if (owns(used))
        branches += 2;
    for (int c = old.ink; c <= (allow ? 2 : old.ink); c++) {
      if (!old.time && c && !choose(used, x, t, c))
        continue;
      int v = old.time ? 0 : bind(x, y, c != 0);
      if (v < 0) {
        if (owns(used))
          conflicts += (!old.time && c && used < split) ? 2 : 1;
        continue;
      }
      a = {t + 1, (c + 1) % 3};
      int m = c == 1 ? dy : -dy, n = c == 1 ? -dx : dx;
      go(x + m, y + n, m, n, t + 1, used + (!old.time && c), start);
      parent[v] = 0;
    }
    a = old;
    ax[x + 8] = X;
    ay[y + O] = Y;
  }
};
int main(int argc, char **argv) {
  if (argc != 7)
    return 1;
  int limit = atoi(argv[1]), peak = atoi(argv[2]), bits = atoi(argv[3]),
      first = atoi(argv[4]), end = atoi(argv[5]), n = atoi(argv[6]);
  if (limit < 1 || limit > 5 || peak < 1 || peak > 20 || bits < 0 ||
      bits > 20 || first < 0 || end > (1 << bits) || end <= first || n < 1 ||
      n > 16)
    return 2;
  atomic<int> id{first};
  vector<thread> threads;
  for (int i = 0; i < n; i++)
    threads.emplace_back([&] {
      for (int j; (j = id++) < end;) {
        auto p = make_unique<Search>();
        p->widthLimit = limit;
        p->peak = peak;
        p->job = j;
        p->split = bits;
        p->go(0, 0, 1, 0, 0, 0, -1);
        auto &s = *p;
        printf("%d,%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%llu,%llu,%d,%d,%d\n",
               limit, peak, bits, j, s.enter, s.tests, s.after, s.branches,
               s.exits, s.stops, s.conflicts, s.depth, s.duration, s.extension);
        fflush(stdout);
      }
    });
  for (auto &t : threads)
    t.join();
}
