// Adapted from Field Atlas two-trillion entry/src/walk.cpp.
// c++ -O3 -std=c++20 walk.cpp -lz -o walk
// walk WORD TARGET_TURNS STOP OUTPUT_PREFIX [TILE_CAP]
#include "strip.hpp"
#include "log.hpp"
#include <algorithm>
#include <array>
#include <cassert>
#include <chrono>
#include <cinttypes>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <limits>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>
using namespace std;
using I=int64_t;
using U=uint64_t;

constexpr int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
U key(int x,int y){return U(uint32_t(x))<<32|uint32_t(y);}
void check(bool ok,const char* msg){if(!ok)throw runtime_error(msg);}
struct Event{int x,y,h,c;};
struct Hit{
    int p=0,a=0,b=0;
    I path=-1,pose=-1,full=-1;
    vector<Event> trace;
};

// Exact streaming match against all cyclic phases and their global mirror.
// Once L turns identify a unique orientation and phase, the next turn
// is forced. Otherwise retain the longest suffix that occurs on a route.
struct Auto {
    struct Edge{int id,len;}; // len==0 is an extension
    struct Tag{int phase,mirror,expected;};
    int L,p;
    vector<array<Edge,2>> go;
    vector<Tag> tags;
    Auto(string s){
        p=int(s.size());
        check(p>0&&(s+s).find(s,1)==size_t(p),"primitive target");
        string r=s;
        for(char& z:r)z=z=='R'?'L':'R';
        string text[2]={s+s,r+r};
        vector<string> states(1);
        unordered_map<string,int> ids{{"",0}};
        tags.push_back({-1,-1,-1});
        for(L=1;L<=p;L++){
            int n=0;
            for(int j:{0,1})for(int a=0;a<p;a++){
                string t=text[j].substr(a,L);
                if(ids.emplace(t,int(states.size())).second){
                    states.push_back(t);
                    tags.push_back({(a+L)%p,j,text[j][a+L]=='R'});n++;
                }
            }
            if(n==2*p)break;
        }
        check(L<=p,"ambiguous mirrored target");
        go.resize(states.size());
        for(int i=0;i<int(states.size());i++)for(int z:{0,1}){
            string v=states[i]+(z?'R':'L');
            bool extend=int(v.size())<=L?ids.count(v)>0:tags[i].expected==z;
            while(!ids.count(v))v.erase(0,1);
            check(!v.empty(),"empty suffix");
            go[i][z]={ids.at(v),extend?0:int(v.size())};
        }
    }
};
struct Miss{
    I length=0,failed_move=0,edits=-1;
    int x=0,y=0,h=0,c=0,state=0;
};
struct Plane {
    // Unique 512 x 512 byte tiles. Zero is virgin.
    static constexpr int B=9,W=1<<B;
    int CAP=4096;
    using Tile=array<Byte,W*W>;
    unordered_map<U,Tile> board;
    static U tile(int x,int y){return key(x>>B,y>>B);}
    static int index(int x,int y){return ((y&(W-1))<<B)+(x&(W-1));}
    Tile* obtain(int x,int y){
        U k=tile(x,y);
        if(int(board.size())>=CAP&&!board.count(k))return nullptr;
        return &board.try_emplace(k).first->second;
    }
    const Byte* lookup(int x,int y)const{
        auto i=board.find(tile(x,y));
        return i==board.end()?nullptr:i->second.data();
    }
    Byte peek(int x,int y)const{
        auto i=board.find(tile(x,y));
        return i==board.end()?0:i->second[index(x,y)];
    }
    Byte& mutable_at(int x,int y){return board.at(tile(x,y))[index(x,y)];}
};
struct Walk:Plane,Codec {
    string rule;
    Ledger ledger;
    vector<Strip> strips;
    I first[3]={};
    int activate=32;
    int next_letter=0;
    I blocked=0;
    I t=0,n=0,run=0;
    int x=0,y=0,h=0,l=0,r=0,b=0,u=0,state=0;
    Auto machine;
    Miss best;
    Walk(string word,string target,string path):Codec(word),rule(word),ledger(path),machine(target){
        check(m==35&&target.size()==272&&machine.L==29,"rule/threshold");
        for(int j=0;j<272;j++)for(int dir=0;dir<4;dir++)strips.emplace_back(*this,word,target,j,dir);
        next_letter=code[32];
    }
    __attribute__((noinline)) void record(I clock,int X,int Y,int v,int bot,int top){
        auto tag=machine.tags[state];
        int edits=-1;
        if(!tag.mirror){
            edits=strips[tag.phase*4+h].count(*this,X,Y,min(b,bot),max(u,top));
            check(edits>0,"finite failed turn");
        }else ++blocked;
        ledger.log(clock,run,X,Y,h,v,tag.phase,tag.mirror,edits);
        if(run>best.length)best={run,clock,edits,X,Y,h,v,state};
    }
    I area()const{return n+!peek(x,y);}
    bool advance(I stop){
        const auto* f=machine.go.data();
        int threshold=machine.L;
        while(t<stop){
            Tile* tileptr=obtain(x,y);
            if(!tileptr)return false;
            int i=x&(W-1),j=y&(W-1),ox=x-i,oy=y-j;
            int il=i,ir=i,jb=j,ju=j;
            Byte* mem=tileptr->data();
            do {
                I clock=t+1;
                Byte& cell=mem[j*W+i];
                Byte c=Byte(cell),z=bit[c];
                auto e=f[state][z];
                if(e.len && run>=threshold)record(clock,ox+i,oy+j,value[c],oy+jb,oy+ju);
                if(int(c)==next_letter){
                    first[activate-32]=clock;
                    ++activate;next_letter=activate==35?-1:code[activate];
                }
                state=e.id;
                run=e.len?e.len:run+1;
                n+=cell==0;
                cell=succ[c];
                h=(h+3+2*z)&3;
                i+=dx[h];j+=dy[h];
                il=min(il,i);ir=max(ir,i);jb=min(jb,j);ju=max(ju,j);
                t=clock;
            }while(unsigned(i|j)<W && t<stop);
            x=ox+i;y=oy+j;
            check(abs(x)<1000000000&&abs(y)<1000000000,"coordinate guard");
            l=min(l,ox+il);r=max(r,ox+ir);b=min(b,oy+jb);u=max(u,oy+ju);
        }
        return true;
    }
    // The fixed prefix is untouched by this forward probe.
    Hit screen(){
        constexpr int P=65536,N=3*P;
        vector<Event> seq;seq.reserve(N);
        vector<int> pi;pi.reserve(N);
        int a=x,d=h,v=y;
        unordered_map<U,int> overlay;
        auto old=[&](int X,int Y)->int{return value[peek(X,Y)];};
        for(int i=0;i<N;i++){
            int k=0;
            if(i){
                k=pi.back();
                while(k&&seq[k].h!=d)k=pi[k-1];
                k+=(seq[k].h==d);
            }
            // Minimal period of prefixes is nondecreasing.
            if(i+1-k>P)return {};
            pi.push_back(k);
            auto [it,fresh]=overlay.try_emplace(key(a,v),0);
            int c=fresh?old(a,v):it->second;
            seq.push_back({a,v,d,c});
            it->second=(c+1)%m;d=(d+(rule[c]=='R'?1:3))&3;a+=dx[d];v+=dy[d];
        }
        int p=N-pi.back();
        int X=seq[p].x-x,Y=seq[p].y-y;
        if((X==0&&Y==0)||seq[p].h!=h)return {};
        overlay.clear();
        int L=l,R=r,B=b,T=u;
        for(int i=0;i<p;i++){
            auto q=seq[i];
            overlay[key(q.x,q.y)]=(q.c+1)%m;
            L=min(L,q.x);R=max(R,q.x);B=min(B,q.y);T=max(T,q.y);
        }
        // On each future read ray, check old(z)=new(z+drift).
        // The starting site is inside the box. Beyond it both terms vanish.
        for(int i=0;i<p;i++){
            int A=seq[i].x,C=seq[i].y;
            while(A>=L&&A<=R&&C>=B&&C<=T){
                auto it=overlay.find(key(A+X,C+Y));
                if(old(A,C)!=(it==overlay.end()?old(A+X,C+Y):it->second))return {};
                A+=X;C+=Y;
            }
        }
        seq.resize(p);
        return {p,X,Y,-1,-1,-1,std::move(seq)};
    }
    // After a hit only, rewind in place. Preserve the terminal scalar data.
    void onsets(Hit& z) {
        int p=z.p;
        vector<Event> ring=z.trace;
        auto keep=[&](int i){
            for(int j=0;j<p;j++)z.trace[j]=ring[(i+j)%p];
        };
        int X=x,Y=y,d=h,i=0;
        for(I q=t;q>0;--q){
            X-=dx[d];Y-=dy[d];
            Byte& raw=mutable_at(X,Y);
            int c=(value[raw]+m-1)%m;
            raw=code[c];d=(d+1-2*bit[raw])&3;
            Event e={X,Y,d,c};
            int j=(i?p+i-1:p-1)%p;
            auto g=ring[j];
            bool position=(g.x-X==z.a&&g.y-Y==z.b);
            bool pose=position&&g.h==d;
            if(z.full<0&&(!pose||g.c!=c)){z.full=q;keep(i);}
            if(z.pose<0&&!pose)z.pose=q;
            if(!position){z.path=q;break;}
            i=j;ring[i]=e;
        }
        if(z.full<0){z.full=0;keep(i);}
        if(z.pose<0)z.pose=0;
        if(z.path<0)z.path=0;
        check(z.path<=z.pose&&z.pose<=z.full&&z.full<=t,"clocks");
    }
};
int main(int argc,char**argv)try{
    check(argc==5||argc==6,"args");
    string w=argv[1],prefix=argv[4];
    I stop=stoll(argv[3]);
    Walk g(w,argv[2],prefix+".log.gz");
    if(argc==6)g.CAP=stoi(argv[5]);
    ofstream out(prefix+".csv");check(out.good(),"output");
    out<<"clock,stop,area,x,y,heading,left,right,bottom,top,tiles,unique_turns,match,failed_move,edits,read_x,read_y,incoming,read,expected,failed_phase,mirror,period,dx,dy,path,pose,full,events,blocked,open_length,open_phase,open_mirror,letter33,letter34,letter35\n";
    I next=10000;
    int width=0,height=0;
    vector<I> marks={10000,100000,1000000,10000000,100000000,1000000000,10000000000,stop};
    sort(marks.begin(),marks.end());
    for(I clock:marks){
        if(clock<g.t)continue;
        while(g.t<clock){
            bool ok=g.advance(min({clock,next,g.t+250000}));
            int W=g.r-g.l+1,H=g.u-g.b+1;
            if(g.t==clock||g.t>=next||W-width>=1024||H-height>=1024||!ok){
                Hit z=g.screen();
                width=W;height=H;next=g.t+20000000;
                if(z.p||!ok||g.t==clock){
                    I visited=g.area();
                    if(z.p){
                        g.onsets(z);
                        ofstream trace(prefix+".trace");
                        trace<<"phase,x,y,incoming_heading,read\n";
                        int j=0;
                        for(auto q:z.trace)trace<<j++<<','<<q.x<<','<<q.y<<','<<q.h<<','<<q.c<<'\n';
                        trace.close();check(trace.good(),"trace");
                    }
                    auto q=g.best;auto tag=g.machine.tags[q.state];
                    string why=z.p?"highway":!ok?"resource":g.t==stop?"budget":"sample";
                    out<<g.t<<','<<why<<','<<visited<<','<<g.x<<','<<g.y<<','<<g.h<<','
                       <<g.l<<','<<g.r<<','<<g.b<<','<<g.u<<','<<g.board.size()<<','<<g.machine.L<<','
                       <<q.length<<','<<q.failed_move<<','<<q.edits<<','<<q.x<<','<<q.y<<','
                       <<q.h<<','<<q.c<<','<<tag.expected<<','<<tag.phase<<','<<tag.mirror<<','
                       <<z.p<<','<<z.a<<','<<z.b<<','<<z.path<<','<<z.pose<<','<<z.full<<','
                       <<g.ledger.n<<','<<g.blocked<<','<<g.run<<','
                       <<(g.run>=29?g.machine.tags[g.state].phase:-1)<<','<<(g.run>=29?g.machine.tags[g.state].mirror:-1)<<','
                       <<g.first[0]<<','<<g.first[1]<<','<<g.first[2]<<endl;
                    check(out.good(),"save");
                    if(z.p||!ok||g.t==stop){g.ledger.finish();return 0;}
                }
            }
        }
    }
    throw runtime_error("unexpected end");
}catch(const exception &e){cerr<<e.what()<<'\n';return 1;}
