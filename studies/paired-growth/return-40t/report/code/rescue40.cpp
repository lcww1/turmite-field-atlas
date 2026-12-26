// Invert an edited walk by crossing the same inner square along the actual
// inner path whenever the two incoming poses agree. Clocks may differ.
// Binary input is little endian. A negative outer budget is a contradiction.
// Failure to align at the cut is inconclusive.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
#include <algorithm>
#include <vector>
using I=std::int64_t;
constexpr int W=132,N=W*152,step[]={W,1,-W,-1};
I g[N],a[N],r[N],u[N],rem[N][4];
bool outside[N];
struct Excursion{I t;int j,h;I end;int i,k;};
void need(bool b){if(!b)throw std::runtime_error("invalid shell input");}
template<typename T>T get(){T v;need(std::fread(&v,sizeof v,1,stdin)==1);return v;}
int main(){
    int radius=get<int>();
    I begin=get<I>(),end=get<I>();
    std::vector<Excursion> w(get<unsigned>());
    for(auto &z:w){
        z={get<I>(),get<uint16_t>(),get<uint8_t>(),get<I>(),get<uint16_t>(),get<uint8_t>()};
        need(z.t<z.end && z.end<=end && z.t>=begin && z.i<N && z.j<N && z.h<4 && z.k<4);
    }
    need(std::fread(g,8,N,stdin)==N);
    int id;
    for(int sample=0;std::fread(&id,4,1,stdin)==1;++sample){
        I stop=get<I>();need(std::fread(a,8,N,stdin)==N);
        I shift=0,work=0,changes=0,groups=0;
        for(int j=0;j<N;++j){
            I n=a[j];
            int x=j%W-55,y=j/W-76;
            outside[j]=std::max({abs(x),y,-1-y})>=radius;
            int h=(x+y+200)&1;
            I west=(x==-55?0:r[j-1]),south=(y==-76?0:u[j-W]);
            r[j]=n-west;u[j]=n-south;
            I i=h?west:south,o=h?south:r[j];
            I left=n/10*4+std::clamp<I>(n%10-1,0,4);
            need((i+left-o)%2==0);
            I l=(i+left-o)/2;
            auto &b=rem[j];b[h]=l;b[h+1]=i-l;b[h+2]=left-l;b[(h+3)&3]=n-i-left+l;
            for(int k=0;k<4;k++)need(b[k]>=0);
        }
        auto record=[&](const char* test,I t,I base,int j,int h,int c,I balance){
            std::printf("%d,%s,%lld,%lld,%lld,%lld,%lld,%lld,%d,%d,%d,%d,%lld\n",id,test,
                (long long)t,(long long)base,(long long)shift,(long long)work,(long long)groups,
                (long long)changes,j%W-55,j/W-76,h,c,(long long)balance);
        };
        bool ok=true;
        I previous=end;
        for(auto it=w.rbegin();it!=w.rend();++it){
            const auto &z=*it;
            need(previous>=z.end && outside[z.j]&&!outside[z.i]);
            previous=z.t;
            int j=z.i,h=z.k;I t=z.end+shift;
            if(z.end==stop){
                char file[100];std::snprintf(file,sizeof(file),"work/rejoin/%d.alt",id);
                auto f=std::fopen(file,"wb");I header[]={t,j,h,z.end};
                need(f && std::fwrite(header,8,4,f)==4 && std::fwrite(a,8,N,f)==N);
                std::fclose(f);
            }
            while(true){
                int p=j-step[h];
                need(p>=0 && p<N && (!(h&1)||p/W==j/W));
                if(!outside[p])break;
                j=p;--t;++work;
                if(!a[j]){record("empty",t,z.end,j,h,-1,0);ok=false;break;}
                int c=(--a[j])%10;int R=c==0||c>=5;
                h=(h+(R?3:1))&3;
                I v=--rem[j][(h+R)&3];
                if(v<0){record("transition",t,z.end,j,h,c,v);ok=false;break;}
                if(j/W==76 && j%W!=55 && h==0){record("north",t,z.end,j,h,c,v);ok=false;break;}
            }
            if(!ok)break;
            if(j!=z.j||h!=z.h){record("unaligned",t,z.end,j,h,-1,0);ok=false;break;}
            if(t-z.t!=shift)++changes;
            shift=t-z.t;++groups;
            if(!sample)need(!shift);
        }
        if(ok){
            if(!sample)for(int j=0;j<N;++j)if(outside[j])need(a[j]==g[j]);
            record("open",begin+shift,begin,0,0,-1,0);
        }
        need(sample||ok);
    }
}
