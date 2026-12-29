#include "logic.hpp"
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  uint64_t want = 0, sig = 0;
  char old[64];
  for (int i = 0; i < 43; i++)
    want = 2 * want + (rule[prep[i] - '0'] == 'R');
  T t = anchors[j].t;
  vector<Trial> active;
  for (int e = j + 1; e <= 100; e++) {
    T stop = anchors[e].t;
    for (; t < stop; t++) {
      int c = grid[p];
      if (c >= 8) {
        for (int i = int(active.size()) - 1; i >= 0; i--) {
          auto a = active[i];
          int r = -1;
          for (int k = 0; k < 15; k++)
            if (a.at(u[k], v[k]) == p)
              r = k;
          if (r < 0)
            continue;
          auto w = a.mark(-8);
          cout << "R " << a.launch << " " << t << " " << r << " "
               << ((h - a.h + 4) % 4) << " " << w << " " << a.forecast()
               << "\n";
          active[i] = active.back();
          active.pop_back();
        }
        c = grid[p];
        assert(c < 7);
      }
      auto op = lut[h][c];
      grid[p] = op.c;
      h = op.h;
      p += op.step;
      sig = sig * 2 + (rule[c] == 'R');
      old[t % 64] = c + '0';
      if (((sig & ((1ULL << 43) - 1)) == want) && t >= anchors[j].t + 42) {
        int d = (h + 1) % 4;
        Trial a{p + 3 * D[d], d, t - 42};
        int x = a.p % W - R, y = a.p / W - R;
        assert(max(abs(x), abs(y)) < R - 10);
        cout << "S " << a.launch << " " << x << " " << y << " " << a.h << " ";
        for (T z = t - 42; z <= t; z++)
          cout << old[z & 63];
        cout << " " << a.mark(8) << " " << a.forecast() << "\n";
        active.push_back(a);
      }
      if (t + 1 >= anchors[j + 2].t + 42)
        break;
    }
    if (t == stop)
      assert(p == R + W * R + anchors[e].x + W * anchors[e].y &&
             h == anchors[e].h);
    if (t + 1 >= anchors[j + 2].t + 42)
      break;
  }
  if (!active.empty())
    cerr << j << " pending " << active.size() << "\n";
}
