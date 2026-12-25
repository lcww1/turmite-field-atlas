// Test the complete set of departure counts on the initial frozen target cycle.
// For active blocks, replay every move, logging the first field of each
// potentially relevant trip. The independent Python walk checks all switches.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using U = uint64_t;
constexpr int W = 132, N = W * 152, H = 76 * W + 55, K = H + 10 * W + 48,
              C = H + 44, WEST = H + 46 * W - 45;
constexpr int step[] = {W, 1, -W, -1};
constexpr int turn[] = {1, 3, 3, 3, 3, 1, 1, 1, 1, 1};
using Field = array<unsigned char, N>;
using Counts = array<U, N>;
void need(bool b) {
  if (!b)
    throw runtime_error("cycle or endpoint invariant");
}
struct Site {
  U count, last;
};
static_assert(sizeof(Site) == 16);
struct Home {
  U t = 0;
  Counts a;
  Field d;
  void read(ifstream &in, U off, U clock, int x, int y, int h) {
    t = clock;
    array<Site, N> buf;
    in.seekg(off);
    in.read((char *)buf.data(), sizeof(buf));
    need(bool(in));
    U sum = 0;
    for (int j = 0; j < N; j++) {
      sum += a[j] = buf[j].count;
      need(buf[j].last <= t);
    }
    need(sum == t);
    int k = H + x + W * y;
    while (k != H || h != 0) {
      k -= step[h];
      need(unsigned(k) < N && a[k] && clock - t < 2 * N);
      h = (h + 4 - turn[--a[k] % 10]) & 3;
      --t;
    }
    for (int j = 0; j < N; j++) {
      d[j] = a[j] % 10;
      need(a[j] == a[(151 - j / W) * W + j % W]);
    }
  }
};
struct Orbit {
  int site, id;
  vector<int> walk;
  int radius;
  bool connected;
  void trace(const Field &f, Field &mask) {
    for (int z : walk)
      mask[z >> 2] &= ~id;
    walk.clear();
    radius = 100;
    connected = false;
    int k = site, h = id == 1 ? 0 : (id == 2 ? 2 : 3);
    do {
      need(unsigned(k) < N && walk.size() < 2 * N);
      walk.push_back(k * 4 + h);
      mask[k] |= id;
      radius = min(radius, max({abs(k % W - 55), k / W - 76, 75 - k / W}));
      if (k == H && h == 0)
        connected = true;
      h = (h + turn[f[k]]) & 3;
      k += step[h];
    } while (k != site || h != (id == 1 ? 0 : (id == 2 ? 2 : 3)));
  }
};
int main(int argc, char **argv) {
  need(argc == 4);
  ifstream in(argv[1], ios::binary);
  need(bool(in));
  ofstream data, index;
  int mode = stoi(argv[2]);
  if (mode) {
    data.open(string(argv[3]) + ".bin", ios::binary);
    index.open(string(argv[3]) + ".csv");
    need(bool(data) && bool(index));
  }
  U off, t;
  int x, y, h;
  Home a, b;
  need(bool(cin >> off >> t >> x >> y >> h));
  a.read(in, off, t, x, y, h);
  while (cin >> off >> t >> x >> y >> h) {
    b.read(in, off, t, x, y, h);
    need(b.t > a.t);
    Field mask = {};
    Orbit o[3] = {{K, 1}, {C, 2}, {WEST, 4}};
    int flags = 0;
    cout << a.t << ',' << b.t;
    for (int i = 0; i < N; i++)
      need(a.a[i] <= b.a[i]);
    for (auto &z : o) {
      z.trace(a.d, mask);
      U visits = b.a[z.site] - a.a[z.site], writes = 0, toggles = 0;
      Field used = {};
      for (int p : z.walk) {
        int j = p >> 2;
        if (used[j])
          continue;
        used[j] = 1;
        U delta = b.a[j] - a.a[j];
        writes += delta;
        int c = a.d[j];
        for (int threshold : {0, 4}) {
          int dt = (10 + threshold - c) % 10;
          if (delta > dt)
            toggles += 1 + (delta - dt - 1) / 10;
        }
      }
      cout << ',' << z.walk.size() << ',' << z.radius << ',' << writes << ','
           << toggles << ',' << visits;
      if (toggles || visits || z.connected)
        flags |= z.id;
      else {
        auto old = z.walk;
        z.trace(b.d, mask);
        need(old == z.walk);
      }
    }
    cout << ',' << flags << endl;
    if (mode && flags) {
      // Inactive orbits cannot change in this range. Start every active scan
      // exactly at the reconstructed preceding home in both ledgers.
      int k = H, d = 0, cause = 0;
      U home = a.t,rank = 0;
      auto f = a.d;
      for (U u = a.t; u < b.t; u++) {
        need(unsigned(k) < N);
        if (k == H && d == 0){ home = u; ++rank; }
        int c = f[k];
        f[k] = c == 9 ? 0 : c + 1;
        ++a.a[k];
        if (mask[k] &&
            ((c == 0 || c == 4) || (k == K && (d == 0 || mode == 2)) ||
             (k == C && (d == 2 || mode == 2)) || (k == WEST && d == 3)))
          cause |= mask[k];
        d = (d + turn[c]) & 3;
        k += step[d];
        if (cause && k == H && d == 0) {
          auto before = f;
          int v = H, g = 0;
          for (U j = home; j <= u; j++) {
            v -= step[g];
            need(unsigned(v) < N);
            int r = before[v] = (before[v] + 9) % 10;
            g = (g + 4 - turn[r]) & 3;
          }
          need(v == H && g == 0);
          index << home << ',' << u + 1 << ',' << cause;
          if(mode==3) index << ',' << rank-1;
          index << '\n';
          data.write((char *)before.data(), N);
          need(data.tellp() < 1024LL * 1024 * 1024);
          for (auto &z : o)
            if (cause & z.id)
              z.trace(f, mask);
          cause = 0;
        }
      }
      need(k == H && d == 0 && a.a == b.a && f == b.d);
      if(mode==3){ofstream out(string(argv[3])+".ranks");out<<rank<<"\n";need(bool(out));}
      for (auto &z : o) {
        auto old = z.walk;
        z.trace(b.d, mask);
        need(old == z.walk);
      }
    }
    a = b;
  }
  if (mode) {
    index.flush();
    data.flush();
    need(bool(index) && bool(data));
  }
}
