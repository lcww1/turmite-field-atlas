#include <algorithm>
#include <cassert>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;
using T = long long;
string w = "LRRRLLR";
int k = 3;
int rightCount(int n) {
  int v = (n / w.size()) * count(w.begin(), w.end(), 'R');
  for (int j = 0; j < n % int(w.size()); j++)
    v += w[j] == 'R';
  return v;
}
bool rt(int n) { return w[n % w.size()] == 'R'; }
FILE *check;
struct Face {
  int firstD = 0;
  int x = 0, y0, lo, hi, y1, old1, n = 0, first, base1, pred = 0, extra = 0,
      paired = 0;
  int newpair = 0, spent = 0, hot = 0, peak = 0, foot = 0, back = 0, cold = 0,
      other = 0;
  int inward = 0;
  T start, prev;
  struct Block {
    T t;
    int y, c;
  };
  vector<Block> runs;
  int a[40001] = {};
  int &at(int y) {
    assert(-19998 < y && y < 19998);
    return a[y + 20000];
  }
  void launch(int d, T t, int y) {
    assert(pred == 0 || pred == first);
    for (auto j : runs)
      fprintf(stdout, "%d %d %lld %d %d\n", d, x, j.t, j.y, j.c);
    runs.clear();
    assert(n > 0 && !(n % 2) && t == prev + 1 && y == y1);
    bool up = y == base1 + 1;
    assert(rt(at(base1)) != rt(at(y)) && rt(at(y)) == up);
    int jmax = 0, outer = 0, un = 0, nb = 0, ng = 0, hl = 0;
    if (d == 2 && x == 7316) {
      FILE *f = fopen("rare", "w");
      for (int j = lo; j <= hi; j++)
        if (at(j) > 1 || abs(j - y) < 10)
          fprintf(f, "%d %d %d %d\n", j, at(j), rightCount(at(j)),
                  at(j) - rightCount(at(j)));
      fclose(f);
    }
    int bottom = hi, top = lo;
    for (int j = lo - 2; j <= hi + 2; j++) {
      int v = at(j);
      if (v) {
        bottom = min(bottom, j);
        top = max(top, j);
        un++;
        jmax = max(jmax, v);
      }
      if (((j - y0) & 1) == 0) {
        int m = at(j + 1);
        int rr = rightCount(v);
        assert(v - rr == m - rightCount(m));
        assert(rr == rightCount(at(j - 1)));
        assert(bool(v) == bool(m));
        nb += v > 0;
        hl += max(v - rr - 1, 0);
        ng += rr >= k;
      }
    }
    assert(un == nb * 2 && n / 2 == nb + spent + hl + 1);
    assert(top >= bottom && !(un % 2));
    int gaps = (top - bottom + 1 - un) / 2;
    const int aa = at(base1), bb = at(y);
    at(base1)++;
    at(y)++;
    int span = 0;
    while (rt(at(y + 1 + span)))
      span++;
    int newer = 1 + span / 2;
    bool free = spent < k;
    if (ng == 0) {
      assert(hl == 0 && !up && aa == 1 && bb == 0);
      int m = 0;
      while (at(y + 2 * m + 1) > 0)
        m++;
      assert(newer == m + 1 && !(span % 2));
      if (!gaps)
        assert(y == bottom - 1 && newer == nb + 1);
    }
    fprintf(check,
            "%d,%d,%lld,%lld,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%"
            "d,%d,%d,%d\n",
            d, x, start, t, y0, y, first, nb, gaps, bottom, top, spent, hl, ng,
            peak, jmax, int(up), aa, bb, span, newer, n, paired, old1);
    pred = newer;
    for (int j = lo; j <= hi; j++)
      at(j) = 0;
  }
  void read(int d, T t, int level, int y, int h, int c) {
    if (level <= 0 || level < x)
      return;
    if (level != x) {
      assert(level == x + 1 && h == 1 && c == 0);
      if (x)
        launch(d, t, y);
      x = level;
      lo = hi = y0 = y;
      start = t;
      n = 0;
      first = spent = peak = paired = 0;
      old1 = -1;
    }
    assert(c == at(y) % int(w.size()));
    lo = min(y, lo);
    hi = max(y, hi);
    if (!(n % 2)) {
      if (runs.size() && runs.back().y + 2 * runs.back().c == y &&
          runs.back().t + 4LL * runs.back().c == t)
        runs.back().c++;
      else
        runs.push_back({t, y, 1});
      assert(h == 1 && (y - y0) % 2 == 0);
      if (t == start + 4LL * first && y == y0 + 2 * first) {
        assert(c == 0);
        first++;
      } else if (old1 == -1)
        old1 = t - start;
      if (pred)
        assert(first <= pred);
      base1 = y;
    } else {
      assert(t == prev + 1 && y == base1 + (rt(at(base1)) ? -1 : 1) &&
             h == (y < base1 ? 2 : 0));
      if (rt(at(base1)) == rt(at(y))) {
        if (rt(at(y))) {
          spent++;
          peak = max(peak, rightCount(at(y)) + 1);
        }
        at(base1)++;
        at(y)++;
        paired++;
        if (pred && first < pred)
          assert(t == start + 4LL * (first - 1) + 1 && y == y0 + 2 * first - 1);
      }
    }
    y1 = y;
    prev = t;
    n++;
  }
} a[4];
char buf[1 << 20];
int pos = 0, m = 0;
inline int get() {
  if (pos == m) {
    pos = 0;
    m = fread(buf, 1, sizeof(buf), stdin);
    if (!m)
      return -1;
  }
  return buf[pos++];
}
T num() {
  int v = get();
  if (v < 0)
    return -1;
  int sign = 1;
  if (v == '-')
    sign = -1, v = get();
  T t = 0;
  while (v >= '0' && v <= '9') {
    t = t * 10 + v - '0';
    v = get();
  }
  return t * sign;
}
int main(int argc, char **argv) {
  if (argc > 1) {
    w = argv[1];
    k = 0;
    while (w[k + 1] == 'R')
      k++;
  }
  check = fopen("checked", "w");
  fprintf(check, "side,level,start,next,entry,exit,initial,pairs,holes,min,max,"
                 "RR,lateLL,loaded,peak,maxWrites,up,fromWrites,toWrites,span,"
                 "following,departures,reflect,breakTime\n");
  T prev = -1;
  while (true) {
    T t = num();
    if (t < 0)
      break;
    int x = num(), y = num(), h = num(), c = num();
    assert(t > prev);
    prev = t;
    a[0].read(0, t, x, y, h, c);
    a[1].read(1, t, y, -x, (h + 1) % 4, c);
    a[2].read(2, t, -x, -y, (h + 2) % 4, c);
    a[3].read(3, t, -y, x, (h + 3) % 4, c);
  }
  for (int d = 0; d < 4; d++)
    fprintf(stderr, "%d %d %lld %d %d\n", d, a[d].x, a[d].start, a[d].first,
            a[d].pred);
}
