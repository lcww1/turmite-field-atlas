#define NO_MAIN
#include "certify.cpp"
// Read a physical slice and collect the exact set of colours required at its start.
void extract(string label, int n, string file, bool deep) {
    Head start = start6(n);
    Band source(start.box, 160);
    source.input(file);
    Walk w("LRRRLR", start, 160, 4);
    w.field.load(source);
    int peak = 0;
    Step deepest = w.p.t;
    if (deep) {
        for (Step t = w.p.t; t < start6(n + 1).t; ++t) {
            int d = w.p.box.depth(w.p.x, w.p.y);
            if (d > peak) {
                peak = d;
                deepest = t;
            }
            w.go();
        }
        w.p = start;
        w.field.load(source);
        require(deepest - 1024 >= start.t, "early peak");
        while (w.p.t < deepest - 1024)
            w.go();
    }
    const auto &p = w.p;
    cout << label << " step " << p.t << " head " << p.x << "," << p.y << " d " << p.d;
    if (deep)
        cout << " peak " << peak << " at " << deepest;
    cout << "\n";
    ofstream f(label + ".csv");
    f << "step,x,y,d,c\n";
    for (int i = 0; i <= 2048; ++i) {
        f << p.t << "," << p.x << "," << p.y << "," << p.d << "," << int(w.field.at(p.x, p.y)) - 1
          << "\n";
        w.go();
    }
}
int main(int argc, char **argv) {
    extract("entrance", 0, "lap0.rim", false);
    extract("interior", 0, "lap0.rim", true);
    extract("lap64", 32, "lap64.rim", false);
    if (argc == 2)
        extract("opening", stoi(argv[1]), "early" + string(argv[1]) + ".rim", false);
}
