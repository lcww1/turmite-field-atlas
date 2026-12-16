// Independent, scalar verification of adjacent checkpoints in the slow run.
// Board axes are transposed. North decrements the inner array index.
// All emitted clocks are arrival times (before that site's first departure).
#include <zstd.h>
#include <zlib.h>
#include <cstdint>
#include <cassert>
#include <iostream>
#include <fstream>
#include <string>
#include <iterator>
#include <vector>
#include <cstring>
using namespace std;
#ifdef NDEBUG
#error Enable assertions
#endif
using U=unsigned long long;
const string word="LLRLRRLLLLLLLLLLLR";
constexpr int W=2048,H=W/2;
int indexof(int x,int y){return W*(x+H)+H-y;}
int X(int p){return p/W-H;}
int Y(int p){return H-p%W;}
struct Board{
    vector<unsigned char>a=vector<unsigned char>(W*W);
    int d=0,p=indexof(0,0);
    U t=0,n=0;
    void load(string path){
        if(path=="-")return;
        ifstream f(path,ios::binary);
        assert(f);
        string s((istreambuf_iterator<char>(f)),{});
        string id="SW12-1 "+word+"\n";
        assert(s.compare(0,id.size(),id)==0);
        size_t offset=id.size();
        auto read=[&](int count){
            assert(count<=8&&offset+count<=s.size());
            U z=0;
            for(int i=0;i<count;i++)z|=U((unsigned char)s[offset++])<<(8*i);
            return z;
        };
        auto i32=[&](){return int(int32_t(read(4)));};
        t=read(8);n=read(8);
        int x=i32(),y=i32();d=i32();p=indexof(x,y);
        int l=i32(),r=i32(),b=i32(),u=i32();read(4);
        assert(l<=x&&x<=r&&b<=y&&y<=u&&l>-H&&r<H&&b>-H&&u<H&&0<=d&&d<=3);
        U len=read(8);offset+=len;
        string text=s.substr(offset-len,len);int w=r-l+1;
        vector<unsigned char> strip(w*64);
        U m=0;
        int xmin=x,xmax=x,ymin=y,ymax=y;
        for(int y0=b;y0<=u;y0+=64){
            size_t k=read(8);assert(offset+k<s.size());
            int height=min(64,u-y0+1);
            assert(ZSTD_decompress(strip.data(),strip.size(),s.data()+offset,k)==size_t(w*height));
            offset+=k;
            for(int j=0;j<height;j++)for(int i=l;i<=r;i++){
                unsigned c=strip[j*w+i-l];assert(c<=word.size());
                a[indexof(i,j+y0)]=c;
                if(c){
                    ++m;
                    xmin=min(xmin,i);xmax=max(xmax,i);ymin=min(ymin,j+y0);ymax=max(ymax,j+y0);
                }
            }
        }
        U crc=crc32(0,(const Bytef*)s.data(),offset);
        assert(m==n&&xmin==l&&xmax==r&&ymin==b&&ymax==u);
        assert(read(4)==crc&&offset==s.size());
    }
};
int main(int argc,char**argv){
    assert(argc==4&&word.size()==18);
    Board s,e;s.load(argv[1]);e.load(argv[2]);
    assert(e.t>s.t&&e.t-s.t<=10000000000ULL);
    ofstream log(argv[3]);
    constexpr int jump[4]={-1,W,1,-W};
    int p=s.p,d=s.d;
    unsigned char* a=s.a.data();
    U n=s.n;
    for(U t=s.t;t<e.t;t++){
        unsigned c=a[p];
        if(c==0){
            assert(abs(X(p))<H-1&&abs(Y(p))<H-1);
            ++n;log<<n<<','<<t<<','<<X(p)<<','<<Y(p)<<','<<d<<'\n';
        }else if(c==18)c=0;
        a[p]=c+1;
        d=(d+(word[c]=='R'?1:3))&3;
        p+=jump[d];
    }
    assert(n==e.n&&p==e.p&&d==e.d&&s.a==e.a);
    log.close();assert(log.good());
    cout<<s.t<<','<<e.t<<','<<n+(!a[p])<<','<<X(p)<<','<<Y(p)<<','<<d<<','<<int(a[p]==0)<<"\n";
}
