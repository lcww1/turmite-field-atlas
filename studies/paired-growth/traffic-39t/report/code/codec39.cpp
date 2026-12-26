// Store one exit label and one interior gap per excursion. In reverse order
// the measured outer counts determine the length and entry pose independently.
#include <cstdio>
#include <cstdint>
#include <cstring>
#include <vector>
#include <algorithm>
#include <stdexcept>
using I=int64_t;
constexpr int W=132,N=20064,dx[]={0,1,0,-1},dy[]={1,0,-1,0};
#pragma pack(push,1)
struct Arc{I t;uint16_t j;uint8_t h;I end;uint16_t i;uint8_t k;};
#pragma pack(pop)
void need(bool b){if(!b)throw std::runtime_error("contact codec");}
template<class T>T get(){T x;need(fread(&x,sizeof x,1,stdin)==1);return x;}
I base[N],g[N];
bool outer[N];
int main(int argc,char **argv){
    need(argc==2);bool enc=!std::strcmp(argv[1],"pack");
    int r=get<int>();I start=get<I>(),end=get<I>();
    std::vector<Arc> a(get<unsigned>());
    need(fread(base,8,N,stdin)==N && fread(g,8,N,stdin)==N);
    if(enc)need(fread(a.data(),22,a.size(),stdin)==a.size());
    for(int j=0;j<N;++j)outer[j]=std::max({abs(j%W-55),j/W-76,75-j/W})>=r;
    for(auto it=a.rbegin();it!=a.rend();++it){
        Arc &z=*it;
        if(enc){
            int k=z.k,t=k%2?z.i/W-76+r:z.i%W-55+r-1;
            need(k<4 && t>=0 && t<2*r && end>=z.end);
            putchar(2*r*k+t);
            I gap=end-z.end;
            while(gap>=128){putchar(128+(gap&127));gap>>=7;}
            putchar(gap);
        }else{
            int b=get<uint8_t>();z.k=b/(2*r);int t=b%(2*r);need(z.k<4);
            int x=(z.k%2?(1-r)*dx[z.k]:t-r+1);
            int y=(z.k%2?t-r:(z.k==0?-r:r-1));
            z.i=x+55+W*(y+76);
            I gap=0;int d=0;
            for(;;){
                int c=get<uint8_t>();need(d<56);
                gap+=I(c&127)<<d;
                if(c<128)break;
                d+=7;
            }
            z.end=end-gap;
        }
        need(z.i<N && !outer[z.i]);
        int x=z.i%W-55,y=z.i/W-76,h=z.k;
        I t=z.end;int j=z.i;
        while(true){
            int u=x-dx[h],v=y-dy[h];
            need(-55<=u&&u<=76&&-76<=v&&v<=75);
            int k=u+55+W*(v+76);
            if(!outer[k])break;
            x=u;y=v;j=k;need(g[j]>0);--t;
            h=(h+("RLLLLRRRRR"[(--g[j])%10]=='R'?3:1))%4;
        }
        need(t<z.end && t>=start);
        if(enc)need(t==z.t && j==z.j && h==z.h);
        else{z.t=t;z.j=j;z.h=h;}
        end=t;
    }
    for(int j=0;j<N;++j)if(outer[j])need(g[j]==base[j]);
    need(getchar()==EOF);
    if(!enc)need(fwrite(a.data(),22,a.size(),stdout)==a.size());
}
