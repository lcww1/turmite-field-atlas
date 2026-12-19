// Independent LRL turnover census with a profile for each possible final level.
// Compile as C++17. Arguments are a, b, split, first, end, workers.
#include <algorithm>
#include <atomic>
#include <charconv>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <thread>
#include <vector>
using namespace std;
using Count = unsigned long long;
constexpr int width = 128, origin = 64 * width + 16, limit = 4096;
constexpr int delta[] = {1, width, -1, -width};

struct Group {
  int label, rank, next;
};
struct Join {
  int a, b, flip;
};
// Opposite checkerboard faces form a graph whose edges are sites. On
// first contact bind the endpoints' xor to the occupancy bit at entry.
// Upper label bits identify a component, bit 0 is its relative potential.
// Each merge relabels the smaller circular list. Undo in reverse order.
struct Potential {
  Group g[width * width];
  Join undo[limit + 1];
  int used = 0;
  Potential() {
    for (int i = 0; i < width * width; ++i)
      g[i] = {2 * i, 1, i};
  }
  void toggle(int start, int flip) {
    int v = start;
    do {
      g[v].label ^= flip;
      v = g[v].next;
    } while (v != start);
  }
  bool add(int p, int bit) {
    int a = p - (((p ^ (p >> 7)) & 1) == 0);
    int b = 2 * p - width - 1 - a;
    int u = g[a].label, v = g[b].label;
    int flip = u ^ v ^ bit;
    if (flip < 2)
      return !flip;
    int x = u >> 1, y = v >> 1;
    if (g[x].rank > g[y].rank)
      swap(x, y);
    undo[used++] = {x, y, flip};
    toggle(x, flip);
    g[y].rank += g[x].rank;
    swap(g[x].next, g[y].next);
    return true;
  }
  void restore(int start) {
    while (used > start) {
      auto [x, y, flip] = undo[--used];
      swap(g[x].next, g[y].next);
      g[y].rank -= g[x].rank;
      toggle(x, flip);
    }
  }
};
struct Sample {
  uint16_t step;
  int colour;
};
// frame[t][k] assumes the suffix starting at clock t never dips below
// k, and will reach k. Keep the residual prefix allowance in units of
// 1/b, the entry clock, the current high, and the preceding gap's high.
// A negative allowance stays negative until a new entry replaces it.
struct Profile {
  int left, since, peak, preceding;
};
struct Counts {
  Count queries = 0, branches = 0, exits = 0, stale = 0, conflicts = 0,
        budget = 0;
  int depth = 0, clock = 0, old = 0;
};
struct Search {
  Sample tape[width * width];
  Profile frame[limit + 2][64];
  Potential parity;
  Counts stat;
  int job, cut;
  // A prefix shorter than the split depth belongs to the job whose
  // unused high bits are zero. Every job records its actual maxima.
  bool own(int n) const { return n >= cut || !(job >> n); }
  int a, b, stamps[2 * width + 64]{};
  Search() {
    for (auto &s : tape)
      s = {0, -1};
  }
  void run(int p, int d, int t, int old) {
    int x = p % width - 16, y = p / width - 64;
    if (x < 0) {
      if (own(old))
        stat.exits++;
      return;
    }
    if (t >= limit || x >= 60 || abs(y) >= 60)
      abort();
    if (own(old))
      stat.queries++;
    stat.depth = max(stat.depth, x);
    stat.clock = max(stat.clock, t);
    stat.old = max(stat.old, old);
    const auto s = tape[p];
    int i = x + 32, j = y + width + 80;
    // A unit path escaping the closed radius-seven square must pass
    // an offset-eight line. Store departure clocks plus one. For an
    // unqueried site, x < 7 and |y| <= 7 also test the initial (-1,0).
    bool far = max({stamps[i - 8], stamps[i + 8], stamps[j - 8],
                    stamps[j + 8]}) > s.step;
    if (far && s.colour > 0) {
      if (own(old))
        stat.stale++;
      return;
    }
    bool fresh = !s.step;
    int hi = fresh && !far && x < 7 && abs(y) <= 7 ? 2 : max(s.colour, 0);
    int lo = max(s.colour, 0);
    if (own(old))
      stat.branches += hi - lo;
    int base = parity.used;
    for (int c = lo; c <= hi; c++) {
      int idx = old + (fresh && c);
      if (fresh && c && old < cut &&
          c - 1 != (((job >> old) ^ x ^ t ^ (t >> 2)) & 1))
        continue;
      if (fresh && !parity.add(p, c > 0)) {
        if (own(idx))
          stat.conflicts++;
        continue;
      }
      // Test all possible suffix minima. A read is the first after
      // entry k iff the last departure clock plus one is <= q.since.
      bool ok = false;
      for (int k = 0; k <= x; k++) {
        Profile q = frame[t][k];
        q.peak = max(q.peak, x - k);
#ifdef AUDIT_LIMIT
        // This profile would have passed all tests for earlier gaps.
        // Check before charging the current site, even if it would fail.
        if (k >= AUDIT_LIMIT && q.left >= 0)
          abort();
#endif
        if (c && q.since >= s.step)
          q.left -= b;
        if (q.left >= 0)
          ok = true;
        frame[t + 1][k] = q;
      }
      if (!ok) {
        if (own(idx))
          stat.budget++;
        parity.restore(base);
        continue;
      }
      int dd = (d + (c == 1 ? 3 : 1)) & 3;
      // An east step opens a possible last crossing. For this candidate
      // the previous interval is complete. Test both the prefix and the
      // consecutive-high rule before granting one more allowance.
      // A west step implicitly drops the top profile. Child rows change
      // independently, so there is no profile rollback.
      if (dd == 0) {
        auto q = frame[t + 1][x];
        int v = q.left < 0 || (q.preceding < 7 && q.peak < 6) ? -1 : q.left + a;
        frame[t + 1][x + 1] = {v, t + 1, 0, q.peak};
      }

      int saveX = stamps[i], saveY = stamps[j];
      stamps[i] = stamps[j] = t + 1;
      tape[p] = {uint16_t(t + 1), (c + 1) % 3};
      run(p + delta[dd], dd, t + 1, old + (fresh && c));
      tape[p] = s;
      stamps[i] = saveX;
      stamps[j] = saveY;
      parity.restore(base);
    }
  }
};
int main(int argc, char **argv) {
  if (argc != 7)
    return 1;
  int values[6];
  for (int j = 0; j < 6; ++j) {
    const auto begin = argv[j + 1];
    const auto end = begin + strlen(begin);
    auto parsed = from_chars(begin, end, values[j]);
    if (parsed.ec != errc{} || parsed.ptr != end)
      return 2;
  }
  const int a = values[0], b = values[1], split = values[2], first = values[3],
            end = values[4], n = values[5];
  if (a < 0 || b < 1 || a > 100000 || b > 100000 || split < 0 || split > 22 ||
      n < 1 || n > 32 || first < 0 || first >= end || end > (1 << split))
    return 2;
  atomic<int> k{first};
  vector<thread> group;
  for (int i = 0; i < n; i++)
    group.emplace_back([&]() {
      auto s = make_unique<Search>();
      s->a = a;
      s->b = b;
      s->cut = split;
      for (;;) {
        int id = k++;
        if (id >= end)
          break;
        s->job = id;
        s->stat = {};
        s->frame[0][0] = {a, 0, 0, 7};
        s->run(origin, 0, 0, 0);
        auto q = s->stat;
        printf("%d,%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%llu,%d,%d,%d\n", a, b,
               split, id, q.queries, q.branches, q.exits, q.stale, q.conflicts,
               q.budget, q.depth, q.clock, q.old);
        fflush(stdout);
      }
    });
  for (auto &t : group)
    t.join();
  return ferror(stdout) ? 3 : 0;
}
