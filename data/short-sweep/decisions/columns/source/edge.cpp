// Blank walk in half-turned frame, south heading. Blocked row-major storage.
// Label 0 means virgin. Positive labels are the local departure count modulo N,
// represented in 1,...,N. Reconstruct the read as label % N.
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#include <algorithm>
#include <cassert>
#include <memory>
#include <stdexcept>
using I=long long;
constexpr int lim=64000;
struct Scan{
    int x=0,lowx=0,lowy=0,highy=0,fminx=0,fminy=0,fmaxy=0;
    I t=0,peak=0,low=0,newfront=0,last=0,size=0,topcount=0,rights=0,far=0;
    bool capture=false;
    std::vector<unsigned char> trace;
    void reset(int X,int Y,I T,I A,bool take){
        x=lowx=fminx=X;lowy=highy=fminy=fmaxy=Y;t=T;size=A;capture=take;
        newfront=peak=low=last=topcount=rights=far=0;
        trace.clear();
    }
    void collect(int X,int Y,I T,unsigned char v,bool right){
        if(capture) trace.push_back(v);
        lowx=std::min(lowx,X);
        if(Y<lowy){lowy=Y;low=T-t;}
        if(Y>highy){highy=Y;peak=T-t;}
        rights+=right;
        topcount+=X==x;
        if(!v){
            newfront+=X==x;
            fminx=std::min(fminx,X);
            fminy=std::min(fminy,Y);fmaxy=std::max(fmaxy,Y);
            last=T-t;
        }
    }
    void dump(I T,I A,FILE* log,FILE* raw){
        std::fprintf(log,"%d,%lld,%lld,%d,%d,%d,%lld,%lld,%d,%d,%d,%lld,%lld,%lld,%lld,%d\n",x,T-t,A-size,lowx,lowy,highy,peak,low,fminx,fminy,fmaxy,newfront,topcount,last,rights,(int)capture);
        if(capture){
            assert((I)trace.size()==T-t);
            if(fwrite(trace.data(),1,trace.size(),raw)!=trace.size()) throw std::runtime_error("trace");
        }
    }
};
int main(int argc,char**argv){
    if(argc!=4)return 1;
    int N=std::atoi(argv[1]),goal=std::atoi(argv[2]);
    std::string prefix=argv[3];
    FILE *out=fopen((prefix+".csv").c_str(),"w"), *log=fopen((prefix+"-stats.csv").c_str(),"w"),
         *raw=fopen((prefix+".bin").c_str(),"wb");
    if(!out||!log||!raw) return 2;
    std::string w="LLRLRRLLLRLLLLLLLLL"; if(N==20)w+='L';assert((int)w.size()==N);
    int sign[22]={},next[22]={};
    for(int i=0;i<=N;i++){sign[i]=w[i%N]=='R'?1:-1;next[i]=i%N+1;}
    constexpr I W=131072,H=W/2;
    unsigned char *g=(unsigned char*)std::calloc(W*W,1); if(!g)return 4;
    int x=0,y=0,h=2;
    I visited=0;
    std::fprintf(out,"column,clock,start_y,visited,heading\n");
    std::fprintf(log,"x,steps,gain,xmin,ymin,ymax,peak_t,low_t,fxmin,fymin,fymax,front_fresh,front_steps,last_fresh,rights,captured\n");
    Scan a; a.reset(0,0,0,1,N==20);
    for(I t=0;;t++){
        if(abs(x)>lim||abs(y)>lim||visited>3900000000LL||t>55000000000LL){
            std::fprintf(stderr,"Censor %lld %d %d %lld\n",t,x,y,visited);return 3;
        }
        I X=x+H,Y=y+H;
        I ix=(((Y>>7)*1024+(X>>7))<<14)+((Y&127)<<7)+(X&127);
        auto &cell=g[ix];
        if(x>a.x){
            assert(x==a.x+1&&cell==0);
            std::fprintf(out,"%d,%lld,%d,%lld,%d\n",x,t,y,visited+1,h);
            a.dump(t,visited+1,log,raw);
            if(x==goal)break;
            if(x%5000==0){std::fflush(out);std::fflush(log);std::fflush(raw);}
            bool take=N==20?x<1300:(x<=512||x%5000<=2||abs(x-11281)<=2||abs(x-24668)<=2||x>=59996);
            a.reset(x,y,t,visited+1,take);
        }
        int s=sign[cell];
        a.collect(x,y,t,cell,s>0);
        visited+=cell==0;
        cell=next[cell];
        h=(h+s+4)%4;
        const int vec[4]={0,1,0,-1};
        x+=vec[h];y+=vec[(h+1)&3];
    }
    if(fclose(raw)||fclose(log)||fclose(out)) return 5;
    std::free(g);
}

