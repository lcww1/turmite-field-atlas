// C++17. Time t denotes a departure after t physical moves. North is positive y.
#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using U=uint64_t;
void requireReplay(bool b,int line){if(!b)throw runtime_error("invalid replay at line "+to_string(line));}
#define check(test) requireReplay((test),__LINE__)
struct Gap{
    U a=0,b=0; int x=0,y=0,c=0;
    void record(U l,U h,int i,int j,int ink){
        if(h-l>b-a)*this={l,h,i,j,ink};
    }
    void print(U t)const{
        cout<<','<<b-a<<','<<t+a<<','<<t+b<<','<<x<<','<<y<<','<<c;
    }
};
// The seed stream gives the old code on first local access only, then a terminal byte.
// 0 = unvisited, c+1 = visited with colour c. Low nibble first, pad F if needed.
struct Input {
    ifstream f; int v=0;bool hi=false;int n;
    Input(string file,int n):f(file,ios::binary),n(n){}
    int take(){
        if(!hi){v=f.get();check(v>=0);}
        int a=hi?v>>4:v&15;hi=!hi;check(a<=n);return a;
    }
    int terminal(){
        check(!hi||v>>4==15);
        int a=f.get();check(0<=a&&a<=n&&f.peek()==EOF);return a;
    }
};
struct Output {
    ofstream f;int hold=-1;
    Output(string path):f(path,ios::binary){}
    void put(int v){
        if(hold<0)hold=v;else {f.put(char(hold+16*v));hold=-1;}
    }
    void finish(int z){
        if(hold>=0)f.put(char(hold+240));
        f.put(char(z));f.close();check(bool(f));
    }
};
size_t slot(int x,int y){
    check(x>=-32768&&x<32768&&y>=-32768&&y<32768);
    return U(x+32768)*65536+(y+32768);
}
// Short replays need only a few tiles and should run even under a small
// address-space limit. For the large hunts prefer the original flat index.
struct Board {
    U* flat;
    vector<U*> tiles;
    explicit Board(U n):flat(n>(1ULL<<30)?(U*)calloc(U(1)<<32,sizeof(U)):nullptr),
                        tiles(flat?0:(1<<20),nullptr) {}
    U& operator[](U i) {
        if(flat)return flat[i];
        U x=i>>16,y=i&65535;
        U*& tile=tiles[(x>>6)*1024+(y>>6)];
        if(!tile)tile=new U[4096]();
        return tile[(x&63)*64+(y&63)];
    }
    void clear(){free(flat);flat=nullptr;for(auto tile:tiles)delete[] tile;tiles.clear();}
    ~Board(){clear();}
};
int main(int argc,char**argv){
    // word moves [seed t x y heading area [suffix-output]]
    check(argc==3||argc==9||argc==10);
    string w=argv[1];U n=stoull(argv[2]);
    int m=int(w.size());bool seeded=argc>=9,emit=argc==10;
    check(m>=1&&m<=7&&w.find_first_not_of("LR")==string::npos&&n>=130&&n<(U(1)<<40));
    U T=seeded?stoull(argv[4]):0;
    int x=seeded?stoi(argv[5]):0,y=seeded?stoi(argv[6]):0,d=seeded?stoi(argv[7]):0;
    check(d>=0&&d<4&&U(d%2)==T%2);
    U area=seeded?stoull(argv[8]):1;
    Input in(seeded?argv[3]:"",m);
    Output out(emit?argv[9]:"");
    U suffix=(1ULL<<22)+128,cut=emit?n-suffix:n;
    check(!emit||n>suffix);
    Board board(n);
    if(!seeded)board[slot(0,0)]=1;
    int dx[]={0,1,0,-1},dy[]={1,0,-1,0},turn[16]={},nextInk[16]={};
    for(int a=0;a<2*m;a++){
        turn[a]=w[a%m]=='R'?1:3;
        nextInk[a]=(a+1)%(seeded?m:2*m);
    }
    Gap g,h,late;int l=x,r=x,b=y,u=y;
    U count=0,home=0,north=0,ret=0,last=0,nonzero=0;
    vector<U> signs((n+63)/64);
    U bucket=0,nextSample=1024;
    for(U t=0;t<n;++t){
        U& z=board[slot(x,y)];
        U prior=z>>4;int tag=z&15;
        if(!prior){
            if(seeded){tag=in.take();if(t==0)check(tag);}
            if(!tag)++area;
            ++count;
        }
        if(emit&&t>=cut){
            if(t==cut)cout<<"seed,"<<w<<','<<T+t<<','<<x<<','<<y<<','<<d<<','<<area<<'\n';
            if(prior<=cut)out.put(t==cut&&!tag?1:tag);
        }
        int c=tag?tag-1:0;
        if(prior){
            if(!seeded&&c)h.record(prior-1,t,x,y,c);
            int v=c>=m?c-m:c;
            if(v){
                ++nonzero;g.record(prior-1,t,x,y,v);
                if(prior>n/2)late.record(prior-1,t,x,y,v);
            }
        }
        z=((t+1)<<4)|(1+nextInk[c]);
        d=(d+turn[c])&3;
        x+=dx[d];y+=dy[d];
        bucket|=U(d>>1)<<(t%64);
        if(t%64==63){signs[t/64]=bucket;bucket=0;}
        if(!(x||y)){++home;ret=t+1;if(!d){north++;last=t+1;}}
        l=min(l,x);r=max(r,x);b=min(b,y);u=max(u,y);
        if(t+1==nextSample||t+1==n){
            cout<<"sample,"<<w<<','<<T<<','<<T+t+1<<','<<x<<','<<y<<','<<d<<','<<count<<','<<home<<','<<north<<','<<(ret?T+ret:0)<<','<<(last?T+last:0)<<','<<nonzero;
            g.print(T);h.print(T);cout<<'\n'<<flush;
            nextSample*=2;
        }
    }
    if(n%64)signs.back()=bucket;
    U z=board[slot(x,y)];
    if(seeded){
        int c=in.terminal();if(z)check(int(z&15)==c);
        else{area+=!c;z=c;}
        if(emit)out.finish(z&15);
    }else if(!z)++area;
    board.clear();
    cout<<"end,"<<w<<','<<T<<','<<T+n<<','<<x<<','<<y<<','<<d<<','<<area<<','<<count
        <<','<<l<<','<<b<<','<<r<<','<<u;
    late.print(T);cout<<endl;
    // Compare the final 128 direction signs with *every* earlier block for every
    // even lag <= n-128. A differing bit rules out equal directed steps. With
    // an even lag the axes agree, so equality is exact. No hash or detector.
    auto bits=[&](U i)->U{
        U k=i/64,r=i%64;
        return r?(signs[k]>>r)|(signs[k+1]<<(64-r)):signs[k];
    };
    U end=bits(n-64),prev=bits(n-128),ties=0,first=0,arg=0;int best=-1;
    for(U p=2;p<=n-128;p+=2){
        U diff=end^bits(n-64-p);
        int q;
        if(diff)q=__builtin_clzll(diff);
        else{
            U earlier=prev^bits(n-128-p);
            q=earlier?64+__builtin_clzll(earlier):128;
            if(q==128){if(!ties)first=p;ties++;}
        }
        if(q>best){best=q;arg=p;}
    }
    cout<<"suffix,"<<w<<','<<T<<','<<T+n<<','<<n-128<<','<<best<<','<<arg<<','<<ties<<','<<first<<','<<hex<<prev<<','<<end<<dec<<endl;
}
