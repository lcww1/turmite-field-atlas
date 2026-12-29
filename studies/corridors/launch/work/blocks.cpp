// Enumerate every start of the 42-turn word, in all four headings.
#include "scan.cpp"
#include <cstring>
constexpr char target[] = "225522542225422352666306331044203331443143";
static_assert(sizeof(target) == 43);
int main(int argc, char **argv) {
  int j = atoi(argv[1]);
  assert(j % 2 == 0 && j >= 0 && j <= 98);
  start(j);
  uint64_t want = 0;
  constexpr uint64_t mask = (1ULL << 42) - 1;
  for (int k = 0; k < 42; k++)
    want = (want << 1) + (rule[target[k] - '0'] == 'R');
  struct Op {
    int step;
    B next, nh;
    bool right;
  };
  Op lut[4][7];
  for (int i = 0; i < 4; i++)
    for (int c = 0; c < 7; c++) {
      bool r = rule[c] == 'R';
      int h = (i + (r ? 1 : 3)) % 4;
      lut[i][c] = {D[h], B((c + 1) % 7), B(h), r};
    }
  int p = R + W * R + anchors[j].x + W * anchors[j].y, h = anchors[j].h;
  uint64_t sig = 0;
  B hist[64];
  char buf[43];
  buf[42] = 0;
  T t = anchors[j].t;
  for (int k = 1; k <= 3; k++) {
    T stop =
        k == 3 ? min(100000000000LL, anchors[j + 2].t + 41) : anchors[j + k].t;
    for (; t < stop; t++) {
      const B c = grid[p];
      auto a = lut[h][c];
      hist[t & 63] = c;
      p += a.step;
      grid[p - a.step] = a.next;
      h = a.nh;
      sig = (sig << 1) + a.right;
      if ((sig & mask) == want && t >= anchors[j].t + 41) {
        int sx = p % W - R, sy = p / W - R;
        int X[] = {1, 1, -1, -1}, Y[] = {1, -1, -1, 1};
        for (int i = 0; i < 42; i++)
          buf[i] = '0' + hist[(t - 41 + i) & 63];
        printf("%lld %d %d %d %s\n", t - 41, sx - X[h], sy - Y[h], h, buf);
      }
    }
    if (k <= 2)
      assert(p == R + R * W + anchors[j + k].x + W * anchors[j + k].y &&
             h == anchors[j + k].h);
  }
}
