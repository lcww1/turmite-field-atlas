// Phase audit of the first line contact after a pause and the age of its suppliers.
#include "alignment_walker.hpp"
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>

namespace {
constexpr int W=Walker::width,H=W/2;
struct Hit { int lap,code,opened,prev,prevOut; }; // signed cell index, + for outward
struct Line { int sites=0,last=-1,prev=-1,out=-1,prevOut=-1; std::vector<Hit> hits; };

struct Run {
    std::vector<int> prior=std::vector<int>(W*W,-1);
    Walker w;
    Clock start=0;
    unsigned first=0,skipped=0,measured=0;
    std::vector<unsigned> reads=std::vector<unsigned>(W*W);
    std::vector<Line> lines=std::vector<Line>(2*W);
    std::vector<int> touched,keys;
    void step() {
        const int c=w.cell,phase=w.board[c],lap=int(w.laps-first);
        w.step();
        unsigned d=w.heading;
        int k=d%2 ? c%W : W+c/W;
        auto& v=reads[c];
        if(!v) {
            touched.push_back(c);
            if(!lines[k].sites++) keys.push_back(k);
        }
        bool outward=(d<2)==(d%2 ? c%W>H : c/W>=H);
        auto& l=lines[k];
        if(l.last!=lap) { l.prev=l.last; l.last=lap; }
        if(outward && l.out!=lap) { l.prevOut=l.out; l.out=lap; }
        if((phase&1) && (v&7u)==4+d && k!=W+H-1) {
            int a=prior[c];
            check(a>=0 && a<lap && (lap-a)%2==1,"opening parity");
            l.hits.push_back({lap,outward ? c : -c,a,l.prev,l.out==lap?l.prevOut:l.out});
        }
        prior[c]=lap;
        v=(v&~7u)+8+((phase&1)?1:4+d);
    }
    void close() {
        int r=int(w.laps-first);
        if(!r) {
            for(int k:keys) check(lines[k].hits.empty(),"repeat within one lap");
            ++skipped;
        } else {
            ++measured;
            measure();
        }
        for(int c:touched) {reads[c]=0; prior[c]=-1;}
        for(int k:keys) {
            auto& l=lines[k]; l.hits.clear(); l.sites=0; l.last=l.prev=l.out=l.prevOut=-1;
        }
        keys.clear(); touched.clear();
    }
    void measure() {
        int A=0,quiet=0,D=0,absent=0,edge=0,crossed=0,hits=0;
        int inherited=0,newest=0,older=0,created=0,back=0,low=0,high=0;
        int lastGain=0,oldGain=0,visits=0,one=0,even=0,deep=0,maxWait=0,paired=0;
        int nowA=0,oldA=0,nowD=0,oldD=0,opp=0;
        for(int k:keys) {
            const auto& line=lines[k];
            const auto& a=line.hits;
            int d=line.sites/8,last=-1,record=-1,flat=0;
            for(size_t i=0,e;i<a.size();i=e) {
                int lap=a[i].lap,prev=a[i].prev,reach=a[i].prevOut;
                int p=0,q=0;
                for(e=i;e<a.size() && a[e].lap==lap;++e) {
                    if(a[e].code>0) ++p; else ++q;
                }
                int g=std::max(0,p-q-d);
                if(g && !d) {
                    A+=g;
                    int h=0,n=0,co=0,top=0;
                    for(size_t j=i;j<e;++j) if(a[j].code>0) {
                        const int u=a[j].opened;
                        check(u<=reach && reach<=prev && prev<lap,"opening after contact");
                        h+=u==last; n+=u>last; co+=u==prev; top+=u==reach;
                    }
                    nowA+=std::min(g,co); oldA+=std::max(0,g-co);
                    if(last>=0 && last==record && last+1<lap) {
                        check(last<=reach && reach<=prev && co<=top,"delayed ordering");
                        D+=g; ++hits;
                        if(!flat) quiet+=g;
                        if(prev==last) { absent+=g; ++visits; }
                        else if(reach==last) edge+=g;
                        else crossed+=g;
                        check((reach!=last || !n) && (prev!=last || !flat),
                              "unreachable new opening");
                        if((lap-last)%2==0) { even+=g; check(!h,"even repeat"); }
                        if((lap-prev)%2==0) check(!co,"even contact");
                        if(prev==last && (lap-last)%2==0) deep+=g;
                        if(h==p) one+=g;
                        if(co) ++paired;
                        maxWait=std::max(maxWait,lap-prev-1);
                        inherited+=p-n; newest+=h; older+=p-n-h; created+=n; back+=q;
                        low+=std::max(0,p-n-q); high+=std::min(p-n,g);
                        lastGain+=std::min(g,h); oldGain+=std::max(0,g-h-n);
                        nowD+=std::min(g,co); oldD+=std::max(0,g-co);
                        opp+=std::max(0,g-top);
                    }
                }
                if(g) record=lap;
                if(p!=q) {last=lap; flat=0;} else ++flat;
                d=std::max(0,d+q-p);
            }
        }
        check(absent+edge+crossed==D && nowA+oldA==A && nowD+oldD==D &&
              newest+older==inherited && inherited+created==D+back,"split");
        std::cout<<w.area<<','<<A<<','<<D<<','<<hits<<','<<quiet<<','<<absent<<','<<edge
                 <<','<<crossed<<','<<visits<<','<<maxWait<<','<<inherited<<','<<newest
                 <<','<<older<<','<<created<<','<<back<<','<<low<<','<<high<<','<<even
                 <<','<<deep<<','<<one<<','<<lastGain<<','<<oldGain<<','<<nowD<<','<<oldD
                 <<','<<paired<<','<<opp<<','<<nowA<<','<<oldA<<'\n';
    }
};
}
int main(int argc,char** argv) {
    check(argc==2,"pending-survival STEPS");
    const Clock limit=std::stoull(argv[1]);
    Run run;
    std::cout<<"area,A,D,records,quiet,miss,grazed,crossed,miss_events,max_skipped,carried,"
                "on_record,older,new,inward,min_carried,max_carried,even,even_miss,all_on_record,"
                "max_record,min_older,recent,remote,recent_events,before_reach,recent_A,remote_A\n";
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
