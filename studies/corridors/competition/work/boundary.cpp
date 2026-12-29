#include "logic.hpp"
#include <array>
#include <fstream>
#include <tuple>
struct Row {
  T t, r;
  int x, y, h, z, d, n, m, is;
  T later;
  int len;
  bool loss = false, edge = false;
  int at(int i, int k) const {
    return R + x + (R + y) * W + (i + min(0, 5 - k)) * D[h] +
           (i + min(5, k)) * D[(h + 1) % 4];
  }
  void tag(int dx) {
    for (int i = 0; i < n; i++)
      for (int k = 0; k < 9; k++) {
        int q = at(i, k);
        assert(q >= 0 && q < N && int(grid[q]) + dx >= 0 &&
               int(grid[q]) + dx <= 255);
        grid[q] += dx;
      }
  }
};
const string allowed[][9] = {
    {"1236", "12", "2", "2", "2", "2", "2", "12", "1236"},
    {"1236", "12", "2", "2", "2", "12", "12", "1236", "1236"}};
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  T t = anchors[j].t, stop = anchors[j + 2].t;
  vector<Row> all;
  Row w;
  ifstream f("postplan");
  vector<tuple<T, int, int>> events;
  while (f >> w.t >> w.x >> w.y >> w.h >> w.r >> w.z >> w.d >> w.n >> w.m >>
         w.is >> w.later >> w.len) {
    if (!w.n || w.r <= t || w.t + 43 >= stop)
      continue;
    events.emplace_back(max(t, w.t + 43), 1, all.size());
    events.emplace_back(min(stop, w.r), -1, all.size());
    all.push_back(w);
  }
  events.emplace_back(anchors[j + 1].t, 0, 0);
  events.emplace_back(stop, 0, 0);
  sort(events.begin(), events.end());
  vector<vector<pair<int, int>>> lines(4 * W);
  auto key = [](int x, int y, int dir) {
    return (dir % 2 ? 3 * W + x + y : W + x - y);
  };
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  for (auto [end, op, i] : events) {
    for (; t < end; t++) {
      int c = grid[p];
      if (c >= 8) {
        int x = p % W - R, y = p / W - R;
        for (int side = 0; side < 2; side++)
          for (auto [id, k] : lines[key(x, y, side)]) {
            auto &a = all[id];
            if (a.loss && a.edge)
              continue;
            int q[] = {y - a.y, x - a.x, a.y - y, a.x - x};
            int layer = max(q[a.h], q[(a.h + 1) % 4] - 5);
            if (layer < 0 || layer >= a.n)
              continue;
            assert(a.at(layer, k) == p);
            bool edge = !a.edge && (k == 0 || k == 8) && (c & 7) == 3;
            bool bad = !a.loss && allowed[layer == a.n - 1][k].find(char(
                                      '0' + ((c & 7) + 1) % 7)) == string::npos;
            if (edge || bad) {
              printf("%lld %lld %d %d %d %d %d %d\n", a.t, t, layer, k,
                     (h + 4 - a.h) % 4, c & 7, int(bad), int(edge));
              a.edge |= edge;
              a.loss |= bad;
            }
          }
      }
      auto m = lut[h][c & 7];
      grid[p] = m.c | (c & 248);
      p += m.step;
      h = m.h;
    }
    if (!op) {
      auto a = anchors[t / 1000000000LL];
      assert(p == R + W * R + a.x + W * a.y && h == a.h);
      continue;
    }
    auto &a = all[i];
    a.tag(8 * op);
    for (int k = 0; k < 9; k++) {
      int p0 = a.at(0, k);
      auto &l = lines.at(key(p0 % W - R, p0 / W - R, a.h));
      if (op == 1)
        l.emplace_back(i, k);
      else {
        auto it = find(l.begin(), l.end(), make_pair(i, k));
        assert(it != l.end());
        *it = l.back();
        l.pop_back();
      }
    }
  }
}
