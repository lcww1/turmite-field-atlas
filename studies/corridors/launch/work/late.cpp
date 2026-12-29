#include "logic.hpp"
#include <fstream>
#include <unordered_map>
// First contact in a later checkpoint interval. Mark all outstanding
// patches when the interval begins, even if a previous interval might
// subsequently give an earlier result.
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  start(j);
  int p = R + R * W + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  T t = anchors[j].t;
  vector<Trial> trials;
  ifstream fin("pending");
  T s;
  int x, y, d;
  while (fin >> s >> x >> y >> d)
    if (s < t)
      trials.push_back({R + x + W * (R + y), d, s});
  unordered_map<int, vector<int>> pts;
  for (int i = 0; i < (int)trials.size(); i++) {
    auto a = trials[i];
    for (int k = 0; k < 15; k++) {
      int q = a.at(u[k], v[k]);
      grid[q] |= 8;
      pts[q].push_back(i);
    }
  }
  Move lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      int q = (i + (rule[c] == 'L' ? 3 : 1)) % 4;
      lut[i][c] = {D[q], B(q), B((c + 1) % 7)};
    }
  for (int e = j + 1; e <= j + 2; e++) {
    for (; t < anchors[e].t; t++) {
      int c = grid[p];
      if (c >= 8) {
        for (int id : pts.at(p)) {
          auto &a = trials[id];
          if (!a.launch ||
              t < ((a.launch / 2000000000LL) + 1) * 2000000000LL + 42)
            continue;
          int r = 0;
          while (r < 15 && a.at(u[r], v[r]) != p)
            r++;
          assert(r < 15);
          cout << "R " << a.launch << " " << t << " " << r << " "
               << ((h - a.h + 4) % 4) << " " << a.mark(0) << " " << a.forecast()
               << "\n";
          a.launch = 0;
        }
        c &= 7;
      }
      auto q = lut[h][c];
      grid[p] = q.c | (t < anchors[j].t + 42 ? (grid[p] & 8) : 0);
      h = q.h;
      p += q.step;
    }
    assert(p == R + W * R + anchors[e].x + W * anchors[e].y &&
           h == anchors[e].h);
  }
}
