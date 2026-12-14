// Two interleaved walks. The pair is fixed before the extension.
// Cell encoding shares the early assay's turn-parity trick. The census used
// ordinary turn tables and a different visited marker and coordinate layout.
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

using namespace std;
using Clock = long long;
using Byte = unsigned char;
constexpr int B=13, S=1<<B, O=S/2, V=S*S;
constexpr Clock target=1000000000000LL;
constexpr int origin=O*S+O;

struct Lane {
    string word;
    vector<Byte> at;
    Byte change[256]{};
    int xmin=0, xmax=0, ymin=0, ymax=0, side=1, area=1;
    ofstream samples, events;
    Lane(const string& w,const string& dir):
        word(w), at(V,128), samples(dir+"/"+w+".states.csv"),
        events(dir+"/"+w+".arrivals.csv"){
        if(w.size()!=11||w[0]!='L'||!samples||!events)throw runtime_error("initialization");
        for(int i=0;i<256;i++){
            int c=((i&15)+1)%int(w.size());
            change[i]=16|c|(w[c]=='L'?128:0);
        }
        at[origin]=144;
        for(auto f:{&samples,&events})*f<<"t,side,area,x,y,h,xmin,xmax,ymin,ymax\n";
        record(events,0,origin,0);
    }
    static int X(int p){return (p&(S-1))-O;}
    static int Y(int p){return (p>>B)-O;}
    void record(ofstream& f,Clock t,int p,int h){
        f<<t<<','<<side<<','<<area<<','<<X(p)<<','<<Y(p)<<','<<h
         <<','<<xmin<<','<<xmax<<','<<ymin<<','<<ymax<<'\n';
        if(!f)throw runtime_error("writer");
    }
    __attribute__((noinline)) void touch(Clock t,int p,int h){
        int x=X(p),y=Y(p);
        if(abs(x)>=O-1||abs(y)>=O-1){
            cerr<<"Plane guard at "<<word<<" "<<t<<' '<<x<<' '<<y<<"\n";
            throw runtime_error("plane guard");
        }
        ++area;
        xmin=min(x,xmin);xmax=max(x,xmax);ymin=min(y,ymin);ymax=max(y,ymax);
        int s=1+max(xmax-xmin,ymax-ymin);
        if(s>side){
            if(s!=side+1)throw runtime_error("skipped side");
            side=s;
            record(events,t,p,h);
        }
    }
    void sample(Clock t,int p,int f){
        int h=2*(f>>7);
        if(!(at[p]&16)){touch(t,p,h);at[p]|=16;}
        record(samples,t,p,h);
        samples.flush();events.flush();
        if(!samples||!events)throw runtime_error("flush");
    }
};
int main(int argc,char** argv)try{
    if(argc!=2)throw runtime_error("pair WORK");
    Lane a("LLLLRLLRLLL",argv[1]),b("LLLRLLRLLLL",argv[1]);
    int ia=origin,ib=origin,fa=0,fb=0;
    Byte *A=a.at.data(),*Bv=b.at.data();
    Clock t=0;
    auto start=chrono::steady_clock::now();
    for(Clock decade=1000000;decade<=target;decade*=10){
        for(int n=100;n<=(decade==target?100:999);n++){
            Clock stop=n*(decade/100);
            for(;t<stop;t+=4){
                #define STEP(k,d) {int u=A[ia],v=Bv[ib]; \
                  if(__builtin_expect(!(u&16),false))a.touch(t+k,ia,k^(2*(fa>>7))); \
                  if(__builtin_expect(!(v&16),false))b.touch(t+k,ib,k^(2*(fb>>7))); \
                  A[ia]=a.change[u];Bv[ib]=b.change[v];fa^=u;fb^=v; \
                  ia+=(d)*(1-2*(fa>>7));ib+=(d)*(1-2*(fb>>7));}
                STEP(0,1)
                STEP(1,-S)
                STEP(2,-1)
                STEP(3,S)
                #undef STEP
            }
            if(t!=stop)throw runtime_error("sample clock");
            a.sample(t,ia,fa);b.sample(t,ib,fb);
            if(n%100==0){
                double elapsed=chrono::duration<double>(chrono::steady_clock::now()-start).count();
                cout<<t<<' '<<a.side<<' '<<b.side<<' '<<elapsed<<endl;
            }
        }
    }
    if(t!=target)throw runtime_error("end clock");
    return 0;
}catch(const exception& e){cerr<<e.what()<<'\n';return 1;}
