// Finite blank-grid diagnostics, separate from Lean. Heading order N,E,S,W.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#ifdef NDEBUG
#error Assertions required
#endif
using namespace std;
using I=long long;
constexpr int W=61440, H=W/2;
constexpr I endStep=85367232028LL;
constexpr char word[]="LRRRRRRLLLLLRRLR";
constexpr int xaxis[]={0,1,0,-1},yaxis[]={1,0,-1,0};
int x=0,y=0,d=0,turns[16],bound[4]{},bottom[4]{},top[4]{},countEdge[4]{};
I t=0,exitTime[4]{};
unsigned char *tape;
inline unsigned char &cell(int a,int b){
 assert((unsigned)(a+H)<W&&(unsigned)(b+H)<W);
 return tape[(I(b)+H)*W+a+H];
}
int color(int f,int a,int b){
 return cell(xaxis[f]*a-yaxis[f]*b,yaxis[f]*a+xaxis[f]*b);
}
void record(int f,int r,int z){
 assert(f==d&&r==bound[f]+1&&t>=exitTime[f]);
 int n=0;
 while(z+2*n+2<H&&turns[color(f,r-1,z+2*n+1)]==1&&turns[color(f,r-1,z+2*n+2)]==1)++n;
 int last=z+2*n+1;
 bool full=3*z<=-r&&r<=3*last;
 int extra=(r==1)?0:countEdge[f]-(top[f]-bottom[f]+1);
 assert(extra>=0);
 bool inherit=r>1&&z==bottom[f]-1&&last==top[f]+1&&extra==2;
 printf("%lld %d %d %d %d %d %d %d %d %lld\n",t,f,r,z,last,n,full,inherit,extra,t-exitTime[f]);
 bound[f]=r;bottom[f]=z;top[f]=last;countEdge[f]=0;exitTime[f]=t+4LL*n+2;
 if((r&255)==0)fflush(stdout);
}
inline void step(){
 if(x>=bound[1]){if(x>bound[1])record(1,x,y);countEdge[1]++;}
 if(x<=-bound[3]){if(x< -bound[3])record(3,-x,-y);countEdge[3]++;}
 if(y>=bound[0]){if(y>bound[0])record(0,y,-x);countEdge[0]++;}
 if(y<=-bound[2]){if(y< -bound[2])record(2,-y,x);countEdge[2]++;}
 auto &v=cell(x,y);
 d=(d+turns[v])&3;v=(v+1)&15;
 x+=xaxis[d];y+=yaxis[d];++t;
}
int main(){
 for(int j=0;j<16;++j)turns[j]=word[j]=='R'?1:3;
 tape=(unsigned char*)calloc(I(W)*W,1);assert(tape);
 puts("t side level start last pairs spans clean extra gap");
 for(I until : {4198496072LL,4265092644LL,10652305407LL,endStep}){
   while(t<until)step();
   fprintf(stderr,"%lld %d %d %d extents %d %d %d %d\n",t,x,y,d,bound[0],bound[1],bound[2],bound[3]);fflush(stdout);
   if(t==4198496072LL)assert(x==-3250&&y==4570&&d==0);
   if(t==4265092644LL)assert(x==-3122&&y==4698&&d==0);
   if(t==10652305407LL)assert(x==4450&&y==3167&&d==1);
 }
 assert(x==17820&&y==-29094&&d==0);
 free(tape);
}
