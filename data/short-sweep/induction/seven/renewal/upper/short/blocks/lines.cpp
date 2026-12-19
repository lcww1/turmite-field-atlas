// External first contacts over several gaps under the LRL radius-seven cap.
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
  int cap;

  U enter = 0, tests = 0, after = 0;
  int duration = 0, extension = 0;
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
    if ((a >> 1) == (b >> 1)) return ((a ^ b ^ bit) & 1) ? -1 : 0;
    parent[a >> 1] = b ^ ((a ^ bit) & 1);
    return a >> 1;
  }
  bool stale(int x, int y, int n) {
    return ax[x + 16] > n || ax[x] > n || ay[y + O + 8] > n ||
           ay[y + O - 8] > n;
  }

  int width, limit;
  // Overcount the untouched stock still available from the initial entrance.
  int carry() {
    int v = 0;
    for (int x = width; x <= 6; x++)
      for (int y = -7; y <= 7; y++)
        if (!board[x][y + O].time && !stale(x, y, 0)) v++;
    return v;
  }
  // Compare visits to j+7 and j-1 in the whole prefix. For j=0,
  // ax[7] stays zero for the pre-entry visit to column -1.
  bool peaks() {
    for (int j = 0; j + 2 <= width; j++) {
      if (ax[8 + j + 7] <= ax[8 + j - 1]) return false;
    }
    return true;
  }
  // Before the guess, start is -1. At a trial, the x floor rises to width.
  void go(int x, int y, int dx, int dy, int t, int used, int start) {
    if (x < (start >= 0 ? width : 0)) return;
    if (t >= G || x > 54 || abs(y) > 54) abort();
    if (start >= 0) {
      ++after;
      extension = max(extension, t - start);
      if (x >= 21) {
        if (used >= 16) abort();
        return;
      }
    } else {
      ++enter;
      duration = max(duration, t);
      if (x == width && dx == 1 && peaks() && used + carry() >= 16) {
        ++tests;
        go(x, y, 1, 0, t, used, t);
      }
    }
    Site& a = board[x][y + O];
    Site old = a;
    bool far = stale(x, y, old.time);
    if (old.ink && far) {
      return;
    }
    int X = ax[x + 8], Y = ay[y + O];
    ax[x + 8] = ay[y + O] = t + 1;
    bool allow = !old.time && !far && x <= 6 && abs(y) <= 7 &&
                 (used < (start >= 0 ? limit : cap));

    for (int c = old.ink; c <= (allow ? 2 : old.ink); c++) {
      int v = old.time ? 0 : bind(x, y, c != 0);
      if (v < 0) {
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
  void run(int k, int need, int budget) {
    limit = budget;
    cap = k;
    width = need;
    go(0, 0, 1, 0, 0, 0, -1);
    printf("%d,%d,%d,%llu,%llu,%llu,%d,%d\n", cap, width, limit, enter, tests,
           after, duration, extension);
  }
};
int main(int argc, char** argv) {
  if (argc != 4) return 2;
  int c = atoi(argv[1]), b = atoi(argv[2]), s = atoi(argv[3]);
  if (c < 1 || c > 15 || b < 2 || b > 6 || s < 16 || s > 56) return 2;
  make_unique<Search>()->run(c, b, s);
}
