// Separate confirmation, row-major, visited-zero stored as 1, heading by
// rotating vectors. Clock and coordinates use the same convention as replay.
#include <cstdio>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <string>
using namespace std;
int main(int argc,char**argv){
  assert(argc==2);
  string w(argv[1]);assert(w.size()==21 && w.find_first_not_of("LR")==string::npos);
  constexpr int R=27700,N=2*R+1;
  auto grid=(uint8_t*)calloc(size_t(N)*N,1);assert(grid);
  int x=0,y=0,a=0,b=1,mx=0,Mx=0,my=0,My=0;
  long long area=1;
  puts("event,clock,area,x,y,heading");
  for(long long t=1;t<=7000000000LL;t++){
    auto &s=grid[size_t(y+R)*N+x+R];
    int c=s?s-1:0;
    s=(c==20?1:c+2);
    int u=(w[c]=='L'?-b:b);b=(w[c]=='L'?a:-a);a=u;
    x+=a;y+=b;
    bool discover=!grid[size_t(y+R)*N+x+R];
    area+=discover;
    auto report=[&](const char* event){printf("%s,%lld,%lld,%d,%d,%d\n",event,t,area,x,y,b>0?0:a>0?1:b<0?2:3);};
    if(x> Mx||x<mx||y>My||y<my){
      assert(discover);
      report("edge");
      if(x>Mx)Mx=x;
      if(y>My)My=y;
      if(x<mx)mx=x;
      if(y<my)my=y;
    }
    if(t%100000000==0)report("pose");
    if(t==7000000000LL||abs(x)==R||abs(y)==R){report("end");break;}
  }
  free(grid);
}
