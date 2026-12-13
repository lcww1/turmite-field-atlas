// From a saved outer rim, follow 64 complete circuits plus the lead-in.
#include "band.hpp"
int main(int argc, char **argv) {
    int n = argc > 1 ? stoi(argv[1]) : 64;
    Band source(SIX.box, 192);
    source.input("checkpoint.rim");
    Walk trial("LRRRLR", SIX, 192, n + 16);
    trial.field.load(source);
    auto &p = trial.p;
    int count = 0, prior = -1, deep = 0;
    Step t0 = 0, a0 = 0;
    ofstream laps("laps.csv"), edges("moves.csv");
    laps << "lap,t,area,x,y,d,west,east,south,north,duration,gain,max_depth\n";
    edges << "t,area,x,y,d,west,east,south,north,max_depth\n";
    while (count <= n) {
        require(p.t - SIX.t <= 1000000LL * (n + 2), "no lap");
        deep = max(deep, p.box.depth(p.x, p.y));
        int e = trial.go();
        if (p.t == SIX.t + 4) {
            require(p.x == SIX.x - 2 && p.y == SIX.y, "drift");
        }
        if (e < 0)
            continue;
        if (e != prior && prior >= 0 && e != ((prior + 3) & 3))
            cerr << "wrong order " << prior << " then " << e << " at " << p.t << "\n";
        ostringstream row;
        row << p.t << ',' << p.area << ',' << p.x << ',' << p.y << ',' << p.d << ',' << p.box.l
            << ',' << p.box.r << ',' << p.box.b << ',' << p.box.u;
        edges << row.str() << ',' << deep << endl;
        if (e == 0 && prior != e) {
            laps << count << ',' << row.str() << ',' << (count ? p.t - t0 : 0) << ','
                 << (count ? p.area - a0 : 0) << ',' << deep << '\n';
            if (count == 0 || count == 1 || count == 32 || count == 64) {
                Band saved(p.box, 160);
                saved.load(trial.field);
                saved.save("lap" + to_string(count) + ".rim");
            }
            t0 = p.t;
            a0 = p.area;
            deep = 0;
            ++count;
        }
        prior = e;
    }
}
