// LRL replacement deadlines after a proposed last east entrance.
// pressure/steps.cpp. LRL symbolic half-plane checker. Radius is tracked by
// crossings of offset lines. The consistency check keeps explicit lists of
// equal or opposite potential values.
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
  Count candidates[width * width]{}, loss[2 * width]{};
  int span, quick, quota, target, stock, anchor;
  Count queries = 0, tests = 0, after = 0;
  int high = 0, clock = 0;
  Count farther = 0;
  int last[64]{};
  int epoch(int p) const { return stamp[p % width] + stamp[width + p / width]; }
  // For an old site at the second entrance, mark its first outward step
  // from the allowable square. Drop it as soon as the step is taken.
  Count available(int p) {
    anchor = p / width;
    int carry = 0;
    for (int j = -7; j <= 7; j++)
      for (int i = 1; i < 7; i++) {
        int u = origin + i + j * width;
        if (board[u].colour < 0 && epoch(u) == 0) ++carry;
      }
    if (carry + quota < 16) return 0;
    fill(loss, loss + 2 * width, 0);
    Count valid = farther = 0;
    for (int j = -7; j <= 7; j++)
      for (int i = 0; i < 7; i++) {
        int u = p + i + j * width;
        candidates[u] = 0;
        if (board[u].colour > 0 && board[u].stamp == epoch(u)) {
          if (valid == (1ULL << 56) - 1) abort();
          Count id = valid + 1;
          valid |= id;
          if (i >= span) farther |= id;
          loss[u % width] |= id;
          loss[width + u / width] |= id;
          candidates[u] = id;
        }
      }
    if (__builtin_popcountll(valid) < target ||
        quick + __builtin_popcountll(farther) < target)
      return 0;
    ++tests;
    return valid;
  }
  void go(int p, int d, int t, int cost, int start = 0, int B = 0,
          Count pending = 0) {
    int x = p % width - 16, y = p / width - 64;
    if (x < (start != 0) || (B > quick && x <= span)) return;
    if (t >= 2400 || abs(y) > 54 || x > 54) abort();
    if (start) {
      ++after;
      if (B + __builtin_popcountll(pending) < target) return;
      if (max(B, quick) + __builtin_popcountll(pending & farther) < target)
        return;
      clock = max(clock, t - start);
      if (x == 21) {
        if (B >= target && cost >= 16 && cost - quota + B >= 16) exit(4);
        return;
      }
    } else {
      ++queries;
      high = max(high, t);
      if (x == 1 && !d && cost == quota) {
        auto choices = available(p);
        if (choices) go(p, d, t, cost, t, 0, choices);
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
    // A marked site's first use after entry increments B exactly once.
    if (start && x <= 7 && abs(p / width - anchor) <= 7 &&
        (pending & candidates[p])) {
      if (old.colour < 1) abort();
      if (B == quick && (x <= span || !last[span])) return;
      B++;
      pending ^= candidates[p];
    }
    int oldmark = last[x];
    if (x == span + 6 || (x == span && last[span + 6])) last[x] = 1;
    for (int c = hi; c >= max(0, old.colour); --c) {
      if (free && !parity.add(p, c != 0)) continue;
      board[p] = {z, (c + 1) % 3};
      int e = (d + (c == 1 ? 3 : 1)) & 3;
      int index =
          ((e & 1) ? width + p / width : p % width) + ((e & 2) ? 7 : -7);
      ++stamp[index];
      go(p + delta[e], e, t + 1, cost + (free && c), start, B,
         pending & ~loss[index]);
      --stamp[index];
      board[p] = old;
      parity.restore(restore);
    }
    last[x] = oldmark;
  }
  void run(int cap, int need, int limit0) {
    quota = cap;
    target = need;
    stock = limit0;
    go(origin, 0, 0, 0);
    printf("%d,%d,%d,%d,%d,%llu,%llu,%llu,%d,%d\n", quota, target, stock, span,
           quick, queries, tests, after, high, clock);
  }
};
int main(int argc, char** argv) {
  if (argc != 6) return 2;
  int c = atoi(argv[1]), b = atoi(argv[2]), s = atoi(argv[3]);
  int h = atoi(argv[4]), a = atoi(argv[5]);
  if (c < 1 || c > 56 || b < 1 || b > 56 || s < 16 || s > 56 || h < 1 ||
      h > 4 || a < 0 || a >= b)
    return 2;
  auto engine = make_unique<Search>();
  engine->span = h;
  engine->quick = a;
  engine->run(c, b, s);
}
