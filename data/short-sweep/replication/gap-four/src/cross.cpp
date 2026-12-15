// Second blank implementation. No path fixed except for the entered rule.
// Each independent walker maintains its own cell values, counts and even snapshot.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <memory>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
#include <stdexcept>
using namespace std;
using Tick=long long;
using Byte=unsigned char;
constexpr int O=1024,N=O*2,V=N*N;
constexpr int jump[4]={N,1,-N,-1};
constexpr Tick fit=10000000000LL;
constexpr char alphabet[]="0123456789ABCDEF";
void demand(bool b,const string& why){if(!b)throw runtime_error(why);}
int X(int p){return p%N-O;}
int Y(int p){return p/N-O;}
void inside(int p){
    if(p<N||p>=V-N||p%N==0||p%N==N-1)throw runtime_error("crossing grid limit");
}
struct Arrays {
    Byte at=0;
    Tick written=0;
};
struct Study{
    string word;
    const int d;
    const Tick horizon;
    int p=O*N+O,h=0,recent[2]={p,p},x0=0,x1=0,y0=0,y1=0,side=1;
    int area=1;
    int turn[16]={};Byte change[16]={};
    vector<Arrays> g;
    vector<Tick> even;
    vector<int> counted;
    vector<Byte> trial;
    ofstream log,sample;
    Study(string w,string dir,int predicted,Tick final):
        word(w),d(predicted),horizon(final),g(V),even(V),counted(V),trial(V),
        log(dir+"/"+word+".csv"),sample(dir+"/"+word+".samples"){
        demand(!w.empty()&&w[0]=='L'&&w.find_first_not_of("LR")==string::npos&&w.size()<=15,"rule");
        for(size_t i=0;i<=w.size();i++){
            int j=i?i-1:0;
            turn[i]=w[j]=='L'?3:1;change[i]=1+(j+1)%w.size();
        }
        g[p].at=1;
        log<<"side,t,x,y,h,xmin,xmax,ymin,ymax,area,px,py,trace,deltas,projected,changes\n";
    }
    // Projection axes are fixed by the incoming heading, with no search over rotations.
    void demand_field(){
        int n=side/2,a=n-2*d,ex=jump[(h+1)&3],ey=jump[h];
        string colours;
        vector<Tick> counts;
        auto add=[&](int x,int y){
            demand(abs(X(p)+x-a)<N&&abs(Y(p)+y-n)<N,"offset");
            int v=p+ex*(x-a)+ey*(y-n);
            inside(v);
            int tx=X(p)+(h==0?x-a:h==1?y-n:h==2?a-x:n-y);
            int ty=Y(p)+(h==0?y-n:h==1?a-x:h==2?n-y:x-a);
            demand(X(v)==tx&&Y(v)==ty,"predicted support outside board");
            int c=g[v].at?g[v].at-1:0;
            demand(g[v].written%word.size()==size_t(c),"count residue");
            colours+=alphabet[c];counts.push_back(g[v].written-even[v]);
        };
        for(int x=-n-1;x<=a;x++)add(x,n);
        for(int x=-n;x<a;x++)add(x,n-1);
        for(int y=-n;y<n;y++)add(-n-1,y);
        for(int y=-n;y<=n-2;y++)add(-n,y);
        demand(colours.size()==size_t(4*side-4*d-3),"strip cardinality");
        log<<colours<<',';
        for(size_t i=0;i<counts.size();i++){if(i)log<<' ';log<<counts[i];}
    }
    // A separate overlay walks the observed crossing without altering the physical state.
    void event(Tick t){
        inside(p);++area;
        int x=X(p),y=Y(p);
        x0=min(x,x0);x1=max(x,x1);y0=min(y,y0);y1=max(y,y1);
        int size=1+max(x1-x0,y1-y0);
        if(size==side)return;
        demand(size==side+1,"skipped side");side=size;
        log<<side<<','<<t<<','<<x<<','<<y<<','<<h<<','<<x0<<','<<x1<<','<<y0<<','<<y1<<','<<area<<',';
        if(side%2==0){
            for(int j=y0;j<=y1;j++)for(int i=x0;i<=x1;i++){
                int v=(j+O)*N+i+O;even[v]=g[v].written;
            }
        }
        if(side<21||!(side&1)){log<<",,,,,\n";return;}
        int before=recent[t&1];
        log<<X(before)<<','<<Y(before)<<',';
        int end=int(min<Tick>(8*side+64,horizon-t));
        vector<int> indices;vector<Tick> diffs;string trace;
        int q=p,dir=h,l=x0,r=x1,b=y0,u=y1;bool live=true;
        for(int j=0;j<end;j++){
            inside(q);
            int c=trial[q]?trial[q]:g[q].at;
            if(live&&counted[q]!=side){
                counted[q]=side;diffs.push_back(g[q].written-even[q]);
                demand(g[q].written%word.size()==size_t(c?c-1:0),"first-read residue");
            }
            trace+=alphabet[c?c-1:0];
            trial[q]=change[c];indices.push_back(q);
            dir=(dir+turn[c])&3;q+=jump[dir];
            l=min(l,X(q));r=max(r,X(q));b=min(b,Y(q));u=max(u,Y(q));
            if(1+max(r-l,u-b)>side)live=false;
        }
        for(int q:indices)trial[q]=0;
        log<<trace<<',';
        for(size_t i=0;i<diffs.size();i++){if(i)log<<' ';log<<diffs[i];}
        log<<',';
        if(d>0&&t>fit&&d<side/2)demand_field();
        else log<<',';
        log<<'\n';
    }
    inline void step(Tick t){
        auto& cell=g[p];int z=cell.at;
        if(__builtin_expect(z==0,0))event(t);
        recent[t&1]=p;
        cell.at=change[z];cell.written++;
        h=(h+turn[z])&3;p+=jump[h];
    }
    void flush(Tick t){
        if(!g[p].at){event(t);g[p].at=1;}
        sample<<t<<' '<<area<<' '<<x1-x0+1<<' '<<y1-y0+1<<' '<<X(p)<<' '<<Y(p)<<' '<<h<<' '<<x0<<' '<<x1<<' '<<y0<<' '<<y1<<'\n';
        log.flush();sample.flush();demand(log.good()&&sample.good(),"output");
    }
};
template<int K> void run(Study** s,Tick stop){
    Tick t=0;
    for(Tick end=1000000;end<=stop;end*=10){
        for(;t<end;t++){
            #pragma clang loop unroll(full)
            for(int k=0;k<K;k++)s[k]->step(t);
        }
        for(int k=0;k<K;k++)s[k]->flush(t);
    }
    demand(t==stop,"clock");
}
int main(int argc,char**argv)try{
    demand(argc==5||argc==7||argc==9,"cross DIR FINAL_CLOCK WORD D [WORD D...]");
    Tick stop=stoll(argv[2]);vector<unique_ptr<Study>> all;Study* group[3];
    for(int i=3;i<argc;i+=2){
        all.emplace_back(make_unique<Study>(argv[i],argv[1],stoi(argv[i+1]),stop));group[(i-3)/2]=all.back().get();
    }
    if(all.size()==1)run<1>(group,stop);else if(all.size()==2)run<2>(group,stop);else run<3>(group,stop);
    return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
