// Independent original-frame replay. Retain 128 column blocks of width 128.
// At the first arrival in a new block, reclaim a WHOLE obsolete block.
// A guard before addressing any site prohibits looking back that far.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cassert>
#include <algorithm>
#include <string>
using I=long long;
using Byte=unsigned char;
using namespace std;
constexpr int H=69632;
constexpr I slab=2*H*128;
struct Piece {
 int lo=0,rt=0,v[20]{},middle=0,gate=0,ok=0,left=0,x4=0,t4=-1;
 int f=100000000,n=100000000,cap=0,volume=0;
};
int main(){
 string w="LLRLRRLLLRLLLLLLLLL";
 int rot[20],label[20];
 for(int j=0;j<20;j++){
   int c=j==0?0:j-1;
   rot[j]=w[c]=='L'?3:1;label[j]=(c+1)%19+1;
 }
 Byte* mem=(Byte*)calloc(128,slab);if(!mem)return 2;
 int x=0,y=0,h=0,F=0,cut=2000000000;
 I t=0,open=0,area=0;
 Piece p;
 int L[6]={97,221,101,205,85,165};
 constexpr int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
 puts("x,t,area,y,h,reach,rights,gate_start,gate_end,last_part,first4_offset,first4_x,middle_new,min_u_minus_v,min_u_plus_v,virgin,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,c10,c11,c12,c13,c14,c15,c16,c17,c18");
 while(true){
   int u=-x,v=-y,k=int(t-open);
   if(u<F-16256||u>F+1||abs(y)>=H||t>60000000000LL){
    fprintf(stderr,"Guard x=%d y=%d horizon=%d clock=%lld\n",x,y,F,t);return 3;
   }
   unsigned roll=unsigned(u)&16383;
   I block=(roll>>7)*slab;
   if(u>F){
    if((roll&127)==0)memset(mem+block,0,slab);
    printf("%d,%lld,%lld,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",F,t,area+1,v,(h+2)%4,F-p.lo,p.rt,p.ok,p.gate,k-p.left,p.t4,p.x4,p.volume,p.f,p.n);
    for(int j:p.v)printf(",%d",j);putchar('\n');
    F=u;k=0;open=t;p=Piece{};p.lo=u;
    if(F%2000==0)fflush(stdout);
    if(F==68000)break;
    if(F>=140)cut=8*F+L[(F-140)%6];
   }
   unsigned Y=H+y;
   auto &a=mem[block+((Y>>7)<<14)+((roll&127)<<7)+(Y&127)];
   Byte c=a;
   assert(k!=0 || c==0);
   ++p.v[c];
   p.lo=min(p.lo,u);
   if(k>=cut){
    if(k==cut)p.ok=u==F-6&&v==F-92&&h==0;
    if(p.t4<0&&v<=-4){p.t4=k;p.x4=u-F;}
    if(!p.left){
     if(u>F-4||v>F-92||v<17-F){
      p.left=k;p.gate=(u==F-10&&v==16-F&&h==0);
     }else{
      p.f=min(p.f,u-v);p.n=min(p.n,u+v);p.volume+=!c;
     }
    }
   }
   area+=!c;p.rt+=rot[c]==1;
   a=label[c];h=(h+rot[c])&3;
   x+=dx[h];y+=dy[h];t++;
 }
 free(mem);
}

