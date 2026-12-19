// Independent last-entry checker for LRL. Its parity test uses right
// faces, and its radius test inspects the physical itinerary itself.
// C++17, one worker per process.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <limits>
#include <memory>
#include <stdexcept>
using namespace std;

namespace {
constexpr int T=1536, W=160, F=W*W, middle=W/2;
constexpr int neighbours[4]={1,-1,W,-W};
struct Point { int x,y; };
struct Counts {
    uint64_t calls{},forks{},exits{},stops{},rejects{};
    int depth{},latest{};
    void write(int name) const {
        cout << name << ' ' << calls << ' ' << forks << ' ' << exits << ' '
             << stops << ' ' << rejects << ' ' << depth << ' ' << latest << endl;
    }
};

// Right-face lower-left corners (X,Y) have X+Y even. Use square-grid
// coordinates u=(X+Y)/2, v=(X-Y)/2, with unit directions +u,-u,+v,-v.
// A face mask records its four already assigned edges in the low four
// bits, with the XOR of their initial nonzero indicators in bit 4.
struct Regions {
    int mask[F]{}, seen[F]{}, todo[F]{}, epoch=0;
    bool freeFace[F]{};
    Regions() {
        for (int v=0; v<W; ++v) for (int u=0; u<W; ++u)
            freeFace[u+v*W]=u+v<2*middle || !u || !v || u==W-1 || v==W-1;
    }
    // Once an edge becomes assigned, only the former component of its
    // endpoints can have split. A free vertex absorbs either parity.
    bool consistent(int start, int other) {
        if (freeFace[start]) return true;
        if (epoch==numeric_limits<int>::max()) {
            fill(seen,seen+F,0);
            epoch=0;
        }
        ++epoch;
        todo[0]=start;
        seen[start]=epoch;
        int n=1,parity=0;
        while (n) {
            int p=todo[--n];
            parity ^= mask[p];
            for (int d=0; d<4; ++d) {
                if (mask[p]&(1<<d)) continue;
                const int q=p+neighbours[d];
                if (seen[q]==epoch) continue;
                if (q==other || freeFace[q]) return true;
                seen[q]=epoch;
                todo[n++]=q;
            }
        }
        return !(parity&16);
    }
    bool check(int a,int b,int bit) {
        // A closed face is the smallest component.
        if ((mask[a]==31&&!freeFace[a]) || (mask[b]==31&&!freeFace[b])) return false;
        if ((mask[a]==15&&!freeFace[a]) || (mask[b]==15&&!freeFace[b])) return true;
        // Test both length-three detours around this edge before flooding.
        int step=(bit==1?W:1), side=(bit==1?4:1);
        int both=mask[a]|mask[b];
        if (!(both&side) && !(mask[a+step]&bit)) return true;
        if (!(both&(2*side)) && !(mask[a-step]&bit)) return true;
        return consistent(a,b) && consistent(b,a);
    }
};

enum Colour { Zero, One, Two, Unseen, ZeroOrOne };
struct Search {
    int radius{},cut{},job{};
    Counts result;
    Regions graph;
    // t starts at one. Slot zero is the only point before entry.
    Point path[T+1]{{-1,0}};
    int last[T/2+2][T+3]{};
    Colour write[T+1]{};
    bool owner(int level) const { return level>=cut || !(job>>level); }

    bool far(int x,int y,int t,int old) const {
        const int first=old ? old+1 : 0;
        for (int k=t-1; k>=first; --k)
            if (abs(x-path[k].x)>radius || abs(y-path[k].y)>radius) return true;
        return false;
    }
    // initial = -1 gives no new information about the initial colour.
    void turn(int t,int x,int y,int vx,int vy,Colour next,int level,int initial) {
        write[t]=next;
        // New assignments outside this panel are relaxed. Retain all
        // prior assignments made inside it. The radius test is unrestricted.
        if (initial<0 || x>=60 || y< -60 || y>=60) {
            walk(t+1,x+vx,y+vy,vx,vy,level);
            return;
        }
        int odd=(x+y+120)%2;
        int u=middle+(x+y-odd)/2,v=middle+(x-y-odd)/2;
        int a=u+W*v-(1-odd), b=a+(odd?W:1);
        int bit=odd?4:1;
        int lo=bit+16*initial,hi=2*bit+16*initial;
        graph.mask[a]^=lo;
        graph.mask[b]^=hi;
        if (graph.check(a,b,bit)) walk(t+1,x+vx,y+vy,vx,vy,level);
        else if (owner(level)) ++result.rejects;
        graph.mask[a]^=lo;
        graph.mask[b]^=hi;
    }
    void walk(int t,int x,int y,int dx,int dy,int level) {
        if (x<0) {
            if (owner(level)) ++result.exits;
            return;
        }
        if (t>T) throw runtime_error("time guard");
        ++result.calls;
        result.depth=max(result.depth,x);
        result.latest=max(result.latest,t-1);
        int& at=last[x][y+T/2+1];
        int before=at;
        Colour old=before ? write[before] : Unseen;
        bool remote=far(x,y,t,before);
        if (remote && (old==One || old==Two)) {
            if (owner(level)) ++result.stops;
            return;
        }
        path[t]={x,y};
        at=t;
        if (old==Unseen || old==ZeroOrOne) {
            if (remote) {
                turn(t,x,y,-dy,dx,One,level,old==ZeroOrOne);
            } else {
                if (owner(level)) ++result.forks;
                if (level>=cut || !(job>>level&1))
                    turn(t,x,y,dy,-dx,Two,level+1,old==Unseen);
                if (level>=cut || (job>>level&1))
                    turn(t,x,y,-dy,dx,old==Unseen?ZeroOrOne:One,level+1,
                         old==Unseen?-1:1);
            }
        } else if (old==One) {
            turn(t,x,y,dy,-dx,Two,level,-1);
        } else {
            turn(t,x,y,-dy,dx,old==Two?Zero:One,level,-1);
        }
        at=before;
    }
};
} // namespace

int main(int argc,char** argv) {
    if (argc!=4) throw runtime_error("usage: regions radius cut job");
    auto s=make_unique<Search>();
    s->radius=stoi(argv[1]); s->cut=stoi(argv[2]); s->job=stoi(argv[3]);
    if (s->radius<1 || s->radius>6 || s->cut<0 || s->cut>20 ||
        s->job<0 || s->job>=(1<<s->cut)) throw runtime_error("bad arguments");
    s->walk(1,0,0,1,0,0);
    s->result.write(s->cut ? s->job : s->radius);
    if (!cout) throw runtime_error("output error");
}
