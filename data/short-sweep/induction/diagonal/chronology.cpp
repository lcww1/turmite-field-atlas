// Necessary conditions for a periodic diagonal tail on a finite-paint tape.
// Enumerates visits in transverse layers, without a period or width cutoff.
// The storage and stage guards are fatal if reached.
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

namespace {
constexpr int MaxRows = 32, MaxD = 8, MaxNodes = 900;
struct Layer {
    // freeIn and freeOut remain to be connected to the row below.
    vector<int> freeIn[MaxD], freeOut[MaxD], local[MaxD];
    int usedIn[MaxD]{}, usedOut[MaxD]{};
};
struct Search {
    const string rule;
    const int d, cap, sign;
    Layer rows[MaxRows];
    int n = 0;
    // An imposed adjacency from a to b has b at the time of a plus one
    // move, in the copy numbered jump[a] relative to the copy of a.
    int succ[MaxNodes], pred[MaxNodes], jump[MaxNodes], prior[MaxNodes];
    int chain[MaxNodes], offset[MaxNodes], copy[MaxNodes];
    uint64_t tried[MaxRows]{}, survived[MaxRows]{};
    bool closed = false, positive = false;

    Search(string word, int drift, int capacity, int orientation=1) : rule(word), d(drift), cap(capacity), sign(orientation) {
        if (d<=0 || d>MaxD || cap<1 || rule.empty() || rule.front()!='L'
            || rule.find('R')==string::npos || rule.find_first_not_of("LR")!=string::npos)
            throw runtime_error("bad input");
    }

    // An isolated cycle cannot be connected later. A cycle using all nodes
    // must have winding +1. Otherwise the known graph consists of chains.
    bool chronology() {
        int chains = 0, covered = 0;
        for (int i=0; i<n; ++i) {
            if (pred[i]>=0) continue;
            int t = 0, k = 0;
            for (int a=i; a>=0; a=succ[a]) {
                chain[a] = chains;
                offset[a] = t++;
                copy[a] = k;
                k += jump[a];
                ++covered;
            }
            ++chains;
        }
        if (covered<n) {
            if (covered) return false;
            int a=0, t=0, k=0;
            do {
                chain[a] = 0;
                offset[a] = t++;
                copy[a] = k;
                k += jump[a];
                a = succ[a];
            } while (a);
            if (t!=n || k!=1) return false;
            chains = 1;
        }

        // The representative time of a node is its chain start plus offset
        // minus copy times P. At one site, successive nodes have increasing
        // representative times. Disjoint chains have disjoint time intervals.
        int64_t lower[MaxNodes];
        fill(lower,lower+chains,0);
        for (int pass=0; pass<chains; ++pass) {
            bool stable = true;
            for (int b=1; b<n; ++b) {
                int a = prior[b];
                if (a<0) continue;
                const int u = chain[a], v = chain[b];
                int k = copy[b]-copy[a];
                if (u==v) {
                    if (k>0 || (k==0 && offset[b]<=offset[a])) return false;
                } else {
                    int64_t need = lower[u] + int64_t(k)*(chains+1) + 1;
                    if (lower[v]<need) {
                        lower[v] = need;
                        stable = false;
                    }
                }
            }
            if (stable) return true;
        }
        return false; // positive cycle after strict integer encoding
    }

    // j = depth from the highest level. y = residue of physical y mod d.
    // a,b count unmatched incidences with j+1 in each direction, so far.
    void extend(int j, int y, int a, int b) {
        if (closed || (positive && j>4)) return; // finite width only for LLR control
        if (j==MaxRows) throw runtime_error("layer guard");
        Layer& cur = rows[j];
        if (y==d) {
            if (a!=b) throw runtime_error("flow mismatch");
            if (!n) return; // the extreme row must be occupied
            ++survived[j];
            if (!a) { closed=true; return; }
            extend(j+1,0,0,0);
            return;
        }

        // At odd j an arrival from above advances y by 1. At even j a
        // departure to the row above decrements y by 1.
        int yIn = (y+d-j%2)%d, yOut = (y+d-1+j%2)%d;
        const int ni = j ? int(rows[j-1].freeOut[yIn].size()) : 0;
        const int no = j ? int(rows[j-1].freeIn[yOut].size()) : 0;
        int& ui = cur.usedIn[y];
        int& uo = cur.usedOut[y];
        if (ui==ni && uo==no) extend(j,y+1,a,b);
        auto& site = cur.local[y];
        bool transmit = (rule[site.size()%rule.size()]=='R') != bool(j%2);
        for (int from=0; from<2; ++from) {
            int to = from ^ int(transmit); // 1 denotes the upper side
            if (ui+from>ni || uo+to>no || a+1-from>cap || b+1-to>cap) continue;
            if (n>=MaxNodes) throw runtime_error("node guard");
            int t = n++;
            prior[t] = site.empty() ? -1 : site.back();
            site.push_back(t);
            succ[t] = pred[t] = -1;
            jump[t] = 0;
            if (from) {
                int s = rows[j-1].freeOut[yIn][ui++];
                succ[s] = t; pred[t] = s;
                jump[s] = sign*(j%2 && !y);
            } else cur.freeIn[y].push_back(t);
            if (to) {
                int s = rows[j-1].freeIn[yOut][uo++];
                succ[t] = s; pred[s] = t;
                jump[t] = -sign*(j%2==0 && !y);
            } else cur.freeOut[y].push_back(t);

            ++tried[j];
            if (chronology()) extend(j,y,a+1-from,b+1-to);

            if (from) {
                --ui;
                succ[pred[t]] = -1;
                jump[pred[t]] = 0;
            } else cur.freeIn[y].pop_back();
            if (to) {
                --uo;
                pred[succ[t]] = -1;
            } else cur.freeOut[y].pop_back();
            site.pop_back();
            --n;
        }
    }
    void verify(bool control=false) {
        positive = control;
        extend(0,0,0,0);
        if (closed!=control) throw runtime_error(rule+" unexpected closure status");
        for (int i=0; i<MaxRows && tried[i]; ++i)
            cout << rule << ',' << d << ',' << sign << ',' << cap << ',' << i << ',' << tried[i] << ','
                 << survived[i] << ',' << (closed ? "candidate" : "excluded") << '\n';
    }
};
} // namespace

int main() {
    cout << "rule,d,orientation,cut_cap,depth,visits_tried,complete_prefixes,outcome\n";
    for (const char* w : {"LRL","LRLL","LRLLRL","LRLLLRLL"})
        Search(w,1,16).verify();
    Search("LLR",1,5).verify(true);
    Search("LRL",2,12,-1).verify();
    Search("LRL",3,11).verify();
    Search("LRL",4,10).verify();
    Search("LRL",5,8).verify();
    if (!cout) throw runtime_error("output failure");
}
