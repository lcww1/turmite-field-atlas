// Count *all* writes to the next route's first-read cells from previous even arrival
// (inclusive) through odd arrival (exclusive). Positions include the starting cell.
#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using Tick=uint64_t;
constexpr int N=4096, O=N/2, M=N*N;
int site(int x,int y){
    if(abs(x)>=O-1 || abs(y)>=O-1)throw runtime_error("coordinate guard");
    return (y+O)*N+x+O;
}
struct Witness {int p,required,old; Tick count=0,first=0,last=0;};
int main(int argc,char**argv){
    if(argc!=4)return 1;
    string rule=argv[1];
    ifstream plans(argv[2]);ofstream ledger(argv[3]);
    vector<unsigned char> grid(M,0);
    vector<int> id(M,0);
    for(int k=0;k<N;k++)grid[k]=grid[M-1-k]=grid[k*N]=grid[k*N+N-1]=128;
    int dir[]={N,1,-N,-1},p=O*N+O,h=0,next[16]={},turn[16]={};
    for(int i=0;i<int(rule.size());i++){next[i]=(i+1)%rule.size();turn[i]=rule[i]=='R'?1:3;}
    Tick t=0,begin,stop;
    int s,n,x,y,d;
    vector<Witness> sites;
    auto advance=[&](Tick end){
        if(end<t)throw runtime_error("overlap");
        for(;t<end;++t){
            int c=grid[p];
            if(c>=16){
                if(c>=128)throw runtime_error("grid guard");
                auto &v=sites[id[p]];
                if(!v.count++)v.first=t;
                v.last=t;
            }
            h=(h+turn[c&15])&3;grid[p]=(c&16)|next[c&15];p+=dir[h];
        }
    };
    while(plans>>s>>begin>>stop>>x>>y>>d>>n){
        advance(begin);
        sites.clear();
        for(int k=0;k<n;k++){
            int a,b,c;plans>>a>>b>>c;
            int q=site(a,b);id[q]=k;sites.push_back({q,c,grid[q]});grid[q]|=16;
        }
        advance(stop);
        if(p!=site(x,y)||h!=d)throw runtime_error("odd pose");
        int diff=0,touched=0;
        Tick count=0;
        bool atStart=false,beforeEnd=false;
        for(auto &v:sites){
            grid[v.p]&=15;
            if(grid[v.p]!=v.required || (v.old+v.count)%rule.size()!=v.required)throw runtime_error("initial colour evidence");
            diff+=v.old!=v.required;
            if(v.count){touched++;count+=v.count;atStart|=v.first==begin;beforeEnd|=v.last==stop-2;}
        }
        ledger<<s<<','<<sites.size()<<','<<diff<<','<<touched<<','<<count<<','<<atStart<<','<<beforeEnd<<'\n';
    }
    if(!plans.eof()||!ledger)return 2;
}
