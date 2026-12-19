// LRL replacement deadlines after a proposed last east entrance.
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
  int cap, span, quick;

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
  U xpos[W], ypos[W * 2], targets[W][W];
  // Mark each usable nonzero last write in the gap. The possible
  // suppliers of the same column occupy at most eight successive
  // rows. Each uses the bit indexed by its row modulo eight.
  U mask(int y) {
    U cover = 0;
    for (int x = 1; x <= 7; x++)
      for (int j = y - 7; j <= y + 7; j++) {
        auto a = board[x][j + O];
        if (a.time && a.ink && !stale(x, j, a.time)) {
          U bit = 1ULL << ((x - 1) * 8 + ((j + O) & 7));
          if (cover & bit) abort();
          cover |= bit;
        }
      }
    if (__builtin_popcountll(cover) < seek ||
        quick + __builtin_popcountll(cover >> (8 * span)) < seek)
      return 0;
    for (int x = 0; x < 7; x++) xpos[x] = 0;
    for (int j = y - 7; j <= y + 7; j++) ypos[j + O] = 0;
    for (int x = 1; x <= 7; x++)
      for (int j = y - 7; j <= y + 7; j++) {
        auto a = board[x][j + O];
        U bit = a.time && a.ink && !stale(x, j, a.time)
                    ? 1ULL << ((x - 1) * 8 + ((j + O) & 7))
                    : 0;
        xpos[x - 1] |= bit;
        ypos[j + O] |= bit;
        targets[x][j + O] = bit;
      }
    return cover;
  }
  int entrance;
  int seek, limit;
  // An untouched old site at the next crossing must be unseen from
  // the first entrance and within range of every previous query.
  int carry() {
    int v = 0;
    for (int x = 1; x <= 6; x++)
      for (int y = -7; y <= 7; y++)
        if (!board[x][y + O].time && !stale(x, y, 0)) v++;
    return v;
  }
  // start=-1 before a proposed last arrival at x=1. Afterwards start
  // records its time and the new lower bound on x is one.
  void go(int x, int y, int dx, int dy, int t, int used, int start, int gain,
          U remaining, int seen = 0) {
    if (x < (start >= 0) || (gain > quick && x <= span)) {
      return;
    }
    if (t >= G || x > 54 || abs(y) > 54) abort();
    if (x >= span + 6) seen |= 1;
    if (x == span && (seen & 1)) seen |= 2;
    if (start >= 0) {
      ++after;
      // At each visited line, drop pending supplies eight steps away.
      // They cannot receive a nonzero first read on a quiet branch.
      if (x >= 9 && x <= 15) remaining &= ~xpos[x - 9];
      if (y >= entrance + 1 && y <= entrance + 15)
        remaining &= ~ypos[y + O - 8];
      if (y <= entrance - 1 && y >= entrance - 15)
        remaining &= ~ypos[y + O + 8];
      if (gain + __builtin_popcountll(remaining) < seek) return;
      if (max(gain, quick) + __builtin_popcountll(remaining >> (8 * span)) <
          seek)
        return;

      extension = max(extension, t - start);
    } else {
      ++enter;

      duration = max(duration, t);
      if (x == 1 && dx == 1 && used == cap && used + carry() >= 16) {
        entrance = y;
        U u = mask(y);
        if (u) {
          ++tests;
          go(x, y, 1, 0, t, used, t, 0, u, seen);
        }
      }
    }
    if (start >= 0 && x >= 21) {
      if (gain >= seek && used >= 16 && gain + used - cap >= 16) {
        fprintf(stderr, "open %d %d %d %d %llu %llu\n", cap, gain, start, t,
                enter, after);
        exit(4);
      }
      return;
    }
    Site& a = board[x][y + O];
    Site old = a;
    bool far = stale(x, y, old.time);
    if (start >= 0 && gain == quick && old.time && old.time <= start &&
        old.ink && (x <= span || !(seen & 2)))
      return;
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
      go(x + m, y + n, m, n, t + 1, used + (!old.time && c), start,
         gain + (start >= 0 && old.time && old.time <= start && c),
         remaining & ~(start >= 0 && x <= 7 && abs(y - entrance) <= 7
                           ? targets[x][y + O]
                           : 0),
         seen);
      parent[v] = 0;
    }
    a = old;
    ax[x + 8] = X;
    ay[y + O] = Y;
  }
  void run(int k, int need, int budget) {
    limit = budget;

    cap = k;
    seek = need;
    go(0, 0, 1, 0, 0, 0, -1, 0, 0);
    printf("%d,%d,%d,%d,%d,%llu,%llu,%llu,%d,%d\n", cap, seek, limit, span,
           quick, enter, tests, after, duration, extension);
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
