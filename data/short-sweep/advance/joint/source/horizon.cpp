// Replay the positive older rows selected by the older-opening census.
// All visit counts and all support unions are local to one discovery gap.
#include "alignment_walker.hpp"
#include <algorithm>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>

namespace {
constexpr int W=Walker::width,H=W/2;
enum Mask { Close=1, Open=2, Prior=4, Interval=8 };
struct Hit { int i,from,lap,prev,cell; };
struct Line { int sites=0,last=-1,prev=-1; std::vector<Hit> hits; };
struct Piece {
    int start=0,mask=0,gain=0,offers=0,q=0;
    int lightVisits=0,distinct=0,firstLight=-1,lastLight=-1,runs=0;
};
struct Span { int start,end,group; };
struct Group { int lap,h,q,early=0,empty=0; };

struct Run {
    Walker w;
    std::vector<int> prior=std::vector<int>(W*W,-1);
    std::vector<unsigned> reads=std::vector<unsigned>(W*W);
    std::vector<unsigned char> flags=std::vector<unsigned char>(W*W);
    std::vector<Line> lines=std::vector<Line>(2*W);
    std::vector<int> keys,touched,path;
    std::vector<Piece> pieces;
    std::vector<Span> spans;
    std::vector<Group> groups;
    Clock begin=0;
    std::ofstream detail;

    void step(int lap) {
        int c=w.cell,phase=w.board[c],i=int(path.size());
        if(lap==int(pieces.size())) pieces.push_back({i});
        path.push_back(c);
        w.step();
        unsigned d=w.heading;
        int k=d%2?c%W:W+c/W;
        auto& v=reads[c];
        auto& l=lines[k];
        if(!v) {
            touched.push_back(c);
            if(!l.sites++) keys.push_back(k);
        }
        if(l.last!=lap) {l.prev=l.last; l.last=lap;}
        if((phase&1) && (v&7u)==4+d && k!=W+H-1) {
            bool out=(d<2)==(d%2?c%W>H:c/W>=H);
            check(prior[c]>=0 && l.prev>=0,"missing opening");
            l.hits.push_back({i,prior[c],lap,l.prev,out?c:-c});
        }
        prior[c]=i;
        v=(v&~7u)+8+((phase&1)?1:4+d);
    }
    bool light(int c) const {return (reads[c]>>3)<=32;}
    int pieceAt(int i) const {
        auto it=std::upper_bound(pieces.begin(),pieces.end(),i,
            [](int a,const Piece& p){return a<p.start;});
        return int(it-pieces.begin())-1;
    }

