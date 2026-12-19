// Independent LRL quiet-prefix enumerator.
// Test intervening distances by the most recent visits to four coordinate
// lines.
#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;
constexpr int H = 1024, B = 2 * H + 32;
int r;
struct Memo {
  int since, phase;
};
struct Back {
  Memo site;
  int x, y, tx, ty;
};
Memo tape[B][B];
int xclock[B], yclock[B];
Back undo[H];
string turns(H, '?'), best;
uint64_t choices = 0, dead = 0;
void search(int t, int x, int y, int u, int v, int west, int east, int south,
            int north) {
  const int anchor = t;
  for (;;) {
    if (t >= H)
      throw runtime_error("time guard");
    Memo &z = tape[x][y];
    int c = z.phase;
    bool first = z.since == 0;
    bool stale =
        first ? (x - west > r || east - x > r || y - south > r || north - y > r)
              : (xclock[x - r - 1] > z.since || xclock[x + r + 1] > z.since ||
                 yclock[y - r - 1] > z.since || yclock[y + r + 1] > z.since);
    // 3 represents a pending choice of 0 or 1 on the second visit.
    if (stale) {
      if (!first && c != 0 && c != 3) {
        ++dead;
        if (t > int(best.size()))
          best = turns.substr(0, t);
        break;
      }
      c = 0;
    }
    undo[t] = {z, x, y, xclock[x], yclock[y]};
    xclock[x] = yclock[y] = t + 1;
    west = min(west, x);
    east = max(east, x);
    south = min(south, y);
    north = max(north, y);
    if (!stale && (first || c == 3)) {
      ++choices;
      turns[t] = 'R';
      z = {t + 1, 2};
      search(t + 1, x + v, y - u, v, -u, west, east, south, north);
      c = 0; // Remaining case is L. On first visit this could be phase 0 or 2.
    }
    bool right = c == 1;
    turns[t] = right ? 'R' : 'L';
    z = {t + 1, first && !stale ? 3 : (c + 1) % 3};
    int pu = u;
    u = right ? v : -v;
    v = right ? -pu : pu;
    ++t;
    x += u;
    y += v;
  }
  while (t > anchor) {
    auto a = undo[--t];
    tape[a.x][a.y] = a.site;
    xclock[a.x] = a.tx;
    yclock[a.y] = a.ty;
  }
}
int main(int argc, char **argv) {
  if (argc != 2)
    return 2;
  r = atoi(argv[1]);
  if (r < 0 || r > 4)
    return 2;
  search(0, H, H, 0, 1, H, H, H, H);
  cout << r << ',' << choices << ',' << dead << ',' << best.size() << ','
       << best << endl;
}
