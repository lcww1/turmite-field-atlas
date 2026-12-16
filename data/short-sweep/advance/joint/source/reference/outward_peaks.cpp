// Cumulative outward peaks on the blank LLRR orbit. The pairing phase,
// raw outward lead and cut clocks are never restarted at a lap boundary.
#include "alignment_walker.hpp"
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <limits>
#include <string>
#include <vector>

namespace {
constexpr int W=Walker::width,H=Walker::half;
constexpr std::array widths{4,8,16,32,64};
struct Hit { int line,lap,index,raw; }; // index = signed 1-based line visit in the current lap piece
struct Band {
    int bucket=-1,top=0,credit=0;
    void step(int pos,int score,int sign) {
        if(pos!=bucket) { bucket=pos; credit=score; }
        credit+=sign>0;
        top=std::max(top,credit);
    }
};
struct Line {
    int sites=0,seen=0,net=0,leader=0;
    int score=0,peak=0,rawAt=0,atLap=0,outer=0,inner=0;
    int lap=-1,boundary=0,rank=0,opening=0,extra=0,coarse=0;
    int adjacent=0,paired=0,last=0;
    std::array<Band,widths.size()> bands{};
    void update(const Hit& e,int sign,int b) {
        int j=std::abs(e.index);
        if(lap!=e.lap) {
            lap=e.lap;
            boundary=std::max(boundary,score);
            opening=score; extra=adjacent=last=0;
            for(auto& z:bands) z.bucket=-1;
        }
        extra+=sign>0;
        adjacent+=(sign>0 && last<0);
        last=sign;
        coarse=std::max(coarse,opening+extra);
        paired=std::max(paired,opening+extra-adjacent);
        for(size_t i=0;i<widths.size();++i) bands[i].step((j-1)/widths[i],score,sign);
        score+=sign;
        if(score>peak) { peak=score; rawAt=e.raw; atLap=e.lap; }
        int held=score+inner-outer;
        if(held>b) ++outer;
        if(held< -b) ++inner;
    }
};
struct Run {
    Walker w;
    Clock start=0;
    unsigned first=0,skipped=0,measured=0;
    std::vector<unsigned> reads=std::vector<unsigned>(W*W);
    std::vector<Line> lines=std::vector<Line>(2*W);
    std::vector<int> touched,keys;
    std::vector<Hit> hits;
    void step() {
        const int c=w.cell,phase=w.board[c],x=c%W-H,y=c/W-H;
        int lap=int(w.laps-first);
        w.step();
        unsigned d=w.heading;
        int k=d%2 ? c%W : W+c/W;
        auto& l=lines[k];
        auto& v=reads[c];
        if(!v) {
            touched.push_back(c);
            if(!l.sites++) keys.push_back(k);
        }
        int sign=((d<2)==(d%2 ? x>0 : y>=0)) ? 1 : -1;
        l.net+=sign;
        l.leader=std::max(l.leader,l.net);
        if(l.seen!=lap+1) {l.seen=lap+1; l.rank=0;}
        ++l.rank;
        if((phase&1) && (v&7)==4+d && k!=W+H-1)
            hits.push_back({k,lap,sign*l.rank,l.net});
        v=(v&~7u)+8+((phase&1)?1:4+d);
    }
    void close() {
        const int r=int(w.laps-first);
        if(!r) {
            check(hits.empty(),"repeated edge in a lap");
            ++skipped;
        } else {
            ++measured;
            measure(r);
        }
        for(int c:touched) reads[c]=0;
        for(int k:keys) lines[k]={};
        keys.clear(); hits.clear(); touched.clear();
    }
    void measure(int r) {
        int light=0;
        for(int c:touched) light+=(reads[c]>>3)<=32;
        for(const auto& e:hits) {
            auto& l=lines[e.line];
            l.update(e,e.index>0?1:-1,l.sites/8);
        }
        int total=0,peak=0,ends=0,coarse=0,adj=0,raw=0,active=0,band=0,net=0;
        int tails=0,slack=0,largest=0,fin=0,central=0,atEdge=0,unclipped=0;
        std::array<int,widths.size()> bins{};
        for(int k:keys) {
            if(k==W+H-1) continue;
            const auto& l=lines[k];
            int b=l.sites/8;
            auto pos=[b](int z){return std::max(0,z-b);};
            int p=pos(l.peak),z=pos(std::max(l.boundary,l.score));
            check(z<=p && p<=l.outer && l.peak<=l.paired && l.paired<=l.coarse,"peak sandwich");
            total+=l.outer; peak+=p; ends+=z; coarse+=pos(l.coarse); adj+=pos(l.paired);
            raw+=std::max(0,l.leader-2*b);
            fin+=pos(l.score);
            int prev=l.peak;
            for(size_t i=0;i<widths.size();++i) {
                int v=l.bands[i].top;
                check(prev<=v && v<=l.coarse,"refinement");
                prev=v; bins[i]+=pos(v);
            }
            if(p) {
                ++active; band+=b; net+=l.rawAt; tails+=2*l.peak-l.rawAt;
                slack+=l.leader-l.rawAt;
                largest=std::max(largest,p);
                if(k==H) central=p;
                if(!l.atLap || l.atLap==r) atEdge+=p;
                if(l.leader<=2*b) unclipped+=p;
            }
        }
        check(2*peak==net+tails-2*band,"peak identity");
        std::cout<<start<<','<<w.time<<','<<w.area<<','<<touched.size()<<','<<r<<','<<light
                 <<','<<total<<','<<peak<<','<<ends<<','<<fin<<','<<coarse<<','<<adj;
        for(int z:bins) std::cout<<','<<z;
        std::cout<<','<<active<<','<<band<<','<<net<<','<<tails<<','<<slack<<','<<raw
                 <<','<<largest<<','<<central<<','<<atEdge<<','<<unclipped<<'\n';
    }
};
}
int main(int argc,char** argv) {
    check(argc==2,"outward-peaks STEPS");
    const Clock limit=std::stoull(argv[1]);
    Run run;
    std::cout<<"opening,closing,area,sites,returns,sites32,O,peak,boundary,final,lap_bound,adjacent,"
                "w4,w8,w16,w32,w64,active,bands,raw_at,tail_at,raw_loss,raw_excess,"
                "largest,column0,edge,tail_only\n";
    while(run.w.time<limit) {
        if(!run.w.board[run.w.cell]) {
            if(run.start) run.close();
            run.w.step();
            run.start=run.w.time; run.first=run.w.laps;
        } else {
            check(run.w.time-run.start<1000000000,"gap too long");
            run.step();
        }
    }
    check(bool(std::cout.flush()),"write failure");
    std::cerr<<"steps="<<run.w.time<<" area="<<run.w.area<<" no_return="<<run.skipped
             <<" measured="<<run.measured<<" unfinished="<<run.w.time-run.start<<'\n';
}
