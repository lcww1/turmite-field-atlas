// Reads note 44's strict record table. Relative heading 0 = north, 1 = east.
// Mark the perimeter of each translated square after the outgoing steps.
// Keep the low four bits as the physical colour.
#include "scan.cpp"
#include <array>
#include <fstream>
#include <iostream>
#include <sstream>
#include <vector>
using namespace std;
struct Box {
  T t;
  int d, n, z, r;
  T exit() const { return t + 2 * r + 1; }
  int p(int u, int v) const {
    return R + W * R + (n + u) * D[(5 - d) % 4] + (z + v) * D[(4 - d) % 4];
  }
  int bad = 0, rail = 0, x = 0, y = 0, c = 0;
  void mark(int delta) {
    auto put = [&](int u, int v) {
      int q = p(u, v);
      assert(grid[q] + delta >= 0 && grid[q] + delta <= 255);
      grid[q] += delta;
    };
    for (int i = -r; i <= r + 2; i++) {
      put(i, r);
      put(i, -r - 2);
      if (i > -r && i < r + 2) {
        put(-r, i - 2);
        put(r + 2, i - 2);
      }
    }
  }
  void begin(int q, int h) {
    assert(n + r + 3 < R && abs(z) + r + 3 < R);
    assert(q == p(-(r % 2), r + 1) && ((h + d) % 4) == 0);
    for (int v = -r - 2; v <= -r - 1; v++)
      for (int u = -r; u < 0; u++) {
        int a = grid[p(u, v)] & 15;
        if (a != (u == -1 ? 0 : u == -2 ? 1 : 2)) {
          if (!bad) {
            x = u;
            y = v;
            c = a;
          }
          bad++;
          rail += (u >= -2);
        }
      }
    mark(16);
  }
  void report(T t1, int u, int v, int h) {
    cout << t << " " << d << " " << n << " " << z << " " << r << " " << bad
         << " " << rail << " " << x << " " << y << " " << c << " " << t1 << " "
         << u << " " << v << " " << h << "\n";
  }
};
int main(int argc, char **argv) {
  int k = atoi(argv[1]), j = atoi(argv[2]), end = atoi(argv[3]);
  assert(k == 7 || k == 16);
  bool seven = k == 7;
  assert(seven || (!j && end == 11));
  start(j);
  vector<Box> all, active;
  string line;
  while (getline(cin, line)) {
    istringstream in(line);
    Box a;
    assert(in >> a.t >> a.d >> a.n >> a.z >> a.r);
    if (!seven)
      a.d = (5 - a.d) % 4;
    if (a.r >= 3 && a.exit() >= 1000000000LL * j &&
        a.exit() < 1000000000LL * end)
      all.push_back(a);
  }
  sort(all.begin(), all.end(),
       [](Box a, Box b) { return a.exit() < b.exit(); });
  int p = R + R * W + anchors[j].x + anchors[j].y * W, h = anchors[j].h;
  Move lut[4][16];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < k; c++) {
      int q = (i + ((seven ? rule : "LRRRRRRLLLLLRRLR")[c] == 'R' ? 1 : 3)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % k)};
    }
  T t = anchors[j].t, limit = seven ? 100000000000LL : 10652305407LL;
  size_t next = 0;
  for (int e = j + 1; t < limit; e++) {
    T done = min(1000000000LL * e, limit);
    while (t < done) {
      T stop = next < all.size() ? min(all[next].exit(), done) : done;
      for (; t < stop; t++) {
        B a = grid[p];
        if (a >= 16) {
          int x = p % W - R, y = p / W - R, co[] = {x, y, -x, -y};
          for (int i = (int)active.size() - 1; i >= 0; i--) {
            Box b = active[i];
            int u = co[b.d] - b.n, v = co[(b.d + 1) % 4] - b.z;
            if (max(abs(u - 1), abs(v + 1)) == b.r + 1) {
              b.mark(-16);
              b.report(t, u, v, (h + b.d) % 4);
              active[i] = active.back();
              active.pop_back();
            }
          }
          a = grid[p];
          assert(a < k);
        }
        auto m = lut[h][a];
        grid[p] = m.c;
        h = m.h;
        p += m.step;
      }
      if (t < done) {
        Box b = all[next++];
        b.begin(p, h);
        active.push_back(b);
      }
    }
    if (seven)
      assert(p == R + R * W + anchors[e].x + anchors[e].y * W &&
             h == anchors[e].h);
    else if (t == limit)
      assert(h == 1 && p == R + R * W + 4450 + 3167 * W);
    if (e >= end && active.empty())
      break;
  }
  assert(next == all.size());
  for (auto b : active)
    b.report(-1, 0, 0, 0);
}
