// Replay blank LLRR. Compare each lap's outward and inward completions
// with the deficit to the larger of tolerance and the old boundary high.
#include "alignment_walker.hpp"
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>

namespace {
constexpr int W=Walker::width,H=W/2;
struct Hit { int lap,code; }; // signed cell index, + for outward
struct Line { int sites=0; std::vector<Hit> hits; };
struct Piece { int gain=0,events=0,added=0; };
struct Run {
    std::vector<Piece> pieces;
    std::vector<int> prior=std::vector<int>(W*W,-1);
    Walker w;
    Clock start=0;
    unsigned first=0,skipped=0,measured=0;
    std::vector<unsigned> reads=std::vector<unsigned>(W*W);
    std::vector<Line> lines=std::vector<Line>(2*W);
    std::vector<int> touched,keys;
    void step() {
        const int c=w.cell,phase=w.board[c],lap=int(w.laps-first);
        if(lap>=int(pieces.size())) pieces.resize(lap+1);
        w.step();
        unsigned d=w.heading;
        int k=d%2 ? c%W : W+c/W;
        auto& v=reads[c];
        if(!v) {
            touched.push_back(c);
            ++pieces[lap].added;
            if(!lines[k].sites++) keys.push_back(k);
        }
        if((phase&1) && (v&7u)==4+d && k!=W+H-1) {
            bool pos=d%2 ? c%W>H : c/W>=H;
            lines[k].hits.push_back({lap,(d<2)==pos ? c : -c});
        }
        v=(v&~7u)+8+((phase&1)?1:4+d);
    }
    void close() {
        int r=int(w.laps-first);
        if(!r) {
            for(int k:keys) check(lines[k].hits.empty(),"repeat within one lap");
            ++skipped;
        } else {
            ++measured;
            measure(r);
        }
        for(int c:touched) {reads[c]=0; prior[c]=-1;}
        for(int k:keys) {
            auto& l=lines[k]; l.hits.clear(); l.sites=0;
        }
        pieces.clear(); keys.clear(); touched.clear();
    }
    void measure(int r) {
        int light=0,L=0,n=0,p=0,m=0,debt=0,zero=0,flat=0,unopposed=0,free=0;
        int first=0,adj=0,unit=0,largest=0,cols=0,central=0,odd=0;
        int fresh=0,forced=0,pure=0,rare=0,hot=0,partial=0,active=0,candidates=0;
        int ready=0,ties=0,positive=0,used=0,unblocked=0,both=0;
        std::int64_t squares=0;
        for(int c:touched) light+=(reads[c]>>3)<=32;
        for(int k:keys) {
            const auto& line=lines[k];
            int f=0,h=line.sites/8,prev=-2;
            const auto& a=line.hits;
            for(size_t i=0,end;i<a.size();i=end) {
                const int lap=a[i].lap;
                int out=0,in=0;
                for(end=i;end<a.size() && a[end].lap==lap;++end) {
                    if(a[end].code>0) ++out;
                    else ++in;
                }
                int d=h-f;
                check(d>=0,"negative record deficit");
                candidates+=out>0;
                ready+=out>d;
                positive+=out>in;
                ties+=out && out==d+in;
                f+=out-in;
                if(f<=h) continue;
                int g=f-h;
                h=f;
                check(out==g+d+in,"record balance");
                n++; L+=g; p+=out; m+=in; debt+=d;
                zero+=d==0; flat+=(d==0)*g; unopposed+=(in==0)*g;
                free+=(in==0 && d==0)*g;
                both+=(in>0 && d>0)*g;
                unblocked+=in==0 && d==0;
                first+=(prev<0)*g; active+=prev<0;
                adj+=(prev+1==lap)*g; prev=lap;
                unit+=g==1; largest=std::max(largest,g);
                cols+=(k<W)*g; central+=(k==H)*g;
                odd+=(lap%2)*g;
                partial+=(lap==0 || lap==r)*g;
                squares+=std::int64_t(g)*g;
                pieces[lap].gain+=g; ++pieces[lap].events;
                int unseen=0,low=0;
                for(size_t j=i;j<end;++j) if(a[j].code>0) {
                    int c=a[j].code;
                    if(prior[c]<0) ++unseen;
                    else check(prior[c]+1<lap,"same outward match on adjacent pieces");
                    prior[c]=lap;
                    low+=(reads[c]>>3)<=32;
                }
                fresh+=unseen; forced+=std::max(0,g-unseen); pure+=(unseen==0)*g;
                rare+=low; hot+=std::max(0,g-low);
                used+=std::min(g,unseen);
            }
        }
        int count=0,big=0,noNew=0,old=0,multi=0,touches=0;
        for(auto v:pieces) if(v.gain) {
            ++count; big=std::max(big,v.gain); multi+=v.events>1;
            noNew+=v.added==0; old+=(v.added==0)*v.gain; touches+=v.added;
        }
        check(p==L+m+debt && used+forced==L && count<=n && n<=L,"records");
        std::cout<<start<<','<<w.time<<','<<w.area<<','<<touched.size()<<','<<r<<','<<light
                 <<','<<L<<','<<count<<','<<n<<','<<active<<','<<p<<','<<m<<','<<debt
                 <<','<<zero<<','<<flat<<','<<unopposed<<','<<free<<','<<both<<','<<unblocked
                 <<','<<first<<','<<adj<<','<<unit<<','<<largest<<','<<squares<<','<<cols
                 <<','<<central<<','<<odd<<','<<partial<<','<<fresh<<','<<forced<<','<<pure
                 <<','<<rare<<','<<hot<<','<<big<<','<<multi<<','<<noNew<<','<<old<<','<<touches
                 <<','<<candidates<<','<<ready<<','<<positive<<','<<ties<<'\n';
    }
};
}
int main(int argc,char** argv) {
    check(argc==2,"record-laps STEPS");
    const Clock limit=std::stoull(argv[1]);
    Run run;
    std::cout<<"opening,closing,area,sites,returns,sites32,L,pieces,events,active,outward,inward,debt,"
                "at_high,at_high_gain,unopposed_gain,free_gain,both_gain,free_events,first_gain,"
                "adjacent_gain,unit,largest,squares,columns,column0,odd,partial,sources,reused_gain,"
                "all_old_gain,light_sources,hot_gain,max_piece,multiple,no_new,no_new_gain,new_sites,"
                "candidates,above_debt,positive,ties\n";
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
