// Independent SW12-1 reader. No inclusion of simulation code.
// Count sites in each parity class at each raw value. Check global
// conservation laws and search the *outgoing* segment for long translations.
#include <zstd.h>
#include <zlib.h>
#include <fstream>
#include <iostream>
#include <string>
#include <map>
#include <vector>
#include <array>
#include <cassert>
#include <algorithm>
#include <cstdint>
using namespace std;
#ifdef NDEBUG
#error assertions required
#endif
using U=uint64_t;
using ByteT=unsigned char;
struct File {
    ifstream f;
    uint32_t crc=0;
    explicit File(const char* path):f(path,ios::binary){}
    void take(void* p,size_t n){
        assert(n<10000000);
        f.read(static_cast<char*>(p),n);assert(f);
        crc=crc32(crc,(Bytef*)p,n);
    }
    template<class T> T get(){T a;take(&a,sizeof(T));return a;}
};
int main(int argc,char**argv){
    assert(argc==3);
    string w=argv[1]; int m=int(w.size());
    File a(argv[2]); string id="SW12-1 "+w+"\n",s=id;
    a.take(s.data(),s.size());assert(s==id);
    U t=a.get<U>(),nd=a.get<U>();
    int x=a.get<int>(),y=a.get<int>(),d=a.get<int>(),lo=a.get<int>(),hi=a.get<int>(),bot=a.get<int>(),top=a.get<int>();
    a.get<int>(); // trailing structure padding
    U nch=a.get<U>();assert(nch<100000);
    string hist(nch,' ');a.take(hist.data(),hist.size());
    int b=hi-lo+1,h=top-bot+1;
    assert(t%4==0 && x%2==0 && y%2==0 && lo<=x && x<=hi && bot<=y && y<=top && b<=65536 && h<=65536);
    vector<ByteT> g(size_t(b)*h),z(ZSTD_compressBound(64*b));
    U C[4][9]={}; assert(m>=1 && m<=8);
    bool left=false,right=false,down=false,up=false;
    auto parity=[](int u,int v){return (v&1)?3-(u&1):(u&1);};
    for(int row=0;row<h;row+=64){
        U count=a.get<U>();assert(count<=z.size());a.take(z.data(),count);
        auto beg=g.data()+size_t(row)*b;
        int rows=min(64,h-row);
        assert(ZSTD_decompress(beg,size_t(rows)*b,z.data(),count)==size_t(rows)*b);
        for(int j=0;j<rows;++j){
            int v=bot+row+j;
            for(int i=0;i<b;++i){
                int u=lo+i,c=beg[j*b+i];assert(c<=m);
                C[parity(u,v)][c]++;
                if(c || (x==u && y==v)){
                    left|=u==lo;right|=u==hi;down|=v==bot;up|=v==top;
                }
            }
        }
    }
    uint32_t crc=a.crc; assert(a.get<uint32_t>()==crc && a.f.peek()==EOF);
    assert(left && right && down && up);
    U visited=0,R=0;
    for(int r=0;r<4;r++){
        U raw=0,rr=0;
        for(int c=1;c<=m;c++){
            visited+=C[r][c];raw+=c*C[r][c];
            rr+=count(w.begin(),w.begin()+c,'R')*C[r][c];
        }
        assert(t/4>=raw && (t/4-raw)%m==0);
        rr+=(t/4-raw)/m*count(w.begin(),w.end(),'R');
        R+=rr;
        cout<<r<<" "<<rr;
        for(int c=0;c<=m;c++)cout<<" "<<C[r][c];
        cout<<"\n";
    }
    assert(visited==nd && int((2*R-t)&3ULL)==d);
    auto index=[&](int u,int v){return size_t(v-bot)*b+u-lo;};
    visited+=!g[index(x,y)];
    map<pair<int,int>,ByteT> outside;
    const int N=2097152;
    vector<int> pi(N);
    vector<ByteT> trace(N);
    int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
    for(int i=0;i<N;i++){
        ByteT& c=(lo<=x&&x<=hi&&bot<=y&&y<=top)?g[index(x,y)]:outside[{x,y}];
        d=(d+(w[c%m]=='R'?1:3))%4;
        c=(c+1)%m; x+=dx[d];y+=dy[d];trace[i]=d;
        if(i){
            int k=pi[i-1];
            while(k && trace[i]!=trace[k])k=pi[k-1];
            pi[i]=k+int(trace[k]==trace[i]);
        }
    }
    cout<<w<<" "<<t<<" "<<visited<<" "<<R<<" "<<N-pi.back()<<" "<<x<<" "<<y<<" "<<d<<"\n"<<hist;
}
