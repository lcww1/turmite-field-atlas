#include "../plane.hpp"
#include "../expansion.hpp"
// Replay each selected short word from blank to first north extension at h,
// followed by two laps. Stop unless height h+2 is reached.
int main(int argc, char **argv) {
    if (argc != 7)
        return 2;
    try {
        string w = argv[1];
        int h = stoi(argv[2]);
        Expansion cut{2, stoi(argv[3]), stoi(argv[4]), stoi(argv[5]), stoi(argv[6])};
        Plane g(w, 1024);
        while (g.tp < h && g.t < 20000000)
            g.to(g.t + 1);
        require(g.tp == h, "entrance");
        g.report(cout);
        Head a{g.t, g.x, g.y, g.h, g.a, {g.lo, g.hi, g.bt, g.tp}};
        Band old(a.box.pad(2), w.size() <= 8 ? 14 : w.size() == 11 ? 10 : 6);
        old.each([&](int i, int j) { old.ref(i, j) = g.at(i, j); });
        while (g.tp < h + 2 && g.t < 20000000)
            g.to(g.t + 1);
        require(g.tp == h + 2, "next entrance");
        auto st = certify(w, a, std::move(old), cut, g.t - a.t);
        require(st.extra == 128 && st.more == 32, "strip slope");
        return 0;
    } catch (exception &e) {
        cerr << "REJECT " << e.what() << "\n";
        return 1;
    }
}
