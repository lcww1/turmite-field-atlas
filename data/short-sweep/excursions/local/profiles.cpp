// Exact first-exit and first north-return witnesses from blank walks.
// Build with a C++17 compiler. Run in a fresh directory with cases.txt.
#include <algorithm>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>
using namespace std;

struct Gap {
    int start, stop, radius;
    int length() const { return stop - start; }
};

constexpr int width = 4096;
constexpr int center = width * width / 2 + width / 2;
int indexOf(int x, int y) {
    if (max(abs(x), abs(y)) >= width / 2) throw runtime_error("walk outside panel");
    return center + x + y * width;
}

void study(const string& rule, int moves, ostream& profile, ostream& witness,
           ostream& summary) {
    vector<unsigned char> cell(width * width, 0);
    vector<int> path(moves);
    vector<Gap> gaps;
    int x = 0, y = 0, dx = 0, dy = 1, start = 0, radius = 0, longest = 0;
    for (int i = 0; i < moves; ++i) {
        path[i] = indexOf(x, y);
        auto& c = cell[path[i]];
        const int sign = rule[c] == 'R' ? 1 : -1, old = dx;
        c = (c + 1) % rule.size();
        dx = sign * dy; dy = -sign * old;
        x += dx; y += dy;
        radius = max(radius, max(abs(x), abs(y)));
        if (!x && !y && dy == 1) {
            gaps.push_back({start, i + 1, radius});
            start = i + 1;
            longest = max(longest, radius);
            radius = 0;
        }
    }
    indexOf(x,y);
    if (!gaps.size()) throw runtime_error("no completed excursions");
    int lastCollision = -1;
    bool compare = true;
    for (int r = 0; r <= longest; ++r) {
        int exposed = 0, maxGap = 0, first = -1;
        for (const Gap& g : gaps) {
            if (g.radius <= r) maxGap = max(maxGap, g.length());
            else {
                ++exposed;
                if (first < 0) first = g.start;
            }
        }
        int left = -1, right = -1, delta = -1;
        string shared;
        if (compare && exposed > 1) {
            // A context that forces a return cannot collide with a different gap.
            // Among other contexts, compare *all* colours exactly, even when
            // unordered_map's internal hashes collide.
            unordered_map<string, pair<int,int>> extrema;
            fill(cell.begin(), cell.end(), 0);
            int t = 0;
            for (int j = 0; j < (int)gaps.size(); ++j) {
                const Gap& g = gaps[j];
                if (g.radius <= r) continue;
                while (t < g.start) {
                    auto& c = cell[path[t++]];
                    c = (c + 1) % rule.size();
                }
                string key;
                key.reserve((2*r+1)*(2*r+1));
                for (int v = r; v >= -r; --v)
                    for (int u = -r; u <= r; ++u)
                        key.push_back(char('0' + cell[indexOf(u,v)]));
                auto& range = extrema.emplace(key, make_pair(j,j)).first->second;
                if (g.length() < gaps[range.first].length()) range.first = j;
                if (g.length() > gaps[range.second].length()) range.second = j;
                const int diff = gaps[range.second].length() - gaps[range.first].length();
                if (diff > 0 && diff > delta) {
                    left = range.first; right = range.second;
                    delta = diff; shared = key;
                }
            }
        }
        if (delta < 0) compare = false; // larger squares refine this partition
        else {
            lastCollision = r;
            witness << rule << ',' << r << ',' << gaps[left].start << ','
                    << gaps[left].stop << ',' << gaps[right].start << ','
                    << gaps[right].stop << ',' << delta << ',' << shared << '\n';
        }
        profile << rule << ',' << r << ',' << gaps.size()-exposed << ','
                << exposed << ',' << maxGap << ',' << first << ',' << max(delta,0) << '\n';
    }
    const auto g = *max_element(gaps.begin(), gaps.end(),
        [](const Gap& a, const Gap& b){ return a.radius < b.radius; });
    summary << rule << ',' << moves << ',' << gaps.size() << ',' << start << ','
            << longest << ',' << g.start << ',' << g.stop << ',' << lastCollision+1
            << ',' << radius << ',' << x << ',' << y << '\n';
}

int main(){
    ifstream in("cases.txt");
    ofstream p("profiles.csv"), w("matches.csv"), s("radii.csv");
    p << "rule,radius,forced,exposed,max_forced_gap,first_exposed_start,max_gap_difference\n";
    w << "rule,radius,short_start,short_stop,long_start,long_stop,difference,context\n";
    s << "rule,moves,complete,last_north,max_radius,first_max_start,first_max_stop,min_predictor_radius,incomplete_radius,end_x,end_y\n";
    int moves, n = 0;
    for (string rule; in >> rule >> moves; ++n) study(rule, moves,p,w,s);
    if (!n || !in.eof() || !p || !w || !s) throw runtime_error("I/O error");
}
