// Literal north-facing square walker. Physical (X,Y) = (-q,-r).
// Quotient the physical horizontal coordinate only with checked full-column retirement.
// The alphabet's extra bit labels a zero after wrap separately from an untouched cell.
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <chrono>
#include <vector>
#include <string>
#include <algorithm>
using byte=uint8_t;
constexpr const char word[]="LLRLRRLLLRLLLLLLLLL";
static_assert(sizeof(word)==20);
constexpr unsigned rights(){
 unsigned v=0; for(unsigned i=0;i<19;i++)if(word[i]=='R')v|=1u<<i;
 return v;
}
constexpr int W=40960, M=138240, H=2*M+128;
using Col=byte[H];
static void guard(bool ok){ if(!ok)std::abort(); }
static int turn(byte &b,int &virg,int &nr,byte *out){
 const unsigned a=b;
 b=(a==19?1:a+1);
 virg+=(a==0);
 if(out)*out=a;
 int d=(rights()>>a)&1;
 nr+=d;
 return d;
}
static bool wanted(int x){
 for(int c : {42377,66953,86456,116105,135608,61880,111032})
   if(std::abs(c-x)<=2)return true;
 return false;
}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 std::string path=argv[1];
 int stop=std::atoi(argv[2]);guard(stop>0 && stop<=138000);
 auto now=[](){return std::chrono::steady_clock::now();};auto t0=now();
 auto sec=[&](){return std::chrono::duration<double>(now()-t0).count();};
 Col *pad=(Col*)std::calloc(W,sizeof(Col));guard(pad);
 int X=0,Y=0; // physical blank origin
 int xu=0; // index representing X in cyclic width W
 int s=1; // vertical sign on arrival
 long long t=0,departed=0;
 std::vector<byte> stream(8000000);
 puts("x,t,area,y,h,reach,rights,virgin");
 for(int a=0;a<stop;a++){
  guard(X==-a && xu==(X%W+W)%W);
  if(a)std::memset(pad[xu],0,H);
  const bool capture=wanted(a);
  int fresh=0,nr=0,maxX=X,j=0;
  if(a){
    // At a new leftmost physical column heading west, blank L turns south.
    guard(pad[xu][Y+M]==0);
    s=turn(pad[xu][Y+M],fresh,nr,capture?stream.data():nullptr)?1:-1;
    Y+=s;j++;
  }
  auto go=[&](auto save){
    for(;;){
      if(Y<-M||Y>=M||j>=int(stream.size())-1){std::fprintf(stderr,"guard [%d,%d] %d %d\n",X,Y,a,j);std::abort();}
      int right=turn(pad[xu][Y+M],fresh,nr,save?&stream[j]:nullptr);
      int dx=right?s:-s; // N turns right to E
      X+=dx;
      if(X>=W-a){std::fprintf(stderr,"width exhausted %d %d\n",X,a);std::abort();}
      maxX=std::max(X,maxX);
      xu+=dx; if(xu<0)xu=W-1; if(xu==W)xu=0;
      if(X < -a){j++;break;}
      right=turn(pad[xu][Y+M],fresh,nr,save?&stream[j+1]:nullptr);
      s=right?-dx:dx; // E turns right to S
      Y+=s;j+=2;
    }
  };
  if(capture)go(std::true_type{});else go(std::false_type{});
  t+=j;departed+=fresh;
  printf("%d,%lld,%lld,%d,1,%d,%d,%d\n",a,t,departed+1,-Y,maxX+a,nr,fresh);
  if(capture){
   const auto fn=path+"/"+std::to_string(a)+".bin";
   FILE *f=fopen(fn.c_str(),"wb");guard(f);
   guard(fwrite(stream.data(),1,j,f)==size_t(j));guard(!fclose(f));
  }
  if(capture||a%2500==2499||a==stop-1){
    std::fprintf(stderr,"%d %lld %.3f %.2f ns/step\n",a,t,sec(),1.e9*sec()/t);
    fflush(stdout);
  }
 }
 std::free(pad);
}
