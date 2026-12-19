// Standalone short walk in a full array, no recycling.
// Emits all eight initial colours and every contact with the box,
// including each entry and exit pose, in uncompressed chronological order.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <string>
using namespace std;
static constexpr int N=8192, G=N+128, A=G+128, L=2*G;
static unsigned char b[L][A];
static constexpr int turnx[4]={0,1,0,-1},turny[4]={1,0,-1,0};
static constexpr const char *w="LLRLRRLLLRLLLLLLLLL", *heading="NESW";
static constexpr int off[6]={97,221,101,205,85,165};
static void insist(bool p){if(!p)abort();}
int main(){
  int u=0,v=0,h=2,f=0;
  long long t=0;
  puts("x,start,close,board,entries,contacts");
  for(f=0;f<N;f++){
    insist(u==f);
    long long start=t;
    int lead=8*f+off[(f+4)%6]; // (f - 140) % 6
    string board,in,contacts;
    bool within=false;
    while(u<=f){
      insist(-128<=u&&u<G&&-G<=v&&v<G);
      const int a=u-f;
      if(f>=140&&t==start+lead){
        insist(u==f-6&&v==f-92&&h==2);
        for(int y:{-2,-3})for(int j=-7;j<=-4;j++){
          const auto c=b[y+G][f+j+128];
          board+="0123456789abcdefghi"[c];
        }
      }
      auto &z=b[v+G][u+128];int c=z;
      bool here=f>=140&&t>=start+lead&&v>=-3&&v<=-2&&a>=-7&&a<=-4;
      if(here){
        if(!within)in+=to_string(-a)+heading[h];
        contacts+=to_string(-a)+to_string(-v)+heading[h]+"0123456789abcdefghi"[c];
      }
      within=here;
      z=(z+1)%19;
      h=(h+(w[c]=='L'?3:1))%4;
      u+=turnx[h];v+=turny[h];t++;
    }
    if(f>=140){
      insist(v==40-f&&h==1&&!within);
      printf("%d,%lld,%lld,%s,%s,%s\n",f,start,t,board.c_str(),in.c_str(),contacts.c_str());
    }
  }
  fprintf(stderr,"Reached %d in %lld steps.\n",N,t);
}
