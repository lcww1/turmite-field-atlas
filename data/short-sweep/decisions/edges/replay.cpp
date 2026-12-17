// Retain ever-departed in the code (0 virgin, 1..21 have departed).
#include <cassert>
#include <cstdint>
#include <string>
#include <cstdio>
#include <cstdlib>
using namespace std;
int main(int argc,char**argv){
  assert(argc==2);
  string w=argv[1];assert(w.size()==21&&w.find_first_not_of("LR")==string::npos);
  constexpr int R=24000, N=R*2+1;
  auto f=(unsigned char*)calloc(size_t(N)*N,1);assert(f);
  const int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
  int x=0,y=0,h=0,peak[4]={};long long a=1;bool next=false;
  size_t z=size_t(R)*N+R;
  printf("event,clock,area,x,y,heading\n");
  for(long long t=1;t<=5000000000LL;t++){
    auto &u=f[z];int c=u%21;
    u=c+1;h=(h+(w[c]=='R'?1:3))%4;x+=dx[h];y+=dy[h];
    z+=dx[h]*N+dy[h];
    const bool fresh=!f[z];a+=fresh;
    auto report=[&](const char *kind){printf("%s,%lld,%lld,%d,%d,%d\n",kind,t,a,x,y,h);};
    if(t>4000000000LL&&!next&&fresh){report("discovery");next=true;}
    int d=x*dx[h]+y*dy[h];
    if(d>peak[h]){
      assert(fresh);
      peak[h]=d;report("edge");
    }
    if(t%100000000==0)report("pose");
    if(d>=R || t==5000000000LL){report("end");break;}
  }
  free(f);
}
