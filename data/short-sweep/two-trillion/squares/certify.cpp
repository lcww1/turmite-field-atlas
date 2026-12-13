#include "band.hpp"

struct Expansion {
    int scale, top, bottom, east, west;
    int horizontal(int y) const { return y > max(east, west) + 2 * scale - 1 ? top : bottom; }
    int vertical(int x) const { return x > max(top, bottom) + 2 * scale - 1 ? east : west; }
    int signX(int i, int j) const { return sign(i, horizontal(j)); }
    int signY(int i, int j) const { return sign(j, vertical(i)); }
    int sign(int x, int cut) const { return x < cut ? -1 : (x >= cut + 2 * scale ? 1 : 0); }
    int axis(int i, int j) const {
        int a = signX(i, j), b = signY(i, j);
        if (!a && !b)
            throw runtime_error("central tile read");
        return !a ? 1 : (!b ? 2 : 0);
    }
    template <typename F> void each(int i, int j, F f) const {
        int a = signX(i, j), b = signY(i, j);
        for (int u : {-1, 1})
            if (!a || u == a)
                for (int v : {-1, 1})
                    if (!b || v == b)
                        f(i + u * scale, j + v * scale);
    }
};

struct Stats {
    Step base, extra, gain, more;
    int passages[4];
    Step used, inside, comparisons, outside;
};
Stats certify(string word, Head start, Band old, Expansion ex, Step duration, int challenge = 0) {
    int s = ex.scale;
    const Box &box = start.box;
    const Box C = box.pad(s);
    int layers = C.u - old.inner.u;
    require(s > 0 && min(ex.top, ex.bottom) >= old.inner.l &&
                min(ex.east, ex.west) >= old.inner.b &&
                max(ex.top, ex.bottom) + 2 * s <= old.inner.r + 1 &&
                max(ex.east, ex.west) + 2 * s <= old.inner.u + 1,
            "cuts outside central hole");
    require(ex.axis(start.x, start.y) == 0, "entrance outside corner");
    Walk trial(word, start, layers - s, s);
    auto &p = trial.p;
    auto &field = trial.field;
    require(old.outer.l == C.l && old.outer.r == C.r && old.outer.b == C.b && old.outer.u == C.u,
            "old box");
    old.each([&](int i, int j) {
        auto v = old.at(i, j);
        if (v > word.size() || (box.depth(i, j) < 0 && v))
            throw runtime_error("bad rim");
    });
    field.cells = old.cells;
    if (challenge == 1) {
        int x = start.x, y = start.y;
        field.ref(x, y) = 2;
    }
    vector<Cell> marked(field.cells.size(), 0);
    vector<pair<int, int>> queue;
    auto mark = [&](int i, int j) {
        auto z = field.key(i, j);
        if (!marked[z]) {
            marked[z] = 1;
            queue.emplace_back(i, j);
        }
    };
    Stats summary{};
    summary.base = duration;
    int axis = 0, sx = 0, sy = 0, dir = 0;
    mark(p.x, p.y);
    for (Step k = 0; k < duration; ++k) {
        int code = ex.axis(p.x, p.y);
        if (code != axis) {
            require(!axis && code, "crossing interior region changed");
            dir = p.d;
            sx = p.x;
            sy = p.y;
            axis = code;
            int cx = ex.horizontal(sy), cy = ex.vertical(sx);
            require(
                (code == 1 && ((dir == 1 && sx == cx) || (dir == 3 && sx == cx + 2 * s - 1))) ||
                    (code == 2 && ((dir == 0 && sy == cy) || (dir == 2 && sy == cy + 2 * s - 1))),
                "unequal crossing start");
        }
        Step area = p.area;
        int grows = trial.go();
        mark(p.x, p.y);
        int exit = ex.axis(p.x, p.y);
        if (grows >= 0)
            require(!code && !exit, "extent in strip");
        if (code) {
            ++summary.extra;
            // Charge a discovery on the preceding arrival only if it is in the strip.
            if (!exit) {
                require(p.x == sx + 2 * s * DX[dir] && p.y == sy + 2 * s * DY[dir] && p.d == dir,
                        "bad crossing");
                ++summary.passages[dir];
                axis = 0;
            }
        }
        if (exit)
            summary.more += p.area - area;
    }
    require(!axis && !ex.axis(p.x, p.y), "incomplete crossing");
    require(p.x == start.x + ex.signX(start.x, start.y) * s &&
                p.y == start.y + ex.signY(start.x, start.y) * s && p.d == start.d,
            "head");
    require(p.box.l == C.l && p.box.r == C.r && p.box.b == C.b && p.box.u == C.u, "final extent");
    summary.gain = p.area - start.area;
    summary.used = queue.size();
    int fails = 0;
    if (challenge == 2)
        field.ref(p.x, p.y) = 0;
    for (size_t k = 0; k < queue.size(); k++) {
        int x = queue[k].first, y = queue[k].second;
        auto v = old.at(x, y);
        ex.each(x, y, [&](int i, int j) {
            ++summary.comparisons;
            int depth = C.depth(i, j);
            require(depth == C.depth(x, y) - s, "boundary distance");
            int after = 0;
            if (depth >= 0) {
                mark(i, j);
                after = field.at(i, j);
            } else
                ++summary.outside;
            if (v != after) {
                ++fails;
                if (fails <= 8)
                    cerr << "future mismatch at " << x << "," << y << " [" << int(v) << "] -> " << i
                         << "," << j << " [" << after << "]\n";
            }
        });
    }
    summary.inside = queue.size();
    cout << word << " (" << ex.top << "," << ex.bottom << "," << ex.east << "," << ex.west
         << ") scale " << s << " base " << duration << " extra " << summary.extra << " gain "
         << summary.gain << " more " << summary.more << " passages " << summary.passages[0] << "/"
         << summary.passages[1] << "/" << summary.passages[2] << "/" << summary.passages[3]
         << " used " << summary.used << " closure " << summary.inside << " comparisons "
         << summary.comparisons << " outside " << summary.outside << " failures " << fails << "\n";
    require(fails == 0, "future state");
    return summary;
}

