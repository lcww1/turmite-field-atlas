// Continuation of the independent R-first replay. Rebuild all state from exact counts.
// A fresh cell is distinguished from a visited cell whose colour returned to 0.
#include <array>
#include <bit>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
#include <stdexcept>
using namespace std;
using U = uint64_t;
constexpr int S=514, C=257, N=S*S;
constexpr unsigned char fresh=255;
static unsigned char colour[N];
static U count_at[N], last_at[N];
static int xof(int i){return i%S-C;}
static int yof(int i){return i/S-C;}
static void require(bool b, const char* msg){if(!b) throw runtime_error(msg);}
struct Transition {int delta,heading;};
struct Window {int side; U start,end; string reads;};
static void put(ofstream& f,U u){f.write(reinterpret_cast<char*>(&u),8);}
int main(int argc,char** argv){
    static_assert(endian::native==endian::little);
    require(argc==5,"use: replay WORD END SNAPSHOT.bin ABSOLUTE_LIMIT");
    string w=argv[1]; const U horizon=stoull(argv[2]);
    require(w=="RLLLLRRRRR","unexpected rule");
    const U limit=stoull(argv[4]); require(horizon>0 && horizon<=limit && limit<=1000000000000ULL,"end time");
    ofstream events("events.csv"), samples("samples.csv"), reads("reads.csv"), state("counts.bin",ios::binary);
    for(auto f:{&events,&samples,&reads,&state}) f->exceptions(ios::badbit|ios::failbit);
    for(auto f:{&events,&samples}) *f<<"t,side,x,y,heading,west,east,south,north,visited,offset,bytes\n";
    reads<<"side,t,reads\n";
    array<Transition,64> go{};
    const int delta[4]={S,1,-S,-1};
    unsigned char next[16]{};
    for(int i=0;i<int(w.size());++i){
        next[i]=(i+1)%w.size();
        for(int h=0;h<4;++h){
            int d=(h+(w[i]=='R'?1:3))&3;
            go[h*16+i]={delta[d],d};
        }
    }
    fill_n(colour,N,fresh);
    int pos=C*S+C,h=0,lo=0,hi=0,bottom=0,top=0,side=1,visited=1;
    colour[pos]=0;
    U t=0;
    // Input from one complete record of samples.csv or events.csv.
    U offset, bytes; int x,y;
    require(bool(cin>>t>>side>>x>>y>>h>>lo>>hi>>bottom>>top>>visited>>offset>>bytes),"header");
    require(lo>=-256 && hi<=255 && bottom>=-256 && top<=255 && lo<=x && x<=hi && bottom<=y && y<=top && h>=0 && h<=3,"bounds/heading");
    require(1+max(hi-lo,top-bottom)==side && bytes==16ULL*(hi-lo+1)*(top-bottom+1),"record size");
    require(t<horizon && t<=limit,"start time");
    pos=(y+C)*S+x+C;
    ifstream src(argv[3],ios::binary); src.exceptions(ios::failbit|ios::badbit); src.seekg(offset);
    for(int yy=bottom;yy<=top;++yy)for(int xx=lo;xx<=hi;++xx){
        int i=(yy+C)*S+xx+C;
        src.read(reinterpret_cast<char*>(&count_at[i]),8);
        src.read(reinterpret_cast<char*>(&last_at[i]),8);
        if(count_at[i] || pos==i) colour[i]=count_at[i]%w.size();
    }
    src.close();
    vector<Window> active;
    auto stamp=[&](ofstream& f){
        // Encode every site of the inclusive visited rectangle, including holes.
        // Rows south to north. Two u64s per site: departures, last clock + 1.
        U start=state.tellp(),total=0;
        int tracked=0;
        for(int y=bottom;y<=top;++y)for(int x=lo;x<=hi;++x){
            int j=(y+C)*S+x+C; U k=count_at[j],last=last_at[j];
            require((k==0)==(last==0) && last<=t,"clock ledger");
            bool seen=(k>0 || j==pos);
            require(seen ? colour[j]==k%w.size() : colour[j]==fresh,"field vs count");
            tracked+=seen; total+=k;
            put(state,k);put(state,last);
        }
        require(total==t && tracked==visited,"mass/visited mismatch");
        state.flush();
        f<<t<<','<<side<<','<<xof(pos)<<','<<yof(pos)<<','<<h<<','<<lo<<','<<hi<<','<<bottom<<','<<top<<','<<visited<<','<<start<<','<<U(state.tellp())-start<<endl;
    };
    auto finish=[&](){
        while(!active.empty() && active.front().end==t){
            const auto &a=active.front(); require(a.reads.size()==t-a.start,"lost reads");
            reads<<a.side<<','<<a.start<<','<<a.reads<<endl;
            active.erase(active.begin());
        }
    };
    auto arrive=[&](){
        require(pos%S>=1 && pos%S<=512 && pos/S>=1 && pos/S<=512,"guard reached: no wrap");
        int x=xof(pos),y=yof(pos);
        colour[pos]=0;++visited;
        lo=min(lo,x); hi=max(hi,x); bottom=min(bottom,y); top=max(top,y);
        int s=1+max(hi-lo,top-bottom);
        if(s!=side){
            require(s==side+1,"missed side");
            side=s; stamp(events);
            if((s&1) && s>=21) active.push_back({s,t,min(limit,t+8*s+64),{}});
        }
    };
    stamp(samples);
    auto start=chrono::steady_clock::now();
    auto progress=[&](){
        cout<<t<<' '<<side<<' '<<visited<<' '<<chrono::duration<double>(chrono::steady_clock::now()-start).count()<<endl;
    };
    progress();
    // A controller grants small successive move budgets. EOF ends the run.
    U target;
    while(t<horizon && (cin>>target)){
        require(t<target && target<=horizon && target-t<=2000000000ULL,"bad grant");
        while(t<target){
            if(active.empty()){
                do{
                    auto old=colour[pos];
                    auto m=go[h*16+old];
                    colour[pos]=next[old];++count_at[pos];last_at[pos]=++t;
                    h=m.heading;pos+=m.delta;
                }while(t<target && colour[pos]!=fresh);
            }else{
                auto old=colour[pos];
                for(auto &a:active)a.reads.push_back(char('0'+old));
                auto m=go[h*16+old];
                colour[pos]=next[old];++count_at[pos];last_at[pos]=++t;
                h=m.heading;pos+=m.delta;
            }
            if(colour[pos]==fresh)arrive();
            finish();
        }
        // Do not split any observed colour window across restarts.
        if(t>=horizon && t<limit && !active.empty()){
            while(!active.empty() && t<limit){
                auto old=colour[pos];
                for(auto &a:active)a.reads.push_back(char('0'+old));
                auto m=go[h*16+old];
                colour[pos]=next[old];++count_at[pos];last_at[pos]=++t;
                h=m.heading;pos+=m.delta;
                if(colour[pos]==fresh)arrive();
                finish();
                require(t-horizon<=100000,"excess window");
            }
        }
        if(t>=horizon)stamp(samples);
        progress();
    }
    require(t>=horizon && active.empty(),"incomplete run");
}
