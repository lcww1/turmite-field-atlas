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
