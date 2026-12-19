#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
#include <tuple>
#include <utility>
#include <vector>
using namespace std;
using I = uint64_t;
constexpr int RMAX = 5;
constexpr int MS = RMAX + 1;
// The new top row is zero. Store the lower r rows in base n, then the head x.
struct Grid {
  int x, y;
  int c[MS][MS];
};
int r, n;
string word;
I power[MS * MS + 1], N, M;
int dx[4] = {0, 1, 0, -1}, dy[4] = {1, 0, -1, 0};

Grid init(I index) {
  Grid g{};
  g.x = index % (r + 1);
  g.y = r;
  index /= r + 1;
  for (int y = 0; y < r; y++)
    for (int x = 0; x <= r; x++) {
      g.c[x][y] = index % n;
      index /= n;
    }
  return g;
}
struct Record {
  int x = 0, y = 0, d = 0;
  int t = 0;
  long long shifts = 0, erase = 0;
  vector<pair<int, int>> positions;
  vector<tuple<int, int, int>> losses;
  void step(int d) {
    if (t >= 100000000)
      throw runtime_error("cycle length guard");
    positions.emplace_back(x, y);
    x += dx[d];
    y += dy[d];
    t++;
    this->d = d;
  }
  void drop(int i, int j) {
    losses.emplace_back(x + i, y + j, t);
    erase++;
  }
};
template <bool trace> I transit(I index, Record *p = nullptr) {
  // Starting north at (x,r), carry the box in these coordinates to the next
  // shift.
  Grid g = init(index);
  int d = 0;
  int t = 0;
  const int orig = trace ? p->d : 0;
  for (;;) {
    if (++t > 1000000)
      throw runtime_error("flight limit");
    int &a = g.c[g.x][g.y];
    d = (d + (word[a] == 'L' ? 3 : 1)) % 4;
    if (++a == n)
      a = 0;
    g.x += dx[d];
    g.y += dy[d];
    if (trace)
      p->step((orig + d) % 4);
    if (g.x >= 0 && g.y >= 0 && g.x <= r && g.y <= r)
      continue;
    break;
  }
  // Orient so the new heading is north, with the incoming row at y=r.
  I acc = 0;
  int cursor = 0;
  int w = (d + 1) % 4; // Right in the new frame.
  // Old row zero in the new frame is dropped. The other rows shift down by one.
  for (int y = 0; y <= r; y++) {
    if (g.x * dx[w] + g.y * dy[w] == (w < 2 ? y : y - r))
      cursor = y;
    for (int x = 0; x <= r; x++) {
      int i = dx[w] * x + dx[d] * y + (dx[w] + dx[d] < 0 ? r : 0);
      int j = dy[w] * x + dy[d] * y + (dy[w] + dy[d] < 0 ? r : 0);
      if (y)
        acc += power[(y - 1) * (r + 1) + x] * g.c[i][j];
      else if (trace && g.c[i][j]) {
        int rx = i - g.x, ry = j - g.y;
        p->drop(rx * dx[(orig + 1) % 4] + ry * dx[orig],
                rx * dy[(orig + 1) % 4] + ry * dy[orig]);
      }
    }
  }
  if (trace)
    p->shifts++;
  return acc * (r + 1) + cursor;
}
struct Results {
  I cycles = 0, turning = 0, zero = 0, blocked = 0, valid = 0, vertices = 0,
    drift = 0;
  I max_cycle = 0, max_period = 0, max_erase = 0;
};
struct Bits {
  vector<uint64_t> b;
  Bits(I n) : b((n + 63) / 64, 0) {}
  bool get(I i) { return (b[i / 64] >> (i % 64)) & 1; }
  void set(I i) { b[i / 64] |= I(1) << (i % 64); }
};
bool future(Record &p) {
  for (auto [x, y, t] : p.losses) {
    for (int j = 0; j < p.t; j++) {
      auto [a, b] = p.positions[j];
      long long q = p.x ? (x - a) / p.x : (y - b) / p.y;
      if (q < 0 || q * p.t + j < t)
        continue;
      // Same physical position on a later translated block.
      if (x == a + q * p.x && y == b + q * p.y)
        return true;
    }
  }
  return false;
}
int main(int argc, char **argv) {
  if (argc < 3)
    return 2;
  word = argv[1];
  n = word.size();
  r = atoi(argv[2]);
  if (r < 1 || r > RMAX || n < 2 ||
      word.find_first_not_of("LR") != string::npos ||
      word.find("L") == string::npos || word.find("R") == string::npos)
    return 2;
  power[0] = 1;
  for (int i = 1; i <= r * (r + 1); i++) {
    if (power[i - 1] > UINT64_MAX / n)
      return 2;
    power[i] = power[i - 1] * n;
  }
  M = power[r * (r + 1)];
  if (M > UINT64_MAX / (r + 1) / 2)
    return 2;
  N = M * (r + 1);

  Results R;
  Bits done(N);
  vector<I> stack;
  for (I i = 0; i < N; i++) {
    if (done.get(i))
      continue;
    stack.clear();
    I a = i;
    while (!done.get(a)) {
      done.set(a);
      stack.push_back(a);
      a = transit<false>(a);
      if (a >= N)
        throw runtime_error("index out of bounds");
    }
    // Only a return to this fresh path can discover a new cycle.
    auto j = find(stack.begin(), stack.end(), a);
    if (j == stack.end())
      continue;
    I length = stack.end() - j;
    auto start = *min_element(j, stack.end());
    Record p;
    a = start;
    do {
      a = transit<true>(a, &p);
    } while (a != start);
    R.cycles++;
    R.vertices += length;
    R.max_cycle = max(R.max_cycle, length);
    R.max_period = max(R.max_period, I(p.t));
    R.max_erase = max(R.max_erase, I(p.erase));
    char type = '?';
    if (p.d) {
      R.turning++;
      type = 'T';
    } else if (!p.x && !p.y) {
      R.zero++;
      type = 'Z';
    } else {
      R.drift++;
      if (future(p)) {
        R.blocked++;
        type = 'B';
      } else {
        R.valid++;
        type = 'H';
      }
    }
    if (argc > 3 && type != 'T' && type != 'Z')
      cerr << word << " " << r << " " << start << " " << length << " " << p.t
           << " " << p.x << " " << p.y << " " << type << "\n";
  }
  cout << word << "," << r << "," << N << "," << R.cycles << "," << R.vertices
       << "," << R.turning << "," << R.zero << "," << R.blocked << ","
       << R.valid << "," << R.max_cycle << "," << R.max_period << ","
       << R.max_erase << "\n";
}
