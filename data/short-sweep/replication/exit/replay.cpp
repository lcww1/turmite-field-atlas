// C++17 Mac / Linux. The endpoints supply bounds to check on every access.
// Link with libzstd and zlib. No production grid or simulator code.
#include <zstd.h>
#include <zlib.h>
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
#include <stdexcept>
using namespace std;
using ll = int64_t;
using B = unsigned char;
constexpr int leftmost=-14334,rightmost=19728,low=-31748,high=14069;
constexpr int W=rightmost-leftmost+1,H=high-low+1;
constexpr int X[4]={0,1,0,-1},Y[4]={1,0,-1,0};
constexpr ll T0=3600000000000ll,U=3623952824064ll;
void demand(bool yes,const char *msg){if(!yes) throw runtime_error(msg);}
struct Reader{
    ifstream f;
    uint32_t sum=0;
    Reader(const char* path):f(path,ios::binary){demand(bool(f),"file not found");}
    void read(B*p,size_t n){
        f.read((char*)p,n);
        demand(f.good(),"incomplete checkpoint");
        sum=crc32(sum,p,n);
    }
    uint64_t number(int n){
        B b[8];read(b,n);
        uint64_t q=0;
        while(n)q=(q<<8)+b[--n];
        return q;
    }
};
struct Hdr{ll t,n;int x,y,h,l,r,b,u;string hist;};
Hdr check(const char* path,vector<B>&board,bool populate){
    Reader r(path);
    string expected="SW12-1 LRRLRLLR\n";
    vector<B> start(expected.size());r.read(start.data(),start.size());
    demand(string(start.begin(),start.end())==expected,"word/version");
    Hdr v;v.t=r.number(8);v.n=r.number(8);
    for(auto ptr:{&v.x,&v.y,&v.h,&v.l,&v.r,&v.b,&v.u})*ptr=int32_t(r.number(4));
    r.number(4); // alignment padding
    ll len=r.number(8);demand(len>=0&&len<100000,"sample size");
    v.hist.resize(len);r.read((B*)v.hist.data(),len);
    demand(v.l>=leftmost&&v.r<=rightmost&&v.b>=low&&v.u<=high&&v.l<=v.x&&v.x<=v.r&&v.b<=v.y&&v.y<=v.u&&v.h>=0&&v.h<4,"bounds");
    if(!populate)demand(v.l==leftmost&&v.r==rightmost&&v.b==low&&v.u==high,"final dimensions");
    size_t width=v.r-v.l+1;
    vector<B> raw(64*width),compressed(ZSTD_compressBound(raw.size()));
    ll count=0,checksum=0;
    int l=v.x,b=v.y,right=l,u=b;
    for(int j=v.b;j<=v.u;j+=64){
        size_t z=r.number(8);demand(z&&z<=compressed.size(),"compressed size");r.read(compressed.data(),z);
        int rows=min(64,v.u+1-j);
        demand(ZSTD_decompress(raw.data(),raw.size(),compressed.data(),z)==width*rows,"frame decode");
        for(int a=0;a<rows;++a){
            auto p=board.data()+(j+a-low)*W+(v.l-leftmost);
            for(int x=0;x<(int)width;++x){
                B c=raw[a*width+x];demand(c<=8,"label range");
                if(populate)p[x]=c;else demand(p[x]==c,"different cell");
                if(c){++count;checksum+=c;l=min(l,v.l+x);right=max(right,v.l+x);b=min(b,j+a);u=max(u,j+a);}
            }
        }
    }
    uint32_t sum=r.sum;demand(r.number(4)==sum&&r.f.peek()==EOF,"CRC/trailing bytes");
    demand(count==v.n&&(checksum-v.t)%8==0&&l==v.l&&right==v.r&&b==v.b&&u==v.u,"recount");
    int mark=board[(v.y-low)*W+(v.x-leftmost)];
    cout<<v.t<<" head "<<v.x<<" "<<v.y<<" "<<v.h<<" stored "<<mark<<" departures support "<<v.n<<" visited "<<v.n+(mark==0)<<" CRC "<<sum<<"\n"<<flush;
    return v;
}
int main(int argc,char**argv){
    demand(argc==4,"replay before after scratch_tail");
    vector<B> board(size_t(W)*H);
    auto z=check(argv[1],board,true);
    demand(z.t==T0,"start clock");
    int x=z.x,y=z.y,h=z.h;
    constexpr int tail=1<<25;
    vector<B> log(tail);
    const string rule="LRRLRLLR";
    const auto advance=[&](ll a,ll b, bool save){
        for(ll t=a;t<b;++t){
            if((unsigned)(x-leftmost)>=W||(unsigned)(y-low)>=H)throw runtime_error("off-board departure");
            B& cell=board[(y-low)*W+(x-leftmost)];
            B c=cell;
            if(save)log[t-(U-tail)]=c;
            int letter=c&7;
            cell=letter+1;
            h=(h+((0x96>>letter)&1)*2+3)&3;
            x+=X[h];y+=Y[h];
        }
    };
    for(int i=0;i<8;++i)demand(((0x96>>i)&1)==(rule[i]=='R'),"rule encoding");
    for(ll t=T0;t<U-tail;t+=2000000000ll){
        advance(t,min<ll>(U-tail,t+2000000000ll),false);
        cerr<<"Through "<<min<ll>(U-tail,t+2000000000ll)<<" "<<x<<" "<<y<<" "<<h<<"\n";
    }
    advance(U-tail,U,true);
    auto end=check(argv[2],board,false);
    demand(end.t==U&&end.x==x&&end.y==y&&end.h==h&&end.hist==z.hist,"endpoint or history");
    ofstream raw(argv[3],ios::binary);raw.write((char*)log.data(),log.size());raw.close();
    demand(bool(raw),"tail write");
    cout<<"All "<<U-T0<<" steps and "<<board.size()<<" endpoint cells checked.\n";
}
