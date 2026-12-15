// Blank-clockwise replay and post-budget search. Each macro ends at a right turn.
// Four consecutive left turns revisit the start in the incoming heading.
// Internal offsets increase north and east. Every count is an unreduced departure count.
#include <array>
#include <vector>
#include <string>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <algorithm>
#include <chrono>
#include <stdexcept>
using namespace std;
using N=long long;
constexpr int width=512,origin=width*256+256;
constexpr int delta[4]={width,1,-width,-1};
static N board[width*width];
static int east(int p){return p%width-256;}
static int north(int p){return p/width-256;}
template<int n> int run(string base,N limit){
 auto launch=chrono::steady_clock::now();
 N rights=0, t=0, visited=0;
 int p=origin,d=0;
 ofstream added(base+".new"), checks(base+".checks"), states(base+".state");
 if(!added||!states||!checks) throw runtime_error("output");
 auto report=[&](bool save){
    int l=east(p),r=l,b=north(p),u=b;
    N marks=0,sum=0;
    if(save)states<<rights<<" "<<t<<" "<<east(p)<<" "<<north(p)<<" "<<d<<" "<<visited<<'\n';
    for(int j=0;j<width*width;++j)if(board[j]){
        l=min(l,east(j));r=max(r,east(j));b=min(b,north(j));u=max(u,north(j));
        ++marks;sum+=board[j];
        if(save)states<<east(j)<<" "<<north(j)<<" "<<board[j]<<"\n";
    }
    if(sum!=t||marks!=visited)throw runtime_error("summary");
    checks<<rights<<','<<t<<','<<marks+!board[p]<<','<<east(p)<<','<<north(p)<<','<<d<<','<<l<<','<<r<<','<<b<<','<<u<<','<<board[origin]<<','<<chrono::duration<double>(chrono::steady_clock::now()-launch).count()<<endl;
    added.flush();states.flush();
 };
 auto wait=[](N a){
    int k=int(a%n);
    return k<=1?1-k:k<=n-2?n-2-k:n+1-k;
 };
 auto checkpoint=[&](N target){
    if(rights<1000000000)return rights*10;
    return rights+1000000000;
 };
 N next=10;report(true);
 while(rights<limit){
    if((unsigned)(east(p)+248)>=497||north(p)<-248||north(p)>248||north(p)>=130) break;
    int step=delta[d],left=delta[(d+3)&3];
    int z[]={p,p+left,p+left-step,p-step};
    N a=board[z[0]],b=board[z[1]],c=board[z[2]],e=board[z[3]];
    int k=min(min(4*wait(a),4*wait(b)+1),min(4*wait(c)+2,4*wait(e)+3));
    int j=k&3, rounds=k/4;
    if(__builtin_expect(min(min(a,b),min(c,e))==0,0)){
       for(int i=0;i<=min(3,k);i++) if(!board[z[i]]){
          ++visited;
          added<<visited<<','<<t+i<<','<<rights<<','<<east(z[i])<<','<<north(z[i])<<','<<((d+4-i)&3)<<'\n';
       }
    }
    board[z[0]]=a+rounds+1;
    board[z[1]]=b+rounds+(j>=1);
    board[z[2]]=c+rounds+(j>=2);
    board[z[3]]=e+rounds+(j>=3);
    t+=k+1;
    d=(d+5-j)&3;
    p=z[j]+delta[d];
    ++rights;
    if(__builtin_expect(rights==next,0)){
      report(true);
      next=checkpoint(rights);
    }
    if(n==23 && rights>180000000000LL && (visited>1858||!board[p]))break;
 }
 report(true);
 if(!added||!states||!checks)throw runtime_error("write");
 return 0;
}
int main(int argc,char**argv){
 if(argc!=4) return 1;
 auto l=stoll(argv[3]);
 switch(stoi(argv[1])){
  case 22:return run<22>(argv[2],l);
  case 23:return run<23>(argv[2],l);
  case 24:return run<24>(argv[2],l);
 }
 return 2;
}
