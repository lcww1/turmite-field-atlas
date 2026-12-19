// LRL last-entry tests with restricted rows, columns or support size.
// LRL symbolic half-plane checker. Radius is tracked by crossings of offset
// lines. The consistency check keeps explicit lists of equal or opposite
// potential values.
#include <algorithm>
#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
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
enum Value : uint16_t { blank, one, two, ambiguous, unknown, outside };
struct Paint {
  uint16_t epoch;
  Value value;
};
struct Save {
  int p, line;
  Paint paint;
};
struct Stats {
  Count reads = 0, branches = 0, returns = 0, alarms = 0, conflicts = 0;
  int depth = 0, latest = 0;
};
struct Search {
  Potential potential;
  Save saves[limit];
  Paint tape[width * width];
  int stamps[2 * width + 64]{};
  int r, cut, job, quota = 0;
  Stats counts;
  void init(int radius, int columns, int rows) {
    r = radius;
    for (auto &a : tape)
      a = {0, outside};
    for (int x = 0; x < r; ++x)
      if (columns & (1 << x))
        for (int y = -r; y <= r; ++y)
          if (rows & (1 << (y + r)))
            tape[origin + x + y * width] = {0, unknown};
  }
  bool owns(int level) const { return level >= cut || !(job >> level); }
  void walk(int p, int direction, int t, int level) {
    int start = t, base = potential.used;
    for (;;) {
      int x = p % width - 16, y = p / width - 64;
      if (x < 0) {
        if (owns(level))
          ++counts.returns;
        break;
      }
      if (x >= 60 || y < -60 || y >= 60 || t >= limit) {
        fprintf(stderr, "guard in job %d\n", job);
        exit(2);
      }
      ++counts.reads;
      counts.depth = max(counts.depth, x);
      counts.latest = max(counts.latest, t);
      auto a = tape[p];
      int i = x + 32, j = y + width + 80;
      uint16_t epoch = uint16_t(stamps[i] + stamps[j]);
      bool stale = epoch != a.epoch;
      if (stale && (a.value == one || a.value == two)) {
        if (owns(level))
          ++counts.alarms;
        break;
      }
      // Under a quota, keep the all-zero first choice in this frame.
      // Explicitly recurse into each nonzero colour while there is room.
      if (quota && a.value == unknown && !stale && level < quota) {
        int mark = potential.used;
        counts.branches += 2;
        if (!potential.add(p, 1))
          counts.conflicts += 2;
        else {
          for (int k : {1, 2}) {
            int d = (direction + (k == 1 ? 3 : 1)) & 3;
            int line = ((d & 1) ? j : i) + ((d & 2) ? r : -r);
            ++stamps[line];
            tape[p] = {epoch, k == 1 ? two : blank};
            walk(p + delta[d], d, t + 1, level + 1);
            --stamps[line];
            tape[p] = a;
          }
          potential.restore(mark);
        }
      }
      if (quota && a.value == unknown)
        stale = true;
      bool fork = !stale && (a.value == unknown || a.value == ambiguous);
      if (fork) {
        if (owns(level))
          ++counts.branches;
        bool either = level >= cut;
        bool left = !either && ((job >> level) & 1);
        if (either || !left) {
          int mark = potential.used;
          if (potential.add(p, a.value == unknown)) {
            int d = (direction + 3) & 3;
            int line = ((d & 1) ? j : i) + ((d & 2) ? r : -r);
            ++stamps[line];
            tape[p] = {epoch, two};
            walk(p + delta[d], d, t + 1, level + 1);
            --stamps[line];
            tape[p] = a;
            potential.restore(mark);
          } else if (owns(level + 1))
            ++counts.conflicts;
        }
        if (!either && !left)
          break;
        ++level;
      }
      if (a.value == ambiguous || a.value == outside ||
          (a.value == unknown && stale)) {
        if (!potential.add(p, a.value == ambiguous)) {
          if (owns(level))
            ++counts.conflicts;
          break;
        }
      }
      Value output =
          (a.value == one
               ? two
               : (a.value == two
                      ? blank
                      : ((a.value == unknown && fork) ? ambiguous : one)));
      direction = (direction + (a.value == one ? 3 : 1)) & 3;
      int line = ((direction & 1) ? j : i) + ((direction & 2) ? r : -r);
      ++stamps[line];
      tape[p] = {epoch, output};
      saves[t++] = {p, line, a};
      p += delta[direction];
    }
    while (t > start) {
      auto b = saves[--t];
      --stamps[b.line];
      tape[b.p] = b.paint;
    }
    potential.restore(base);
  }
};
int main(int argc, char **argv) {
  if (argc == 3) {
    auto a = make_unique<Search>();
    int r = atoi(argv[1]);
    a->quota = atoi(argv[2]);
    a->cut = 0;
    a->job = 0;
    if (r < 1 || r > 10 || a->quota < 1)
      return 1;
    a->init(r, -1, -1);
    a->walk(origin, 0, 0, 0);
    auto t = a->counts;
    printf("%d,%d,0,%llu,%llu,%llu,%llu,%llu,%d,%d\n", r, a->quota, t.reads,
           t.branches, t.returns, t.alarms, t.conflicts, t.depth, t.latest);
    return ferror(stdout) ? 3 : 0;
  }
  if (argc != 8)
    return 1;
  int r = atoi(argv[1]), threads = atoi(argv[2]), cut = atoi(argv[3]);
  int first = atoi(argv[4]), end = atoi(argv[5]);
  if (r < 1 || r > 10 || threads < 1 || threads > 32 || cut < 0 || cut > 22 ||
      first < 0 || first >= end || end > (1 << cut))
    return 1;
  vector<thread> group;
  atomic<int> next{first};
  for (int j = 0; j < threads; ++j)
    group.emplace_back([&] {
      auto a = make_unique<Search>();
      a->init(r, atoi(argv[6]), atoi(argv[7]));
      a->cut = cut;
      while (true) {
        int id = next.fetch_add(1);
        if (id >= end)
          break;
        a->job = id;
        a->counts = {};
        a->walk(origin, 0, 0, 0);
        auto s = a->counts;
        printf("%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%d,%d\n", r, cut, id, s.reads,
               s.branches, s.returns, s.alarms, s.conflicts, s.depth, s.latest);
        fflush(stdout);
      }
    });
  for (auto &x : group)
    x.join();
  return ferror(stdout) ? 3 : 0;
}
