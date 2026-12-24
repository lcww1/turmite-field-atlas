#include <random>
// Search reflected edits preserving the physical turns. The independent
// checker in outward.py balances each changed row and replays both boards.
#include <algorithm>
#include <array>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <vector>
using namespace std;
constexpr int W = 132, N = W * 152, O = W * 76 + 55, M = O + 10 * W + 48;
int delta[] = {W, 1, -W, -1};
int step(int h, int c) { return (h + (1 <= c && c <= 4 ? 3 : 1)) & 3; }
struct Board {
  unsigned char d[N];
  int radius(vector<int> *log = nullptr) const {
    int i = M, h = 0, r = 90;
    do {
      if (i == O && h == 0)
        return -1;
      int x = i % W - 55, y = i / W - 76;
      r = min(r, max(abs(x), max(y, -y - 1)));
      if (log)
        log->push_back(y >= 0 ? i : i + W * (-2 * y - 1));
      h = step(h, d[i]);
      i += delta[h];
      if (i < 0 || i >= N)
        return -2;
    } while (i != M || h != 0);
    return r;
  }
};
int main(int argc, char **argv) {
  if (argc != 3)
    return 1;
  ifstream d(argv[1], ios::binary), q(argv[2]);
  long long t, u;
  int m;
  char c;
  Board a, b;
  while (q >> t >> c >> u >> c >> m) {
    d.read((char *)a.d, N);
    if (!d)
      return 2;
    b = a;
    int i = O, h = 0;
    for (long long j = t; j < u; j++) {
      h = step(h, b.d[i]);
      b.d[i] = (b.d[i] + 1) % 10;
      i += delta[h];
    }
    if (i != O || h)
      return 3;
    if (!(m & 1) || a.radius() < 0)
      continue;
    vector<int> points;
    a.radius(&points);
    b.radius(&points);
    sort(points.begin(), points.end());
    points.erase(unique(points.begin(), points.end()), points.end());
    vector<pair<int, int>> slots;
    for (int v : points) {
      if (v % W < 12 || v % W > 112)
        continue;
      int left = a.d[v], n = (b.d[v] - left + 10) % 10;
      if (!n && left % 2) {
        slots.emplace_back(v, (left <= 3 ? 5 : 1));
        continue;
      }
      if (!n || left % 2)
        continue;
      for (int z = left % 2; z < 10; z += 2) {
        if (z == left || ((z == 2 || z == 4) != (left == 2 || left == 4)))
          continue;
        bool same = true;
        for (int j = 0; j < n; j++)
          same &= step(0, (z + j) % 10) == step(0, (left + j) % 10);
        if (same && step(0, (z + n) % 10) != step(0, (left + n) % 10)) {
          slots.emplace_back(v, z);
          break;
        }
      }
    }
    if (slots.empty())
      continue;
    mt19937_64 engine(t);
    for (int trial = 0; trial < 90000; trial++) {
      Board g = b, f = a;
      vector<pair<int, int>> used;
      int count = 2 + trial % 36;
      for (int j = 0; j < count; j++) {
        auto [v, z] = slots[engine() % slots.size()];
        if (f.d[v] == z)
          continue;
        int w = (151 - v / W) * W + v % W;
        f.d[v] = f.d[w] = z;
        g.d[v] = g.d[w] = (z + b.d[v] - a.d[v] + 10) % 10;
        used.emplace_back(v, z);
      }
      if (f.radius() < 0 || g.radius() <= f.radius())
        continue;
      for (auto &p : used) {
        int v = p.first, w = (151 - v / W) * W + v % W, u = g.d[v], l = f.d[v];
        g.d[v] = g.d[w] = b.d[v];
        f.d[v] = f.d[w] = a.d[v];
        if (f.radius() >= 0 && g.radius() > f.radius())
          p.second = -1;
        else {
          g.d[v] = g.d[w] = u;
          f.d[v] = f.d[w] = l;
        }
      }
      printf("%lld %d %d %d", t, f.radius(), b.radius(), g.radius());
      for (auto [v, z] : used)
        if (z >= 0)
          printf(" %d %d %d %d", v % W - 55, v / W - 76, a.d[v], z);
      puts("");
      fflush(stdout);
      break;
    }
  }
}
