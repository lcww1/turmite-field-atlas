#define IMPORT_PLANE
#include "blank.cpp"
static Count T(Count n) { return 137221533124LL + 1473564 * n + 32 * n * (n - 1); }
static Count A(Count n) { return 8476948107LL + 736672 * n + 16 * n * (n - 1); }
int main(int argc, char **argv) {
    Plane w("LRRRLR", 32768);
    if (argc > 1) {
        w.x = -298;
        w.y = -840;
        w.h = 0;
        w.t = 100008984576LL;
        w.a = 164334504;
        w.lo = -6413;
        w.hi = 6462;
        w.bt = -6421;
        w.tp = 6426;
        Native().compare(w, argv[1], true);
    }
    w.to(120259084288LL);
    w.report(cerr);
    // Probe direct overlap with the saved 120.259-billion heartbeat.
    need(w.x == 5418 && w.y == 2264 && w.a == 208460317 && w.last == 120117065932, "heartbeat");
    ofstream corner("corners.csv");
    corner << "t,west,east,south,north,x,y,d,area\n";
    for (Count t = 120500000000; t <= 120650000000; t += 1000000)
        w.to(t);
    // Capture the northeast transition immediately before the matching regime.
    w.to(T(-19500));
    bool known = false;
    cout << "n,t,x,y,heading,area,west,east,south,north,returns,last_return,clock_match\n";
    for (int n = -19500; n <= -16600; ++n) {
        if (n >= -18756 && n <= -18740) {
            while (w.t < T(n)) {
                int north = w.tp;
                w.to(w.t + 1);
                if (w.tp > north)
                    corner << w.t << ',' << w.lo << ',' << w.hi << ',' << w.bt << ',' << w.tp << ','
                           << w.x << ',' << w.y << ',' << w.h << ',' << w.a << '\n';
            }
        } else
            w.to(T(n));
        bool same = w.a == A(n) && w.x == 42194 + 2 * n && w.y == 46014 + 2 * n &&
                    w.lo == -46058 - 2 * n && w.hi == 46078 + 2 * n && w.bt == -46013 - 2 * n &&
                    w.tp == 46014 + 2 * n && w.h == 0;
        if (same != known) {
            cerr << n << ' ' << same << ' ';
            w.report(cerr);
            known = same;
        }
        cout << n << ',' << w.t << ',' << w.x << ',' << w.y << ',' << w.h << ',' << w.a << ','
             << w.lo << ',' << w.hi << ',' << w.bt << ',' << w.tp << ',' << w.returns << ','
             << w.last << ',' << same << '\n';
        if ((n >= -18749 && n <= -18741) || n == -18730 || n == -18700 || n == -18600)
            w.rim("early" + to_string(n) + ".rim", 160, 0);
    }
}
