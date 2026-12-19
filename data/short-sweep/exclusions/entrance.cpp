// Blank LRLRRR in atlas coordinates. Output to a fresh working directory.
// The exact reflected model has X=-x, Y=-y (its y points south), H=(-d) mod 4.
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <algorithm>
using namespace std;
static constexpr int B=4096;
static unsigned char c[2*B][2*B];
int main(){
 int x=0,y=0,h=0;
 const int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
 const int turn[]={3,1,3,1,1,1};
 long long t=0;
 for(long long stop : {100000LL,12676231656LL,12676237591LL,12676478447LL}){
   for(;t<stop;++t){
     auto &v=c[B+y][B+x];
     h=(h+turn[v])&3;
     v=(v==5)?0:v+1;
     x+=dx[h];y+=dy[h];
     if(abs(x)>=B || abs(y)>=B){fprintf(stderr,"guard at step %lld\n",t+1);return 2;}
   }
   printf("%lld %d %d %d\n",t,x,y,h);fflush(stdout);
   if(t>=12676237591LL){
     // Good only constrains columns X <= ox+47. Assert the predicted head frontier first.
     int ox=(t==12676237591LL)?-1552:-1870;
     if(-x!=ox || h!=1)return 3;
     char name[64];snprintf(name,sizeof(name),"%lld.txt",t);
     FILE *out=fopen(name,"wx");if(!out)return 4;
     fprintf(out,"%lld %d %d %d\n",t,x,y,h);
     for(int j=1-B;j<B;j++)for(int i=-ox-47;i<B;i++)
       if(c[B+j][B+i])fprintf(out,"%d %d %u\n",i,j,unsigned(c[B+j][B+i]));
     if(ferror(out)||fclose(out))return 5;
   }
 }
}