Head start6(Step n) {
    return {137221533124LL + 1473564 * n + 32 * n * (n - 1),
            int(42194 + 2 * n),
            int(46014 + 2 * n),
            0,
            8476948107LL + 736672 * n + 16 * n * (n - 1),
            {int(-46058 - 2 * n), int(46078 + 2 * n), int(-46013 - 2 * n), int(46014 + 2 * n)}};
}
Stats six(Step n, int s, Expansion cuts, int challenge) {
    Head start = start6(n);
    Step duration = start6(n + s / 2).t - start.t + (s % 2) * (736762 + 32 * (n + s / 2));
    Band input(start.box, 160);
    input.input(n ? "early" + to_string(n) + ".rim" : "lap0.rim");
    Band old(start.box.pad(s), 160 + s);
    old.load(input);
    return certify("LRRRLR", start, std::move(old), cuts, duration, challenge);
}
Stats eleven(int n, Expansion cuts) {
    Head h{0, 0, 0, 0, 1, {0, 0, 0, 0}};
    string word = "LRLLLRRLRLL";
    // Use a dense array instead of an omitted interior for the short blank prefix.
    int R = 2 * n + 20;
    vector<Cell> grid(size_t(2 * R + 1) * (2 * R + 1));
    auto at = [&](int i, int j) -> Cell & { return grid.at(size_t(j + R) * (2 * R + 1) + i + R); };
    at(0, 0) = 1;
    Step time = 454 + 300 * n + 64LL * n * n;
    for (; h.t < time; ++h.t) {
        auto &c = at(h.x, h.y);
        h.d = (h.d + (word[c - 1] == 'L' ? 3 : 1)) & 3;
        c = c % word.size() + 1;
        h.x += DX[h.d];
        h.y += DY[h.d];
        require(abs(h.x) <= R && abs(h.y) <= R, "blank range");
        h.box.add(h.x, h.y);
        if (!at(h.x, h.y)) {
            at(h.x, h.y) = 1;
            ++h.area;
        }
    }
    require(h.x == -3 - 2 * n && h.y == 5 + 2 * n && h.d == 0, "Lean anchor");
    require(h.area == 121 + 104 * n + 16 * n * (n - 1), "eleven area");
    Band old(h.box.pad(2), 10);
    old.each([&](int x, int y) { old.ref(x, y) = at(x, y); });
    return certify(word, h, std::move(old), cuts, 364 + 128 * n);
}
#ifndef NO_MAIN
int main(int argc, char **argv) {
    try {
        require(argc >= 2, "select 6, 8 or 11");
        string kind = argv[1];
        if (kind == "6") {
            Step n = argc > 2 ? stoll(argv[2]) : 0;
            int s = argc > 3 ? stoi(argv[3]) : 2;
            Expansion ex{s, 0, 0, 0, 0};
            if (argc >= 8)
                ex = Expansion{s, stoi(argv[4]), stoi(argv[5]), stoi(argv[6]), stoi(argv[7])};
            six(n, s, ex, argc > 8 ? stoi(argv[8]) : 0);
        } else if (kind == "8") {
            Expansion ex{19, 4000, 4000, -8000, -8000};
            if (argc >= 4)
                ex = Expansion{19, stoi(argv[2]), stoi(argv[2]), stoi(argv[3]), stoi(argv[3])};
            Head start{14997281622, 13857, 20425, 0, 1669590584, {-20429, 20448, -20441, 20425}};
            Band old(start.box.pad(19), 96);
            old.input("proof8.bin");
            for (auto &v : old.cells)
                if (v) {
                    require(v >= 8 && v <= 15, "rim encoding");
                    v -= 7;
                }
            certify("LRRRRLLR", start, std::move(old), ex, 6223630);
        } else if (kind == "11") {
            Expansion ex{2, -2, -3, -1, 0};
            if (argc >= 7)
                ex = Expansion{2, stoi(argv[3]), stoi(argv[4]), stoi(argv[5]), stoi(argv[6])};
            eleven(argc > 2 ? stoi(argv[2]) : 10, ex);
        } else
            throw runtime_error("unknown case");
    } catch (exception &e) {
        cerr << "REJECT " << e.what() << "\n";
        return 1;
    }
}
#endif