    int measure(int area) {
        int V=0,hTotal=0;
        for(int k:keys){
            const auto& l=lines[k];const auto& hits=l.hits;int d=l.sites/8;
            for(size_t i=0,e;i<hits.size();i=e){
                int j=hits[i].lap,u=hits[i].prev,p=0,q=0,h=0,o=0;
                for(e=i;e<hits.size()&&hits[e].lap==j;++e){
                    auto x=hits[e];
                    if(x.cell<0)++q;
                    else{
                        ++p;
                        if(x.from<pieces[u].start){++o;h+=!light(x.cell);}
                    }
                }
                if(!d && o>q){
                    V+=o-q;hTotal+=std::max(0,h-q);
                    pieces[j].mask|=Close;pieces[u].mask|=Prior;
                    for(size_t z=i;z<e;++z){
                        auto x=hits[z];
                        if(x.cell<0||x.from>=pieces[u].start)continue;
                        int b=pieceAt(x.from);
                        check(b<u&&u<j&&(j-b)%2==1,"piece parity");
                        pieces[b].mask|=Open;spans.push_back({x.from,x.i,0});
                    }
                }
                d=std::max(0,d+q-p);
            }
        }
        
        
        for(size_t j=0;j<pieces.size();j++)if(pieces[j].mask){
            int end=j+1<pieces.size()?pieces[j+1].start:int(path.size());
            for(int i=pieces[j].start;i<end;i++)if(light(path[i]))flags[path[i]]|=pieces[j].mask;
        }
        std::sort(spans.begin(),spans.end(),[](auto x,auto y){return x.start<y.start;});
        int stop=-1;
        for(auto t:spans){
            for(int i=std::max(stop,t.start);i<t.end;i++)if(light(path[i]))flags[path[i]]|=Interval;
            stop=std::max(stop,t.end);
        }
        std::vector<int>core,rim;
        if(!light(Walker::origin)){core.push_back(Walker::origin);flags[Walker::origin]=16;}
        for(size_t j=0;j<core.size();++j){
            for(int d:w.delta){
                int c=core[j]+d;
                if(!reads[c]||(flags[c]&48))continue;
                if(!light(c)){core.push_back(c);flags[c]=16;}
                else{rim.push_back(c);flags[c]|=32;}
            }
        }
        int left=W,right=-1,bottom=W,top=-1,miss=0;
        for(int c:core){
            left=std::min(left,c%W);right=std::max(right,c%W);
            bottom=std::min(bottom,c/W);top=std::max(top,c/W);
            for(int d:w.delta)if(!reads[c+d])++miss;
        }
        int minring=0;
        for(int c:rim)if(!minring||int(reads[c]>>3)<minring)minring=reads[c]>>3;
        for(int b:rim)for(int d:w.delta){
            int c=b+d;if(reads[c]&&light(c)&&!(flags[c]&32))flags[c]|=64;
        }
        int total=0,stat[8]={};constexpr int masks[]={8,15,32,64,40,47,104,111};
        for(int c:touched){
            if(light(c)){++total;for(int i=0;i<8;++i)stat[i]+=!!(flags[c]&masks[i]);}
            flags[c]=0;reads[c]=0;prior[c]=-1;
        }
        int s32=total;check(stat[2]==int(rim.size()),"lights");
        if(V){std::cout<<area<<','<<begin<<','<<w.time<<','<<V<<','<<hTotal<<','<<s32;
        for(auto n:stat)std::cout<<','<<n;
        long long L=V-hTotal,H0=hTotal,J=(35*(3*L*L+4*H0*H0)+131)/132;
        std::cout<<','<<core.size()<<','<<std::max(0,right-left+1)<<','<<std::max(0,top-bottom+1)<<','<<miss<<','<<minring<<'\n';
        if(stat[1]<J)std::cerr<<"ring "<<area<<" "<<V<<" "<<hTotal<<" "<<J<<" "<<stat[1]<<" "<<stat[2]<<std::endl;
        }
        for(int k:keys){auto& l=lines[k];l.hits.clear();l.sites=0;l.prev=l.last=-1;}
        keys.clear();touched.clear();path.clear();pieces.clear();spans.clear();return V;
    }
};
}
int main(){
    Run run;auto& w=run.w;
    constexpr Clock from=129999622124ULL,to=180000000000ULL;
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,S,IB,WB,IBS,WBS,core,width,height,empty_edges,min_ring\n";
    for(int k=1;k<=13;k++){
        w.runTo(k==13?from-1:10000000000ULL*k);
        std::cerr<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<std::endl;
    }
    int n=0,positive=0;
    Clock first=0,final=0,partial=0;
    if(w.board[w.cell]!=0){
        // Start times equal to the cutoff require checking the previous discovery.
        while(w.time<to&&w.board[w.cell])w.step();
    }
    while(w.time<to){
        check(w.board[w.cell]==0,"find discovery");
        w.step();run.begin=w.time;
        if(!first){first=w.time;check(first==from,"first");}
        unsigned laps=w.laps;
        while(w.time<to && w.board[w.cell]){
            check(w.time-run.begin<1000000000ULL,"gap limit");
            run.step(int(w.laps-laps));
        }
        if(w.board[w.cell]){partial=run.begin;break;}
        final=w.time;
        if(run.measure(w.area)>0)++positive;
        if(++n%10000==0){std::cout.flush();std::cerr<<"progress "<<w.time<<" "<<n<<" "<<positive<<std::endl;}
    }
    check(w.time==to&&bool(std::cout.flush()),"completion");
    std::cerr<<"finished "<<from<<" "<<to<<" first "<<first<<" final "<<final<<" complete "<<n<<" positive "<<positive<<" partial "<<partial<<std::endl;
}
