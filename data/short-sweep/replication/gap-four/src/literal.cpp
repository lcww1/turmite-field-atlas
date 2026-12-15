// Literal individual move checker for small positions. Includes every first arrival at an extent.
#include <vector>
#include <string>
#include <iostream>
#include <fstream>
#include <cstdint>
#include <cstdlib>
using namespace std;
using I=uint64_t;
int main(int argc,char**argv){
 if(argc<5)return 1;
 constexpr int N=1024;
 string word=argv[1], base=argv[2];
 I stop=stoull(argv[3]);int p=0,q=N/2+N*N/2, d=0;
 vector<I> f(N*N);
 int walk[]={N,1,-N,-1}; int l=0,r=0,b=0,u=0;
 vector<I> targets;for(int i=4;i<argc;i++)targets.push_back(stoull(argv[i]));
 for(I t=0;t<=stop;t++){
  int x=q%N-N/2,y=q/N-N/2;
  if(abs(x)>N/2-2||abs(y)>N/2-2)return 2;
  l=min(l,x);r=max(r,x);b=min(b,y);u=max(u,y);
  for(I target:targets)if(t==target){
   ofstream state(base+"."+to_string(t));
   if(!state)return 3;
   state<<t<<" "<<x<<" "<<y<<" "<<d<<" "<<l<<" "<<r<<" "<<b<<" "<<u<<"\n";
   for(int j=0;j<N*N;j++)if(f[j])state<<j%N-N/2<<" "<<j/N-N/2<<" "<<f[j]<<"\n";
  }
  if(t==stop)break;
  auto& v=f[q];
  d=(d+(word[(v++)%word.size()]=='L'?3:1))%4;
  q+=walk[d];
 }
}
