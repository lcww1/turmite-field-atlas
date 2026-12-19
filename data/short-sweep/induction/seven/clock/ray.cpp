// Send the charge along the negative x axis. Outward crossings expire writes.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
using namespace std;
const int W = 128, N = W * W, origin = W * 64 + 64, T = 4096;
int root(int i);
int mask[N], owned[N], parent[N], dx[4] = {1, W, -1, -W}, stamp[W * 2];
int quota, r;
long long calls, loss, stop, branches;
int dur;

int root(int i) {
  int b = 0;
  while (parent[i]) {
    int a = parent[i];
    b ^= a & 1;
    i = a >> 1;
  }
  return i * 2 + b;
}
int constrain(int p, int bit) {
  if (p < origin && p >= origin - 64)
    bit ^= 1;
  int a = p - 1 + ((p ^ (p >> 7)) & 1), b = 2 * p - W - 1 - a;
  int u = root(a), v = root(b);
  if ((u >> 1) == (v >> 1))
    return ((u ^ v ^ bit) & 1) ? -1 : 0;
  parent[u >> 1] = v ^ ((u ^ bit) & 1);
  return u >> 1;
}
void explore(int p, int d, int t, int used) {
  if (t > T || abs(p / W - 64) >= 52 || abs(p % W - 64) >= 52)
    abort();
  calls++;
  dur = max(dur, t);
  int x = p % W, y = p / W;
  int index = stamp[x] + stamp[W + y];
  bool seen = owned[p] != 0;
  bool stale = index > mask[p];
  if (stale && (owned[p] > 1)) {
    stop++;
    return;
  }
  int c = seen ? owned[p] - 1 : 0, old = mask[p];
  bool split = !seen && !stale && abs(x - 64) <= r && abs(y - 64) <= r;
  for (int a = c; a <= (split ? 2 : c); a++) {
    if (!seen && used + (a != 0) > quota)
      continue;
    if (!seen && a)
      branches++;
    int v = seen ? 0 : constrain(p, a != 0);
    if (v < 0) {
      loss++;
      continue;
    }
    int b = (a + 1) % 3;
    int e = (d + (a == 1 ? 3 : 1)) & 3;
    int z = p + dx[e];
    int l = ((e & 1) ? W + y : x) + ((e & 2) ? r : -r);
    owned[p] = b + 1;
    mask[p] = index;
    ++stamp[l];
    explore(z, e, t + 1, used + (!seen && a != 0));
    --stamp[l];
    owned[p] = seen ? c + 1 : 0;
    mask[p] = old;
    parent[v] = 0;
  }
}
int main(int argc, char **argv) {
  if (argc != 3)
    return 1;
  r = atoi(argv[1]);
  quota = atoi(argv[2]);
  if (r < 1 || r > 9 || quota < 0 || quota > 20)
    return 2;
  explore(origin, 0, 0, 0);
  printf("%d,%d,%lld,%lld,%lld,%lld,%d\n", r, quota, calls, branches, loss,
         stop, dur);
}
