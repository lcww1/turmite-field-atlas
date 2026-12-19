// LRL. Compute at physical coordinates with eastward entry at the origin.
#include <algorithm>
#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <thread>
#include <vector>
using namespace std;
using U = unsigned long long;
constexpr int T = 4096, X = T / 2 + 1, Y = T + 17, P = 32;
struct Counts {
    U calls = 0, N = 0, exits = 0, stops = 0, fails = 0;
    int depth = 0, duration = 0;
};
enum State : int { unknown, zero, one, two, either };
struct Node {
    uint16_t time;
    uint16_t ink;
};
// A row records the clock of the last departure plus one and the colour
// after it. "either" is 0 or 1 after the first, ambiguous L turn.
struct Search {
    Node board[X][Y]{};
    int ax[X + 2 * P]{}, ay[Y + 2 * P]{};
    int parent[8192]{};
    int r, cut, idx, budget, weight[7];
    Counts C;
    inline int root(int i) const {
        int bit = 0;
        while (parent[i]) {
            int j = parent[i];
            bit ^= j & 1;
            i = j >> 1;
        }
        return (i << 1) ^ bit;
    }
    // A packed parent link is twice the index, plus the XOR difference.
    // Return -1 on conflict, 0 if unchanged, otherwise the link to undo.
    inline int bind(int x, int y, int bit) {
        if (x >= 60 || y < -60 || y >= 60)
            return 0;
        int p = (x + 1) * 128 + (y + 64), h = 1 - ((x + y) & 1);
        int a = root(p - h), b = root(p - 129 + h);
        if ((a >> 1) == (b >> 1))
            return ((a ^ b ^ bit) & 1) ? -1 : 0;
        parent[a >> 1] = b ^ ((a ^ bit) & 1);
        return a >> 1;
    }
    // Each shared shallow vertex belongs to the job with zero high bits.
    inline bool owner(int dep) { return dep >= cut || !(idx >> dep); }
    void go(int x, int y, int dx, int dy, int n, int dep, int used) {
        if (x < 0) {
            if (owner(dep))
                C.exits++;
            return;
        }
        if (n > T) {
            fprintf(stderr, "guard %d %d\n", idx, dep);
            abort();
        }
        C.depth = max(C.depth, x);
        C.duration = max(C.duration, n - 1);
        C.calls++;
        Node &a = board[x][y + Y / 2];
        Node b = a;
        int *tx = ax + (x + P), *ty = ay + (y + Y / 2 + P), h = r + 1;
        // To leave the radius one must touch one of four offset lines.
        // With time zero this checks every position since entrance.
        bool far = tx[h] > b.time || tx[-h] > b.time || ty[h] > b.time || ty[-h] > b.time;
        if ((b.ink == one || b.ink == two) && far) {
            if (owner(dep))
                C.stops++;
            return;
        }
        int oldx = *tx, oldy = *ty;
        *tx = *ty = n;
        // The pre-entry position (-1,0) restricts the very first read.
        int w = x < r ? weight[x] : 0;
        bool fork = (b.ink == either || (b.ink == unknown && used + w <= budget)) && !far &&
                    (b.ink != unknown || (x < r && abs(y) <= r));
        if (fork) {
            if (owner(dep))
                C.N++;
            bool both = dep >= cut;
            int pc = both ? 0 : ((idx >> dep) & 1);
            if (both || !pc) {
                // R reads 1. At a second contact that proves initial colour 0.
                int use = used + (b.ink == unknown ? w : 0);
                int v = use > budget ? -1 : bind(x, y, b.ink == unknown);
                if (v < 0) {
                    if (owner(dep + 1))
                        C.fails++;
                } else {
                    a = {uint16_t(n), two};
                    go(x + dy, y - dx, dy, -dx, n + 1, dep + 1, use);
                    parent[v] = 0;
                }
            }
            if (both || pc) {
                int use = used + (b.ink == either ? w : 0);
                int v = use > budget ? -1 : (b.ink == unknown ? 0 : bind(x, y, 1));
                if (v < 0) {
                    if (owner(dep + 1))
                        C.fails++;
                } else {
                    a = {uint16_t(n), uint16_t(b.ink == unknown ? either : one)};
                    go(x - dy, y + dx, -dy, dx, n + 1, dep + 1, use);
                    parent[v] = 0;
                }
            }
        } else if (b.ink == one) {
            a = {uint16_t(n), two};
            go(x + dy, y - dx, dy, -dx, n + 1, dep, used);
        } else {
            // A forced first L here reads 0. A forced second L implies
            // initial colour 2, because the head must now read 0.
            int use = used + (b.ink == either ? w : 0);
            int v = use > budget                            ? -1
                    : (b.ink == unknown || b.ink == either) ? bind(x, y, b.ink == either)
                                                            : 0;
            if (v < 0) {
                if (owner(dep))
                    C.fails++;
            } else {
                a = {uint16_t(n), uint16_t(b.ink == two ? zero : one)};
                go(x - dy, y + dx, -dy, dx, n + 1, dep, use);
                parent[v] = 0;
            }
        }
        a = b;
        *tx = oldx;
        *ty = oldy;
    }
};

// Arguments: 7, thread count, split depth, first job, end, quota, seven column weights.
// The old colour penalty for an ambiguous L is deferred until the next visit.
int main(int argc, char **argv) {
    if (argc != 14)
        return 1;
    for (int i = 6; i < 14; i++)
        if (atoi(argv[i]) < 0 || atoi(argv[i]) > 1000)
            return 2;
    // r, worker count, binary split depth, first job (inclusive), end (exclusive)
    const int r = atoi(argv[1]), n = atoi(argv[2]), cut = atoi(argv[3]), start = atoi(argv[4]),
              stop = atoi(argv[5]);
    if (r != 7 || n < 1 || n > 32 || cut < 0 || cut > 22 || start < 0 || stop < start ||
        stop > (1 << cut))
        return 2;
    atomic<int> next{start};
    vector<thread> threads;
    for (int i = 0; i < n; i++)
        threads.emplace_back([&]() {
            auto s = make_unique<Search>();
            s->r = r;
            s->cut = cut;
            for (;;) {
                int k = next++;
                if (k >= stop)
                    break;
                s->idx = k;
                s->C = {};
                s->budget = atoi(argv[6]);
                for (int m = 0; m < 7; m++)
                    s->weight[m] = atoi(argv[7 + m]);
                s->go(0, 0, 1, 0, 1, 0, 0);
                auto a = s->C;
                printf("%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%d,%d\n", r, cut, k, a.calls, a.N,
                       a.exits, a.stops, a.fails, a.depth, a.duration);
                fflush(stdout);
            }
        });
    for (auto &t : threads)
        t.join();
    return ferror(stdout) ? 3 : 0;
}
