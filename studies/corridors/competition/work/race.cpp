#include "logic.hpp"
#include <fstream>
#include <set>
#include <tuple>
struct Case {
  T s, r;
  int x, y, h, n, z, d, m, b, direct;
  string wall;
  int pos() const { return (R + x) + (R + y) * W; }
  int at(int i, int k) const {
    return pos() + (i + min(0, 5 - k)) * D[h] +
           (i + min(k, 5)) * D[(h + 1) % 4];
  }
  void tag(int change, bool sample) {
    if (sample)
      printf("S %lld ", s);
    for (int i = -1; i < b; i++)
      for (int k = -1; k <= 9; k++) {
        int q = at(i, k);
        assert(q >= 0 && q < N && int(grid[q]) + change >= 0 &&
               int(grid[q]) + change < 256);
        if (sample)
          putchar('0' + (grid[q] & 7));
        grid[q] += change;
      }
    if (sample)
      puts("");
  }
  void write(T t, int p, int g, int c) const {
    int a = p % W - R - x, b1 = p / W - R - y, vec[] = {b1, a, -b1, -a};
    int u = vec[h], v = vec[(h + 1) % 4], k = v - u, i = max(u, v - 5);
    if (k < -1 || k > 9 || i < -1 || i >= b)
      return;
    assert(at(i, k) == p);
    printf("%c %lld %lld %d %d %d %d\n", t < s ? 'H' : 'G', s, t, i, k,
           (g + 4 - h) % 4, c);
  }
};
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  T startT = anchors[j].t, stop = anchors[j + 2].t, t = startT;
  vector<Case> rows;
  set<int> active;
  ifstream f("plan");
  Case a;
  vector<tuple<T, int, int>> e;
  while (f >> a.s >> a.x >> a.y >> a.h >> a.n >> a.wall >> a.r >> a.z >> a.d >>
         a.m >> a.b >> a.direct) {
    int i = rows.size();
    rows.push_back(a);
    auto interval = [&](T lo, T hi, int first, int last) {
      if (hi < startT || lo >= stop)
        return;
      e.emplace_back(max(lo, startT), lo < startT ? 0 : first, i);
      if (hi < stop)
        e.emplace_back(hi, last, i);
    };
    if (a.direct)
      interval(0, a.s, 0, 1);
    interval(a.s + 43, a.r, 2, 3);
    if (a.r + 1024 > startT && a.r < stop) {
      e.emplace_back(max(startT, a.r), 4, i);
      e.emplace_back(min(stop, a.r + 1024), 5, i);
    }
  }
  e.emplace_back(anchors[j + 1].t, 6, 0);
  e.emplace_back(stop, 6, 0);
  sort(e.begin(), e.end());
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  char buf[2048];
  for (auto [when, op, id] : e) {
    for (; t < when; t++) {
      int c = grid[p];
      if (c >= 8)
        for (int i : active)
          rows[i].write(t, p, h, c & 7);
      buf[t & 2047] = '0' + (c & 7);
      auto m = lut[h][c & 7];
      grid[p] = m.c | (c & 248);
      p += m.step;
      h = m.h;
    }
    if (op == 6) {
      auto l = anchors[t / 1000000000LL];
      assert(l.h == h && p == R + W * R + l.x + W * l.y);
      continue;
    }
    auto &w = rows[id];
    Trial q{w.pos(), w.h, w.s};
    if (op == 4)
      continue;
    if (op == 5) {
      T t0 = max(startT, w.r);
      printf("F %lld %lld ", w.s, t0);
      for (T v = t0; v < t; v++)
        putchar(buf[v & 2047]);
      puts("");
      continue;
    }
    if (op == 2 || op == 3) {
      auto check = q.forecast();
      assert(stoi(check) == (op == 2 ? w.n : w.m));
      if (op == 2) {
        assert(check.substr(check.find(' ') + 1) == w.wall);
        assert(p == q.at(-3, 0) && h == (w.h + 3) % 4);
      } else
        assert(p == q.at(u[w.z], v[w.z]) && h == (w.h + w.d) % 4);
    }
    if (op == 0 || op == 2) {
      assert(active.insert(id).second);
      w.tag(8, op == 2);
    } else {
      assert(active.erase(id));
      w.tag(-8, false);
    }
  }
}
