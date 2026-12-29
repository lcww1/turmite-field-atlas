// West entries in the fixed world frame (-u,v). Index every departure
// on each of the prospective obstructing sites, and all writes to the
// rows still to arrive after level 6082.
#include "scan.cpp"
#include <fstream>
#include <iostream>
#include <sstream>
using namespace std;
constexpr int X = 5332, Y = 866, U = 6944, V = 2256;
constexpr T epoch = 24795324935LL;
struct Point {
  int count = 0, after = 0, original = 0;
  T last = 0;
};
Point cells[U - X + 1][V - Y + 1];
int site(int u, int v) { return R - u + (R + v) * W; }
int main() {
  start(16);
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  T t = anchors[16].t;
  int p = site(-anchors[16].x, anchors[16].y), h = anchors[16].h;
  assert(-anchors[16].x < X);
  for (int u = X; u <= U; u++)
    for (int v = Y; v <= V; v++) {
      assert(!grid[site(u, v)]);
      grid[site(u, v)] = 8;
    }
  ofstream diag("diagonal"), supply("incoming"), around("impact");
  int e = 17;
  ifstream f("views");
  string line;
  while (getline(f, line)) {
    T end;
    int d, i, z, r;
    istringstream in(line);
    assert(in >> end >> d >> i >> z >> r);
    if (d != 2 || i < 6082)
      continue;
    if (i > 6944)
      break;
    while (t < end) {
      T stop = min(end, anchors[e].t);
      for (; t < stop; t++) {
        auto a = grid[p];
        auto q = lut[h][a & 7];
        if (a >= 8) {
          int u = R - p % W, v = p / W - R;
          Point &pt = cells[u - X][v - Y];
          pt.count++;
          pt.after += (t >= epoch);
          pt.last = t;
          if (u - v == 3411 && v >= 1921 && v <= 2255)
            diag << v - 1921 << " " << t << " " << h << " " << (a & 7) << " "
                 << pt.count << "\n";
          if (t >= 25272991353LL && abs(u - 5680) <= 22 && abs(v - 2240) <= 15)
            around << t << " " << u << " " << v << " " << h << " " << (a & 7)
                   << "\n";
        }
        grid[p] = q.c + (a & 8);
        h = q.h;
        p += q.step;
      }
      if (t == anchors[e].t) {
        assert(p == site(-anchors[e].x, anchors[e].y) && h == anchors[e].h);
        e++;
      }
    }
    assert(p == site(i, -z) && h == 3 && z == 5967 - i);
    if (i == 6082)
      for (int u = X; u <= U; u++)
        for (int v = Y; v <= V; v++)
          cells[u - X][v - Y].original = grid[site(u, v)] & 7;
    if (i == 6944)
      break;
    assert(r == min(i - X, 1277));
    int changed = 0, frozen = 0, old = 0, one = 0, more = 0, errors = 0,
        edits = 0;
    T latest = 0;
    for (int v = i - 5967 + r + 1; v <= i - 5967 + r + 2; v++)
      for (int u = i - r; u < i; u++) {
        assert(u >= X && u <= U && v >= Y && v <= V);
        auto &a = cells[u - X][v - Y];
        int c = grid[site(u, v)] & 7;
        assert(c == a.count % 7 && c == (a.original + a.after) % 7);
        if (a.after == 0)
          frozen++;
        else if (a.after == 1)
          one++;
        else
          more++;
        changed += (a.original != c);
        old += (a.count > c);
        edits += a.after;
        if (c != (u == i - 1 ? 0 : u == i - 2 ? 1 : 2)) {
          assert(u == i - r && v == i - 5967 + r + 2 && c == 4);
          errors++;
        }
        latest = max(latest, a.last);
      }
    assert(errors == (i >= 6609));
    supply << i << " " << end << " " << r << " " << frozen << " " << one << " "
           << more << " " << edits << " " << changed << " " << old << " "
           << errors << " " << latest << "\n";
  }
}
