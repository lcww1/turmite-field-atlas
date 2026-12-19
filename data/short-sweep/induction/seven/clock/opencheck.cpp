// All directions are allowed. This version sends the parity defect to the EAST.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <memory>
using namespace std;
using Count = unsigned long long;
constexpr int W = 128, N = W * W, O = 64 * W + 64, L = 4096;
struct Label {
  int v, len, next;
};
struct Change {
  int i, j, k;
};
struct Classes {
  Label g[N];
  Change log[L + 1];
  int n = 0;
  Classes() {
    for (int i = 0; i < N; i++)
      g[i] = {2 * i, 1, i};
  }
  void flip(int a, int k) {
    int x = a;
    do {
      g[x].v ^= k;
      x = g[x].next;
    } while (x != a);
  }
  bool set(int x, int y, int bit) {
    int a = x + W * (y - ((x + y + 1) & 1)),
        b = x - 1 + W * (y - ((x + y) & 1));
    if (x >= 64 && y == 64)
      bit ^= 1;
    int u = g[a].v, v = g[b].v, k = u ^ v ^ bit;
    if (k < 2)
      return !k;
    int i = u / 2, j = v / 2;
    if (g[i].len > g[j].len)
      swap(i, j);
    log[n++] = {i, j, k};
    flip(i, k);
    g[j].len += g[i].len;
    swap(g[i].next, g[j].next);
    return true;
  }
  void reset(int a) {
    while (n > a) {
      auto [i, j, k] = log[--n];
      swap(g[i].next, g[j].next);
      g[j].len -= g[i].len;
      flip(i, k);
    }
  }
};
struct Tile {
  int time = 0, c = -1;
};
struct Search {
  Tile board[N];
  Classes labels;
  int xlast[W]{}, ylast[W]{};
  int r, k;
  Count queries = 0, extra = 0, bad = 0, stop = 0;
  int latest = 0;
  void visit(int x, int y, int a, int b, int t, int left) {
    if (t >= L || abs(x - 64) >= 52 || abs(y - 64) >= 52)
      abort();
    ++queries;
    latest = max(latest, t);
    auto &cell = board[x + W * y];
    auto before = cell;
    int d = r + 1;
    bool far = max({xlast[x + d], xlast[x - d], ylast[y + d], ylast[y - d]}) >
               before.time;
    if (far && before.c > 0) {
      ++stop;
      return;
    }
    int X = xlast[x], Y = ylast[y], m = labels.n;
    xlast[x] = ylast[y] = t + 1;
    int lo = before.c < 0 ? 0 : before.c;
    int hi = before.c < 0 && left && !far ? 2 : lo;
    extra += hi - lo;
    for (int c = lo; c <= hi; c++) {
      if (before.c < 0 && !labels.set(x, y, c != 0)) {
        ++bad;
        continue;
      }
      cell = {t + 1, (c + 1) % 3};
      int u = c == 1 ? b : -b, v = c == 1 ? -a : a;
      visit(x + u, y + v, u, v, t + 1, left - (before.c < 0 && c));
      labels.reset(m);
    }
    cell = before;
    xlast[x] = X;
    ylast[y] = Y;
  }
};
int main(int argc, char **argv) {
  if (argc != 3)
    return 1;
  auto s = make_unique<Search>();
  s->r = atoi(argv[1]);
  s->k = atoi(argv[2]);
  if (s->r < 1 || s->r > 9 || s->k < 0 || s->k > 20)
    return 2;
  s->visit(64, 64, 1, 0, 0, s->k);
  printf("%d,%d,%llu,%llu,%llu,%llu,%d\n", s->r, s->k, s->queries, s->extra,
         s->bad, s->stop, s->latest);
}
