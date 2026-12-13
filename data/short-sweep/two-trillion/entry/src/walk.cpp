// c++ -std=c++20 -O3 src/walk.cpp -o walk
// walk WORD TARGET_TURNS STOP OUTPUT_PREFIX [REFERENCE FIRSTMOVE X Y VISIT]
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
using Byte=uint8_t;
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
    I length=0,failed_move=0,previous_write=0;
    int x=0,y=0,h=0,c=0,state=0;
};
struct Plane {
    // Unique 128 x 128 tiles. Zero is virgin. Otherwise write clock
    // (one-based) occupies the high bits and new colour the low byte.
    static constexpr int B=7,W=1<<B,CAP=8192;
    using Tile=array<U,W*W>;
    unordered_map<U,Tile> board;
    static U tile(int x,int y){return key(x>>B,y>>B);}
    static int index(int x,int y){return ((y&(W-1))<<B)+(x&(W-1));}
    Tile* obtain(int x,int y){
        U k=tile(x,y);
        if(int(board.size())>=CAP&&!board.count(k))return nullptr;
        return &board.try_emplace(k).first->second;
    }
    U peek(int x,int y)const{
        auto i=board.find(tile(x,y));
        return i==board.end()?0:i->second[index(x,y)];
    }
    U& mutable_at(int x,int y){return board.at(tile(x,y))[index(x,y)];}
};
struct Walk:Plane {
    string rule;
    int m;
    Byte bit[256]={},succ[256]={};
    I t=0,n=0,run=0;
    int x=0,y=0,h=0,l=0,r=0,b=0,u=0,state=0;
    Auto machine;
    Miss best;
    Walk(string word,string target):rule(word),m(word.size()),machine(target){
        check(m>0&&m<=255&&rule.find_first_not_of("LR")==string::npos,"word");
        for(int i=0;i<m;i++){bit[i]=rule[i]=='R';succ[i]=(i+1)%m;}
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
            U* mem=tileptr->data();
            do {
                I clock=t+1;
                U& cell=mem[j*W+i];
                Byte c=Byte(cell),z=bit[c];
                auto e=f[state][z];
                if(e.len && run>=threshold && run>best.length){
                    best={run,clock,I(cell>>8),ox+i,oy+j,h,c,state};
                }
                state=e.id;
                run=e.len?e.len:run+1;
                n+=cell==0;
                cell=U(clock)<<8|succ[c];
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
        auto old=[&](int X,int Y)->int{return Byte(peek(X,Y));};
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
            it->second=succ[c];d=(d+3+2*bit[c])&3;a+=dx[d];v+=dy[d];
        }
        int p=N-pi.back();
        int X=seq[p].x-x,Y=seq[p].y-y;
        if((X==0&&Y==0)||seq[p].h!=h)return {};
        overlay.clear();
        int L=l,R=r,B=b,T=u;
        for(int i=0;i<p;i++){
            auto q=seq[i];
            overlay[key(q.x,q.y)]=succ[q.c];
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
            U& raw=mutable_at(X,Y);
            int c=(Byte(raw)+m-1)%m;
            raw=U(c);d=(d+1-2*bit[c])&3;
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
    check(argc==5||argc==10,"args");
    string w=argv[1],prefix=argv[4];
    I stop=stoll(argv[3]);
    Walk g(w,argv[2]);
    ofstream out(prefix+".csv");check(out.good(),"output");
    out<<"clock,stop,area,x,y,heading,left,right,bottom,top,tiles,unique_turns,match,failed_move,previous_write,read_x,read_y,incoming,read,expected,failed_phase,mirror,period,dx,dy,path,pose,full\n";
    if(argc==10){
        string ref=argv[5];
        I mismatch=stoll(argv[6]);
        int A=stoi(argv[7]),B=stoi(argv[8]),J=stoi(argv[9]),count=0;
        unordered_map<U,int> raw;
        while(g.t<mismatch){
            int c=int(Byte(g.peek(g.x,g.y)));
            if(g.x==A&&g.y==B)count++;
            bool disagree=g.t==mismatch-1;
            int j=raw[key(g.x,g.y)]++;
            check(c==j%g.m && (w[c]!=ref[j%ref.size()])==disagree,"divergence");
            if(disagree)check(g.x==A&&g.y==B&&count==J&&c==(J-1)%int(w.size()),"branch state");
            check(g.advance(g.t+1),"early memory");
        }
    }
    I next=10000;
    int width=0,height=0;
    vector<I> marks={10000,100000,1000000,10000000,100000000,1000000000,10000000000,stop};
    sort(marks.begin(),marks.end());
    for(I clock:marks){
        if(clock<g.t)continue;
        while(g.t<clock){
            bool ok=g.advance(min({clock,next,g.t+1000000}));
            int W=g.r-g.l+1,H=g.u-g.b+1;
            if(g.t==clock||g.t>=next||W-width>=4096||H-height>=4096||!ok){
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
                       <<q.length<<','<<q.failed_move<<','<<q.previous_write<<','<<q.x<<','<<q.y<<','
                       <<q.h<<','<<q.c<<','<<tag.expected<<','<<tag.phase<<','<<tag.mirror<<','
                       <<z.p<<','<<z.a<<','<<z.b<<','<<z.path<<','<<z.pose<<','<<z.full<<endl;
                    check(out.good(),"save");
                    if(z.p||!ok||g.t==stop)return 0;
                }
            }
        }
    }
    throw runtime_error("unexpected end");
}catch(const exception &e){cerr<<e.what()<<'\n';return 1;}
