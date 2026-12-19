// LRL last-entry pressure. Adapted from the radius-seven epochs checker.
// LRL symbolic half-plane checker. Radius is tracked by crossings of offset
// lines. The consistency check keeps explicit lists of equal or opposite
// potential values.
#include <algorithm>
#include <atomic>
#include <cstdint>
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
  int mode, bound, startColumn;
  Count enter = 0, branches = 0, exits = 0, stops = 0, conflicts = 0, tests = 0,
        after = 0;
  int depth = 0, duration = 0, extension = 0;
  int line(int i, int j, int d) const {
    return ((d & 1) ? j : i) + ((d & 2) ? 7 : -7);
  }
  bool candidate(int p, int j, int height, int score) const {
    if (mode == 10)
      return height >= 6;
    if (mode < 9)
      return height >= (mode < 0 ? 4 - mode : mode == 4 ? 6 : 7);
    // Sum over the possible fifteen rows around the new arrival.
    int remaining = mode == 23 ? score : mode == 12 ? 4 : 2;
    for (int h = -7; h <= 7; h++) {
      int q = p + 5 + h * width;
      if (q < 0 || q + 1 >= width * width)
        continue;
      if ((mode == 9 || mode == 23) && grid[q].value >= 2 &&
          grid[q].epoch == epoch[38] + epoch[j + h])
        remaining--;
      if (grid[q + 1].value >= 2 &&
          grid[q + 1].epoch == epoch[39] + epoch[j + h])
        remaining -= (mode == 9 || mode == 23) ? 2 : 1;
    }
    return remaining < 0;
  }
  void walk(int p, int d, int t, int paid, int height, int next) {
    int start = t, mark = potential.used;
    for (;;) {
      int x = p % width - 16, y = p / width - 64;
      if (x < (next >= 0)) {
        exits++;
        break;
      }
      if (t >= limit || x >= 60 || abs(y) >= 60)
        abort();
      int i = x + 32, j = y + width + 80;
      if (next >= 0) {
        after++;
        extension = max(extension, t - next);
      } else {
        height = max(height, x);
        enter++;
        depth = max(depth, x);
        duration = max(duration, t);
        if (x == 1 && d == 0 && candidate(p, j, height, paid)) {
          tests++;
          walk(p, d, t, paid, height, t);
        }
      }
      auto a = grid[p];
      int v = epoch[i] + epoch[j];
      if (v != a.epoch && a.value >= 2) {
        stops++;
        break;
      }
      if (!a.value) {
        int cost = startColumn < 0 ? x : int(x >= startColumn);
        if (v == 0 && x <= 6 && abs(y) <= 7 &&
            (next >= 0 || (mode < 0 ? x < -mode : paid + cost <= bound))) {
          branches += 2;
          int base = potential.used;
          if (potential.add(p, 1)) {
            for (int c : {1, 2}) {
              int b = (d + (c == 1 ? 3 : 1)) & 3, k = line(i, j, b);
              ++epoch[k];
              grid[p] = {v, c == 1 ? 3 : 1};
              walk(p + delta[b], b, t + 1, paid + cost, height, next);
              --epoch[k];
              grid[p] = a;
            }
            potential.restore(base);
          } else
            conflicts += 2;
        }
        if (!potential.add(p, 0)) {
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
  void run(int k) {
    mode = k;
    bound = k;
    startColumn = -1;
    switch (k) {
    case 9:
      bound = 3;
      startColumn = 1;
      break;
    case 10:
      bound = 1;
      startColumn = 2;
      break;
    case 11:
      bound = 2;
      startColumn = 2;
      break;
    case 12:
      bound = 4;
      startColumn = 2;
      break;
    }
    walk(origin, 0, 0, 0, 0, -1);
    printf("%d,%llu,%llu,%llu,%llu,%llu,%llu,%llu,%d,%d,%d\n", k, enter, tests,
           after, branches, exits, stops, conflicts, depth, duration,
           extension);
    fflush(stdout);
  }
};
int main(int argc, char **argv) {
  for (int i = 1; i < argc; i++) {
    int k = atoi(argv[i]);
    if (k != -1 && k != -2 && k != -3 && k != 4 && k != 8 && k != 23 &&
        !(k >= 9 && k <= 12))
      return 2;
    make_unique<Search>()->run(k);
  }
}
