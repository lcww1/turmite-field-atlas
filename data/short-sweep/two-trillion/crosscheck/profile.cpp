// Exploratory and external checks on the literal 12-letter word from blank.
#include "plane.hpp"
int main() {
    Plane a("LRLLLLLLLLRL", 17408);
    ofstream events("events.csv"), samples("samples.csv");
    samples << "moves,x,y,d,area,l,r,b,u,returns,last\n";
    events << "moves,x,y,d,area,l,r,b,u,max_depth\n";
    int deep = 0;
    Count controls[] = {100000,   1000000,   10000000,  15000000,  16000000,  16500000, 17000000,
                        17500000, 17565564,  17577588,  17582860,  18000000,  20000000, 30000000,
                        50000000, 100000000, 117440512, 134217728, 1000000000};
    int i = 0;
    Count reads[12]{}, start = 0;
    for (Count t = 0; t < 1000000000; ++t) {
        if (t == 117440512)
            start = a.a;
        if (t >= 117440512 && t < 134217728)
            ++reads[a.at(a.x, a.y) - 1];
        deep = max(deep, min(min(a.x - a.lo, a.hi - a.x), min(a.y - a.bt, a.tp - a.y)));
        int total = a.hi - a.lo + a.tp - a.bt;
        a.to(t + 1);
        if (a.hi - a.lo + a.tp - a.bt > total) {
            events << a.t << ',' << a.x << ',' << a.y << ',' << a.h << ',' << a.a << ',' << a.lo
                   << ',' << a.hi << ',' << a.bt << ',' << a.tp << ',' << deep << '\n';
            deep = 0;
        }
        if (a.t == controls[i]) {
            a.report(samples);
            ++i;
        }
        if (a.t == 134217728) {
            need(a.a == 29183714 && a.a - start == 4195616, "earlier area");
            constexpr Count prior[12] = {4195616, 4194608, 4193595, 4192590, 807};
            for (int j = 0; j < 12; ++j)
                need(prior[j] == reads[j], "earlier colour histogram");
            cout << "McNamara window 117440512 to 134217728 matched. Reads ";
            for (int j = 0; j < 5; ++j)
                cout << reads[j] << " ";
            cout << "added " << a.a - start << " total " << a.a << "\n";
        }
    }
    need(a.last == 17565564 && a.returns == 431625, "origin");
    need(a.a == 245662663 && a.x == -7838 && a.y == -3756 && a.h == 2, "billion");
}
