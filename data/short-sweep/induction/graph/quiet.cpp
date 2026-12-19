#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;
constexpr int L = 2048;
int r;
struct State {
  int c, since;
};
State board[2 * L + 3][L + 5];
int xh[L], yh[L], dh[L];
int mx = 0;
uint64_t nodes = 0, leaves = 0;
int dx[] = {0, 1, 0, -1}, dy[] = {1, 0, -1, 0};
bool far(int x, int y, int t, int a) {
  for (int i = a; i < t; i++)
    if (abs(xh[i] - x) > r || abs(yh[i] - y) > r)
      return true;
  return false;
}
// A branch stores exactly the possible next colours at each visited site.
void explore(int x, int y, int d, int t) {
  if (t >= L)
    throw runtime_error("time guard");
  if (t > mx) {
    mx = t;
    cout << t << ' ' << leaves << ' ';
    for (int j = 0; j < t; j++)
      cout << "LR"[dh[j]];
    cout << endl;
  }
  auto &p = board[x + L][y + L / 2];
  auto old = p;
  int m =
      p.c ? p.c
          : 7; // mask of colours 0,1,2. Unread cells initially allow all three.
  // The no-return condition permits only zero after an excursion beyond r.
  if (m != 1 && far(x, y, t, p.since))
    m &= 1;
  if (!m) {
    ++leaves;
    return;
  }
  xh[t] = x;
  yh[t] = y;
  if ((m & 2) && (m & 5))
    ++nodes;
  if (m & 2) {
    int v = (d + 1) % 4;
    p = {4, t};
    dh[t] = 1;
    explore(x + dx[v], y + dy[v], v, t + 1);
  }
  if (m & 5) {
    int v = (d + 3) % 4;
    p = {((m & 1) << 1) | ((m & 4) >> 2), t}; // L: colours 0,2 become 1,0.
    dh[t] = 0;
    explore(x + dx[v], y + dy[v], v, t + 1);
  }
  p = old;
}
int main(int argc, char **argv) {
  if (argc != 2)
    return 2;
  r = atoi(argv[1]);
  if (r < 0 || r > 4)
    return 2;
  explore(0, 0, 0, 0);
  cerr << r << "," << nodes << "," << leaves << "," << mx << endl;
}
