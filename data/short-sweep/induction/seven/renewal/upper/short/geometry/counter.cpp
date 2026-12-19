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
using Count = unsigned long long;
constexpr int width = 128, origin = 64 * width + 16, limit = 4096;
constexpr int delta[] = {1, width, -1, -width};

struct Group {
  int label, rank, next;
};
struct Join {
  int a, b, flip;
};
struct Potential {
  Group g[width * width];
  Join undo[limit + 1];
  int used = 0;
  Potential() {
    for (int i = 0; i < width * width; ++i)
      g[i] = {2 * i, 1, i};
  }
  void toggle(int start, int flip) {
    int v = start;
    do {
      g[v].label ^= flip;
      v = g[v].next;
    } while (v != start);
  }
  bool add(int p, int bit) {
    int a = p - (((p ^ (p >> 7)) & 1) == 0);
    int b = 2 * p - width - 1 - a;
    int u = g[a].label, v = g[b].label;
    int flip = u ^ v ^ bit;
    if (flip < 2)
      return !flip;
    int x = u >> 1, y = v >> 1;
    if (g[x].rank > g[y].rank)
      swap(x, y);
    undo[used++] = {x, y, flip};
    toggle(x, flip);
    g[y].rank += g[x].rank;
    swap(g[x].next, g[y].next);
    return true;
  }
  void restore(int start) {
    while (used > start) {
      auto [x, y, flip] = undo[--used];
      swap(g[x].next, g[y].next);
      g[y].rank -= g[x].rank;
      toggle(x, flip);
    }
  }
};
struct Paint {
  int epoch, value; // 0 if unseen, otherwise one plus the colour
};
struct Record {
  int p, k;
  Paint old;
};
struct Search {
  Potential potential;
  Record history[limit];
  Paint grid[width * width]{};
  int epoch[2 * width + 64]{};
  int job = 0, widthLimit = 0, peak = 0, split = 0;
  bool owns(int n) const { return n >= split || (job >> n) == 0; }
  bool choose(int n, int x, int t, int c) const {
    return n >= split || (c - 1) == (((job >> n) ^ x ^ t ^ (t >> 2)) & 1);
  }

  Count enter = 0, branches = 0, exits = 0, stops = 0, conflicts = 0, tests = 0,
        after = 0;
  int depth = 0, duration = 0, extension = 0;
  int line(int i, int j, int d) const {
    return ((d & 1) ? j : i) + ((d & 2) ? 7 : -7);
  }
  void walk(int p, int d, int t, int paid, int height, int next) {
    int start = t, mark = potential.used;
    for (;;) {
      int x = p % width - 16, y = p / width - 64;
      if (x < (next >= 0)) {
        if (owns(paid))
          exits++;
        break;
      }
      if (t >= limit || x >= 60 || abs(y) >= 60)
        abort();
      int i = x + 32, j = y + width + 80;
      if (next >= 0) {
        if (owns(paid))
          after++;
        extension = max(extension, t - next);
      } else {
        height = max(height, x);
        if (owns(paid))
          enter++;
        depth = max(depth, x);
        duration = max(duration, t);
        if (x == 1 && d == 0 && height >= peak) {
          if (owns(paid))
            tests++;
          walk(p, d, t, paid, height, t);
        }
      }
      auto a = grid[p];
      int v = epoch[i] + epoch[j];
      if (v != a.epoch && a.value >= 2) {
        if (owns(paid))
          stops++;
        break;
      }
      if (!a.value) {

        if (v == 0 && x <= 6 && abs(y) <= 7 && (next >= 0 || x < widthLimit)) {
          if (owns(paid))
            branches += 2;
          int base = potential.used;
          if (potential.add(p, 1)) {
            for (int c : {1, 2}) {
              if (!choose(paid, x, t, c))
                continue;
              int b = (d + (c == 1 ? 3 : 1)) & 3, k = line(i, j, b);
              ++epoch[k];
              grid[p] = {v, c == 1 ? 3 : 1};
              walk(p + delta[b], b, t + 1, paid + 1, height, next);
              --epoch[k];
              grid[p] = a;
            }
            potential.restore(base);
          } else if (owns(paid))
            conflicts += 2;
        }
        if (!potential.add(p, 0)) {
          if (owns(paid))
            conflicts++;
          break;
        }
      }
      int c = a.value ? a.value - 1 : 0;
      d = (d + (c == 1 ? 3 : 1)) & 3;
      int k = line(i, j, d);
      history[t++] = {p, k, a};
      ++epoch[k];
      grid[p] = {v, 1 + ((c + 1) % 3)};
      p += delta[d];
    }
    while (t != start) {
      auto [p, k, old] = history[--t];
      --epoch[k];
      grid[p] = old;
    }
    potential.restore(mark);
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
        p->walk(origin, 0, 0, 0, 0, -1);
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
