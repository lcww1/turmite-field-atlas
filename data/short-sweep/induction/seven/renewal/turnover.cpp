// LRL last crossings at radius 7. Prefix charges exact on definite last
// entrances.
#include <algorithm>
#include <atomic>
#include <charconv>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <thread>
#include <vector>
using namespace std;
using U = unsigned long long;
constexpr int T = 2400, W = 128, O = 64 * W + 10;
constexpr int Delta[4] = {1, W, -1, -W};
struct Meter {
  U calls = 0, choices = 0, out = 0, bad = 0, clash = 0, cut = 0;
  int x = 0, t = 0, K = 0;
};
struct State {
  int time = 0, ink = 0, epoch = 0;
};
struct Slot {
  // Arrival clock, earlier closed bill, peak before the next active
  // crossing, and first-read bill if this is the current final gap.
  int start, paid, high, seen;
};
struct Search {
  State site[W * W];
  Slot path[64]{};
  int stamp[W * 2]{}, parent[W * W]{};
  int num, den, job, split;
  Meter M;
  bool owner(int n) const { return n >= split || !(job >> n); }
  // XOR along the forest gives twice the root index plus a parity bit.
  int root(int v) {
    int b = 0;
    while (parent[v]) {
      int a = parent[v];
      b ^= a & 1;
      v = a / 2;
    }
    return v * 2 + b;
  }
  int bind(int p, int c) {
    int a = p - 1 + ((p ^ (p >> 7)) & 1), b = 2 * p - W - 1 - a;
    int u = root(a), v = root(b);
    if ((u >> 1) == (v >> 1)) return ((u ^ v ^ (c != 0)) & 1) ? -1 : 0;
    parent[u >> 1] = v ^ ((u ^ (c != 0)) & 1);
    return u >> 1;
  }
  void run(int p, int d, int t, int count) {
    int x = p % W - 10, y = p / W - 64;
    if (x < 0) {
      if (owner(count)) M.out++;
      return;
    }
    if (t > T || x > 49 || abs(y) > 50) {
      fprintf(stderr, "guard %d %d %d %d\n", job, x, y, t);
      abort();
    }
    if (owner(count)) M.calls++;
    M.x = max(x, M.x);
    M.t = max(t, M.t);
    M.K = max(M.K, count);
    State prev = site[p];
    const int ix = x + 10, iy = y + 64 + W, v = stamp[ix] + stamp[iy];
    bool fresh = !prev.time, far = prev.epoch != v && !fresh;
    if (far && prev.ink) {
      if (owner(count)) M.bad++;
      return;
    }
    // A coordinate line at distance eight has been crossed exactly
    // when its stamp increased since the preceding departure.
    // For an unseen site also include the pre-entry point (-1,0).
    bool branch = fresh && x < 7 && abs(y) <= 7 && !v;
    if (branch && owner(count)) M.choices += 2;
    for (int c = prev.ink; c <= (branch ? 2 : prev.ink); c++) {
      if (fresh && c && count < split &&
          ((job >> count) & 1) != ((c - 1) ^ ((x ^ t ^ (t >> 2)) & 1)))
        continue;
      int a = fresh ? bind(p, c) : 0, k = count + (fresh && c);
      if (a < 0) {
        if (owner(k)) M.clash++;
        continue;
      }
      int last = -1;
      if (c)
        for (int i = x; i >= 0; i--) {
          if (prev.time && path[i].start <= prev.time - 1) break;
          path[i].seen++;
          last = i;
        }
      // Try every possible current final gap. A failed partial bill
      // alone does not disqualify a longer chain of final entrances.
      int least = -1;
      for (int i = 0; i <= x; i++) {
        if (i >= 2 && path[i - 2].high < 7 && path[i - 1].high < 6) break;
#ifdef AUDIT_LIMIT
        // Abort on a possible long chain, before this partial bill.
        // In audit mode keep checking even after a shorter candidate succeeds.
        if (i >= AUDIT_LIMIT) abort();
#endif
        if (den * (path[i].paid + path[i].seen) <= num * (i + 1)) {
          if (least < 0) least = i;
#ifndef AUDIT_LIMIT
          break;
#endif
        }
        if (i < x && den * path[i + 1].paid > num * (i + 1)) break;
      }
      if (least < 0) {
        if (owner(k)) M.cut++;
      } else {
        int e = (d + (c == 1 ? 3 : 1)) & 3;
        int h = (e & 1) ? iy : ix;
        int l = h + ((e & 2) ? 7 : -7);
        int z = p + Delta[e];
        ++stamp[l];
        site[p] = {t + 1, (c + 1) % 3, v};
        if (e == 0) {
          auto next = path[x + 1];
          path[x + 1] = {t + 1, path[x].paid + path[x].seen, 0, 0};
          run(z, e, t + 1, k);
          path[x + 1] = next;
        } else if (e == 2 && x) {
          // This retreat invalidates the last tentative entrance at x.
          // Merge its peak into the still-open interval below it.
          int old = path[x - 1].high;
          path[x - 1].high = max(old, path[x].high + 1);
          run(z, e, t + 1, k);
          path[x - 1].high = old;
        } else
          run(z, e, t + 1, k);
        --stamp[l];
        site[p] = prev;
      }
      if (last >= 0)
        for (int j = last; j <= x; j++) path[j].seen--;
      parent[a] = 0;
    }
  }
};
int main(int argc, char** argv) {
  if (argc != 7) return 1;
  int args[6];
  for (int j = 0; j < 6; j++) {
    const char *a = argv[j + 1], *b = a + strlen(a);
    auto r = from_chars(a, b, args[j]);
    if (r.ec != errc{} || r.ptr != b || args[j] < 0) return 2;
  }
  const int num = args[0], den = args[1], nth = args[2], split = args[3],
            first = args[4], end = args[5];
  if (num > 10000 || den < 1 || den > 10000 || nth < 1 || nth > 256 ||
      split > 25 || first >= end || end > (1 << split))
    return 2;
  vector<thread> ts;
  atomic<int> start{first};
  for (int i = 0; i < nth; i++)
    ts.emplace_back([&] {
      auto a = make_unique<Search>();
      a->num = num;
      a->den = den;
      a->split = split;
      while (true) {
        int j = start++;
        if (j >= end) break;
        a->job = j;
        a->M = {};
        a->run(O, 0, 0, 0);
        auto m = a->M;
        printf("%d,%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%llu,%d,%d,%d\n", num, den,
               split, j, m.calls, m.choices, m.out, m.bad, m.clash, m.cut, m.x,
               m.t, m.K);
        fflush(stdout);
      }
    });
  for (auto& t : ts) t.join();
}
