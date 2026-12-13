// Standalone blank witness for the early LRRRLR base. No saved grid is needed.
// C++17, one signed direction offset on a checked, finite allocation.
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <algorithm>
#include <stdexcept>
using namespace std;
using Time = long long;
constexpr Time T = 120843081688LL;
constexpr int SIDE = 18432, half = SIDE / 2;
static void check(bool ok) {
    if (!ok)
        throw runtime_error("blank witness mismatch");
}
int main() {
    auto cells = static_cast<unsigned char *>(calloc(SIDE * SIDE, 1));
    check(cells != nullptr);
    int delta[] = {SIDE, 1, -SIDE, -1}, turn[] = {3, 1, 1, 1, 3, 1};
    int pos = half * SIDE + half, dir = 0;
    Time last = 0, returns = 0, departed = 0;
    auto save = [&](Time t, FILE *f) {
        const int x = pos % SIDE - half, y = pos / SIDE - half;
        const int v = cells[pos], c = v & 7;
        fprintf(f, "%lld,%d,%d,%d,%d,%lld,%d\n", t, x, y, dir, c, departed + (!v), !v);
    };
    auto advance = [&]() {
        int c = cells[pos] & 7;
        departed += (!cells[pos]);
        cells[pos] = 8 | ((c + 1) % 6);
        dir = (dir + turn[c]) & 3;
        pos += delta[dir];
        // Crossing any physical allocation boundary must trip a guard on
        // the last in-bounds row or column, before a wrap or an invalid read.
        if (pos < SIDE || pos >= SIDE * (SIDE - 1) || pos % SIDE == 0 || pos % SIDE == SIDE - 1)
            throw runtime_error("boundary");
    };
    FILE *f = fopen("preceding.csv", "w");
    check(f != nullptr);
    fprintf(f, "t,x,y,d,read,area,fresh\n");
    for (Time t = 0; t < T; ++t) {
        if (t >= T - 273580)
            save(t, f);
        advance();
        if (pos == half * SIDE + half) {
            ++returns;
            last = t + 1;
        }
        if ((t + 1) % 20000000000LL == 0)
            save(t + 1, stderr);
    }
    save(T, f);
    check(fclose(f) == 0);
    save(T, stderr);
    fprintf(stderr, "Positive-time origin visits %lld, last %lld\n", returns, last);
    check(last == 120117065932LL);
    cells[pos] |= 8;
    int l = 0, r = 0, b = 0, u = 0;
    Time found = 0;
    for (int k = 0; k < SIDE * SIDE; ++k)
        if (cells[k]) {
            ++found;
            int x = k % SIDE - half, y = k / SIDE - half;
            l = min(l, x);
            r = max(r, x);
            b = min(b, y);
            u = max(u, y);
        }
    check(found == 289784779LL && pos % SIDE - half == 4696 && pos / SIDE - half == 8516 &&
          dir == 0);
    check(l == -8560 && r == 8580 && b == -8515 && u == 8516);
    constexpr int thickness = 160;
    f = fopen("early-18749.rim", "wb");
    check(f != nullptr);
    for (int j = b; j <= u; ++j)
        for (int i = l; i <= r; ++i)
            if (min(min(i - l, r - i), min(j - b, u - j)) < thickness) {
                int value = cells[(j + half) * SIDE + i + half];
                check(fputc(value ? value - 7 : 0, f) != EOF);
            }
    check(fclose(f) == 0);
    free(cells);
}
