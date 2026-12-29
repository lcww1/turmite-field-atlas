// Scan every 43-turn preparation, including failed and preempted launches.
// In the frame of the predicted 42 block U is forward, V is right.
#include "scan.cpp"
#include <cstring>
#include <iostream>
#include <vector>
using namespace std;
constexpr char prep[] = "2225422461255266630633104420333144314402554";
constexpr char P[] = "225522542225422352666306331044203331443143";
constexpr int u[] = {-1, -1, -2, -2, -1, -1, -2, -2,
                     -1, -3, -3, -3, -4, -4, -3};
constexpr int v[] = {0, 1, 1, 2, 2, 3, 3, 4, 4, 2, 1, 3, 3, 4, 4};
constexpr char ready[] = "225522422254322";
static_assert(sizeof(prep) == 44 && sizeof(ready) == 16);
struct Trial {
  int p, h;
  T launch;
  int U() const { return D[h]; }
  int V() const { return D[(h + 1) % 4]; }
  int at(int a, int b) const { return p + a * U() + b * V(); }
  string mark(int delta) const {
    string r;
    for (int i = 0; i < 15; i++) {
      B &b = grid[at(u[i], v[i])];
      assert(int(b) + delta < 256 && int(b) + delta >= 0);
      r += char('0' + (b & 7));
      b += delta;
    }
    return r;
  }
  string forecast() const {
    string z;
    for (int k = 0;; k++) {
      int q = at(k, k);
      assert(max(abs(q / W - R), abs(q % W - R)) < R - 7);
      char s[10] = {};
      for (int j = 0; j < 9; j++)
        s[j] = (grid[q + min(0, 5 - j) * U() + min(5, j) * V()] & 7) + '0';
      auto rr = [](char a) {
        return a == '1' || a == '2' || a == '3' || a == '6';
      };
      auto both = [](char a) { return a == '1' || a == '2'; };
      bool end = rr(s[0]) && both(s[1]) && s[2] == '2' && s[3] == '2' &&
                 s[4] == '2' && both(s[5]) && both(s[6]) && rr(s[7]) &&
                 rr(s[8]);
      bool cont = end && s[5] == '2' && s[6] == '2' && both(s[7]);
      if (!cont)
        return to_string(k + int(end)) + " " + s;
    }
  }
};
