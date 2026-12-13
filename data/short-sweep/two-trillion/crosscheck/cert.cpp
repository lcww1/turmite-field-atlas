// Same finite checker as the square study, applied to a fresh literal blank start.
#include "plane.hpp"
#include "expansion.hpp"
static const string word = "LRLLLLLLLLRL";
int main(int argc, char **argv) {
    try {
        int h = argc > 1 ? stoi(argv[1]) : 44;
        require(h >= 39 && h <= 100, "allowed north reference 39 to 100");
        int top[] = {-1, 0, 1, -2}, east[] = {-2, 1, 0, -1}, west[] = {0, 1, -2, -1};
        int lens = argc > 2 ? stoi(argv[2]) : 2;
        int lower = argc > 3 ? stoi(argv[3]) : 5 - h;
        auto cuts = Expansion{lens, top[h % 4], lower, east[h % 4], west[h % 4]};
        if (argc > 4 && string(argv[4]) == "central")
            cuts = Expansion{lens, 0, 0, 0, 0};
        require(lens == 1 || lens == 2, "lap count");
        Plane g(word, 256);
        while (g.tp < h && g.t < 18000000)
            g.to(g.t + 1);
        require(g.tp == h, "reference");
        g.report(cout);
        Head start{g.t, g.x, g.y, g.h, g.a, {g.lo, g.hi, g.bt, g.tp}};
        Band old(start.box.pad(lens), 4 + lens);
        old.each([&](int i, int j) { old.ref(i, j) = g.at(i, j); });
        while (g.tp < h + lens && g.t < 18000000)
            g.to(g.t + 1);
        require(g.tp == h + lens, "terminal");
        auto result = certify(word, start, std::move(old), cuts, g.t - start.t,
                              argc > 4 && string(argv[4]) == "visit" ? 2 : 0);
        if (h == 44 && argc == 2)
            require(start.t == 17582860 && start.area == 7725 && start.x == -40 && start.y == 44 &&
                        start.d == 0 && start.box.l == -45 && start.box.r == 44 &&
                        start.box.b == -44 && start.box.u == 44 && result.base == 2828 &&
                        result.gain == 720 && result.extra == 128 && result.more == 32 &&
                        result.comparisons == 1604,
                    "reference statistics");
        return 0;
    } catch (exception &e) {
        cerr << "REJECT " << e.what() << "\n";
        return 1;
    }
}
