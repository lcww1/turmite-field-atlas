#include "scan.cpp"
#include <fstream>
#include <iostream>
#include <sstream>
#include <vector>
using namespace std;
int at(int u, int v) { return R - u + (R + v) * W; }
int main() {
  start(22);
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  T t = anchors[22].t;
  int p = at(-anchors[22].x, anchors[22].y), h = anchors[22].h;
  ofstream out("passages"), log("preparation");
  int e = 23;
  auto to = [&](T end, bool save = false) {
    while (t < end) {
      while (t < min(end, anchors[e].t)) {
        auto a = grid[p];
        if (save)
          out << t << " " << R - p % W << " " << p / W - R << " " << h << " "
              << (int)a << "\n";
        auto q = lut[h][a];
        grid[p] = q.c;
        h = q.h;
        p += q.step;
        t++;
      }
      if (t == anchors[e].t) {
        assert(p == at(-anchors[e].x, anchors[e].y) && h == anchors[e].h);
        e++;
      }
    }
  };
  for (T start : {23646962023LL, 23647863219LL}) {
    to(start - 200);
    to(start + (start == 23646962023LL ? 16000 : 1600), true);
  }
  to(24795324935LL);
  int defects = 0;
  for (int v = 866; v <= 2255; v++)
    for (int u = max(5332, v + 3411); u <= 6082; u++) {
      int want = u == 6082 || u == 6081 ? 0
                 : u == 6080            ? 1
                 : u - v == 3411        ? 4
                                        : 2;
      if (grid[at(u, v)] != want)
        defects++;
    }
  assert(defects == 0);
  ifstream f("views");
  string line;
  T ends[6945] = {};
  while (getline(f, line)) {
    T end;
    int d, i, z, r;
    istringstream in(line);
    assert(in >> end >> d >> i >> z >> r);
    if (d == 2 && i >= 6082 && i <= 6944)
      ends[i] = end;
  }
  for (int k = 6082; k < 6943; k++) {
    assert(t == ends[k] && p == at(k, k - 5967) && h == 3);
    int r = min(k - 5332, 1277), lo = k - 5967 + r + 1, hi = 2255;
    int wrong = 0, visited = 0, late = 0, seen[2300][2] = {};
    T first = 0;
    while (t < ends[k + 1]) {
      if (t == anchors[e].t) {
        assert(p == at(-anchors[e].x, anchors[e].y) && h == anchors[e].h);
        ++e;
      }
      int u = R - p % W, v = p / W - R;
      if (lo <= v && v <= hi && u >= max(5332, 3411 + v)) {
        if (!first)
          first = t;
        if (u < k - 2 || u >= k)
          wrong++;
        else {
          int j = u - k + 2;
          wrong += seen[v][j]++ > 0 || grid[p] != 1 - j;
          visited++;
        }
      }
      auto q = lut[h][grid[p]];
      grid[p] = q.c;
      h = q.h;
      p += q.step;
      t++;
    }
    for (int v = lo; v <= hi; v++)
      for (int j = 0; j < 2; j++)
        late += seen[v][j] == 0;
    log << k << " " << lo << " " << hi << " " << ends[k + 1] << " " << first
        << " " << visited << " " << wrong << " " << late << "\n";
  }
  to(25396707247LL - 2500);
  to(25396707247LL + 8500, true);
  to(ends[6944]);
  assert(p == at(6944, 977) && h == 3);
}
