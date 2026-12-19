// External first contacts over several gaps. Radius is tracked by
// crossings of offset lines. The consistency check keeps explicit lists of
// equal or opposite potential values.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <memory>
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
    for (int i = 0; i < width * width; ++i) g[i] = {2 * i, 1, i};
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
    if (flip < 2) return !flip;
    int x = u >> 1, y = v >> 1;
    if (g[x].rank > g[y].rank) swap(x, y);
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
  int stamp = 0, colour = -1;
};
struct Search {
  Potential parity;
  Paint board[width * width];
  int stamp[width * 2]{};
  int quota, gaps, stock;
  int last[width]{};
  Count queries = 0, tests = 0, after = 0;
  int high = 0, clock = 0;
  int epoch(int p) const { return stamp[p % width] + stamp[width + p / width]; }

  // Necessary peak for each completed pair ending at entrance j.
  // Then count every unseen possible carry, ignoring mutual conflicts.
  bool allowed(int used) {
    for (int j = 2; j <= gaps; j++)
      if (last[j + 5] <= (j == 2 ? 0 : last[j - 3])) return false;
    int carry = 0;
    for (int j = -7; j <= 7; j++)
      for (int i = gaps; i < 7; i++) {
        int u = origin + i + j * width;
        if (board[u].colour < 0 && epoch(u) == 0) ++carry;
      }
    return carry + used >= 16;
  }
  void go(int p, int d, int t, int cost, int start = 0) {
    int x = p % width - 16, y = p / width - 64;
    if (x < (start ? gaps : 0)) return;
    if (t >= 2400 || abs(y) > 54 || x > 54) abort();
    if (start) {
      ++after;
      clock = max(clock, t - start);
      if (x == 21) {
        if (cost >= 16) abort();
        return;
      }
    } else {
      ++queries;
      high = max(high, t);
      if (x == gaps && !d && allowed(cost)) {
        ++tests;
        go(p, d, t, cost, t);
      }
    }
    Paint old = board[p];
    int z = epoch(p);
    if (old.colour > 0 && old.stamp != z) return;
    bool free = old.colour < 0;
    int hi =
        free ? ((x < 7 && abs(y) <= 7 && !z && cost < (start ? stock : quota))
                    ? 2
                    : 0)
             : old.colour;
    int restore = parity.used;

    int prior = last[x];
    last[x] = t + 1;
    for (int c = hi; c >= max(0, old.colour); --c) {
      if (free && !parity.add(p, c != 0)) continue;
      board[p] = {z, (c + 1) % 3};
      int e = (d + (c == 1 ? 3 : 1)) & 3;
      int index =
          ((e & 1) ? width + p / width : p % width) + ((e & 2) ? 7 : -7);
      ++stamp[index];
      go(p + delta[e], e, t + 1, cost + (free && c), start);
      --stamp[index];
      board[p] = old;
      parity.restore(restore);
    }
    last[x] = prior;
  }
  void run(int cap, int need, int limit0) {
    quota = cap;
    gaps = need;
    stock = limit0;
    go(origin, 0, 0, 0);
    printf("%d,%d,%d,%llu,%llu,%llu,%d,%d\n", quota, gaps, stock, queries,
           tests, after, high, clock);
  }
};
int main(int argc, char** argv) {
  if (argc != 4) return 2;
  int c = atoi(argv[1]), b = atoi(argv[2]), s = atoi(argv[3]);
  if (c < 1 || c > 15 || b < 2 || b > 6 || s < 16 || s > 56) return 2;
  make_unique<Search>()->run(c, b, s);
}
