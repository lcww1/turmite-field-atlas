// Alternative simulator for the two square phases. Skip maximal strings of left turns.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;
using N = int64_t;
constexpr int radius = 280, width = 2 * radius + 1, origin = (width * width) / 2;
static N board[width * width];
static const int offsets[] = {width, 1, -width, -1};
static void demand(bool ok, const string &reason) {
    if (!ok)
        throw runtime_error(reason);
}
int main(int argc, char **argv) {
    if (argc != 6)
        return 1;
    int n = stoi(argv[1]), p = stoi(argv[2]), north = stoi(argv[3]);
    N budget = stoll(argv[4]);
    string base(argv[5]);
    demand(n >= 8 && n < 100000 && (p == 1 || p == 2) && north > 8 && north < radius - 8 &&
               budget > 0 && budget < 1000000000000LL,
           "arguments");
    int x = origin, d = 0;
    N t = 0, rights = 0;
    int status = 0;
    N checkpoint = 1000000000;
    auto report = [&]() {
        int l = x % width - radius, r = l, b = x / width - radius, u = b;
        N area = (board[x] == 0), sum = 0;
        for (int i = 0; i < width * width; ++i)
            if (board[i]) {
                int dx = i % width - radius, dy = i / width - radius;
                l = min(l, dx);
                r = max(r, dx);
                b = min(b, dy);
                u = max(u, dy);
                ++area;
                sum += board[i];
            }
        demand(t == sum, "checkpoint sum");
        cerr << n << ',' << p << ',' << rights << ',' << t << ',' << area << ',' << l << ',' << r
             << ',' << b << ',' << u << ',' << x % width - radius << ',' << x / width - radius
             << ',' << d << endl;
    };

    while (x < origin + (north - 2) * width - radius) {
        if (x % width < 5 || x % width >= width - 5 || x / width < 5) {
            status = 2;
            break;
        }
        if (rights >= budget) {
            status = 1;
            break;
        }
        int ahead = offsets[d], left = offsets[(d + 3) & 3];
        int z[4] = {x, x + left, x + left - ahead, x - ahead};
        int first = 4 * n;
        for (int j = 0; j < 4; j++) {
            int c = board[z[j]] % n, wait = c <= p           ? p - c
                                            : c <= n - 3 + p ? n - 3 + p - c
                                                             : n + p - c;
            first = min(first, 4 * wait + j);
        }
        for (int j = 0; j < 4; j++)
            board[z[j]] += first / 4 + int(j <= (first & 3));
        t += first + 1;
        rights++;
        d = (d + 1 - (first & 3)) & 3;
        x = z[first & 3] + offsets[d];
        if (rights == checkpoint) {
            report();
            checkpoint += 1000000000;
        }
    }
    while (!status && x / width - radius < north) {
        if (x % width < 1 || x % width >= width - 1 || x / width < 1) {
            status = 2;
            break;
        }
        int v = board[x]++ % n;
        bool right = (v == p || v == n - 3 + p);
        d = (d + (right ? 1 : 3)) & 3;
        x += offsets[d];
        t++;
        rights += right;
        if (rights >= budget) {
            status = 1;
            break;
        }
    }
    int l = x % width - radius, r = l, b = x / width - radius, u = b;
    N marks = (board[x] == 0), sum = 0;
    ofstream out;
    if (base != "-" && !status)
        out.open(base + ".start.csv");
    for (int i = 0; i < width * width; i++)
        if (auto v = board[i]) {
            int dx = i % width - radius, dy = i / width - radius;
            l = min(l, dx);
            r = max(r, dx);
            b = min(b, dy);
            u = max(u, dy);
            marks++;
            sum += v;
            if (out.is_open())
                out << dx << ',' << dy << ',' << v << '\n';
        }
    demand(sum == t && (status || (u == north && d == 0 && board[x] == 0)), "final");
    cout << n << ',' << p << ',' << status << ',' << t << ',' << marks << ',' << x % width - radius
         << ',' << x / width - radius << ',' << d << ',' << l << ',' << r << ',' << b << ',' << u
         << ',' << rights << '\n';
}
