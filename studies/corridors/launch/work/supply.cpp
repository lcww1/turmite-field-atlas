// Read the full tape needed for each trial before the first departure.
#include "scan.cpp"
#include <cassert>
#include <cstring>
#include <fstream>
#include <iostream>
#include <sstream>
#include <vector>
using namespace std;
struct Event {
  T t;
  int x, y, h, n;
};
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  T t = anchors[j].t, limit = 100000000000LL;
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  int e = j + 1;
  char hist[1024] = {};
  auto to = [&](T end) {
    assert(t <= end && end <= limit);
    while (t < end) {
      T b = min(end, anchors[e].t);
      for (; t < b; t++) {
        int c = grid[p];
        auto v = lut[h][c];
        hist[t & 1023] = c + '0';
        h = v.h;
        grid[p] = v.c;
        p += v.step;
      }
      if (t == anchors[e].t) {
        assert(p == R + R * W + anchors[e].x + W * anchors[e].y &&
               h == anchors[e].h);
        e++;
      }
    }
  };
  string line;
  ifstream in("turns");
  vector<Event> a;
  while (getline(in, line)) {
    Event w;
    istringstream f(line);
    assert(f >> w.t >> w.x >> w.y >> w.h >> w.n);
    if ((w.t - 512) / 2000000000LL * 2 == j)
      a.push_back(w);
  }
  auto history = [&](int len) {
    for (int i = -len; i < 0; i++)
      putchar(hist[(t + i) & 1023]);
  };
  struct Mark {
    T t;
    int x, y, h, n;
  };
  vector<pair<T, int>> events;
  for (int i = 0; i < (int)a.size(); i++) {
    events.emplace_back(a[i].t, i + 1);
    events.emplace_back(a[i].t + 42LL * a[i].n + 192, -1 - i);
  }
  sort(events.begin(), events.end());
  for (auto [b, i] : events) {
    to(b);
    if (i < 0) {
      printf("E %lld ", a[-i - 1].t);
      history(192);
      puts("");
      continue;
    }
    auto w = a[i - 1];
    assert(p == R + W * R + w.x + w.y * W && w.h == h);
    int U = D[h], V = D[(h + 1) % 4];
    int endP = p + w.n * (U + V);
    for (int pos : {p, endP})
      assert(max(abs(pos % W - R), abs(pos / W - R)) + 10 < R);
    auto read = [&](int u, int v) { return '0' + grid[p + u * U + v * V]; };
    printf("S %lld ", t);
    history(512);
    putchar(' ');
    for (auto z : {pair(-3, 4),
                   {-2, 2},
                   {-2, 3},
                   {-2, 4},
                   {-1, 1},
                   {-1, 2},
                   {-1, 3},
                   {-1, 4}})
      putchar(read(z.first, z.second));
    putchar(' ');
    for (int s = 0; s < w.n + 1; s++) {
      for (int v = 0; v <= 5; v++)
        putchar(read(s, v + s));
      for (int u = -1; u >= -3; u--)
        putchar(read(u + s, 5 + s));
    }
    puts("");
  }
  to(max(t, anchors[j + 2].t));
}
