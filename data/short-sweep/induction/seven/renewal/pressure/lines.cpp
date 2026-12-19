// Two consecutive last east entrances under the LRL radius-seven cap.
// Last visits to four lines detect stale colours. Parent pointers carry
// the XOR constraints on the colours at the FIRST entrance throughout.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <memory>
using namespace std;
using U = unsigned long long;
constexpr int W = 128, O = 64, G = 2400;
struct Site {
  int time = 0, ink = 0;
};
struct Search {
  Site board[W][W];
  int ax[W]{}, ay[W]{}, parent[W * W]{};
  int mode, threshold, cap;
  int charge(int x) const {
    if (mode < 9 || mode == 23)
      return x;
    return x >= (mode == 9 ? 1 : 2);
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
  int pressure(int y) {
    int w = 0;
    for (int x : {6, 7})
      for (int j = y - 7; j <= y + 7; j++) {
        if (abs(j) > 54)
          continue; // No departures recorded outside this range.
        auto v = board[x][j + O];
        if (v.time && v.ink && !stale(x, j, v.time))
          w += mode == 11 || mode == 12 ? (x == 7) : x - 5;
      }
    return w;
  }
  bool trigger(int y, int used) {
    if (mode == 23)
      return pressure(y) > used;
    if (mode == 9 || mode == 11 || mode == 12)
      return pressure(y) >= (mode == 12 ? 5 : 3);
    return ax[threshold + 8] != 0;
  }
  // start=-1 before a proposed last arrival at x=1. Afterwards start
  // records its time and the new lower bound on x is one.
  void go(int x, int y, int dx, int dy, int t, int used, int start) {
    if (x < (start >= 0)) {
      ++exits;
      return;
    }
    if (t >= G || x > 54 || abs(y) > 54)
      abort();
    if (start >= 0) {
      ++after;
      extension = max(extension, t - start);
    } else {
      ++enter;
      depth = max(depth, x);
      duration = max(duration, t);
      if (x == 1 && dx == 1 && trigger(y, used)) {
        ++tests;
        go(x, y, 1, 0, t, used, t);
      }
    }
    Site &a = board[x][y + O];
    Site old = a;
    bool far = stale(x, y, old.time);
    if (old.ink && far) {
      ++stops;
      return;
    }
    int X = ax[x + 8], Y = ay[y + O];
    ax[x + 8] = ay[y + O] = t + 1;
    bool allow =
        !old.time && !far && x <= 6 && abs(y) <= 7 &&
        (start >= 0 || (mode < 0 ? x < -mode : used + charge(x) <= cap));
    if (allow)
      branches += 2;
    for (int c = old.ink; c <= (allow ? 2 : old.ink); c++) {
      int v = old.time ? 0 : bind(x, y, c != 0);
      if (v < 0) {
        ++conflicts;
        continue;
      }
      a = {t + 1, (c + 1) % 3};
      int m = c == 1 ? dy : -dy, n = c == 1 ? -dx : dx;
      go(x + m, y + n, m, n, t + 1, used + (!old.time && c ? charge(x) : 0),
         start);
      parent[v] = 0;
    }
    a = old;
    ax[x + 8] = X;
    ay[y + O] = Y;
  }
  void run(int k) {
    mode = k;
    threshold = k < 0 ? 4 - k : k == 4 || k == 10 ? 6 : 7;
    cap = k == 9 ? 3 : k == 10 ? 1 : k == 11 ? 2 : k == 12 ? 4 : k;
    go(0, 0, 1, 0, 0, 0, -1);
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
