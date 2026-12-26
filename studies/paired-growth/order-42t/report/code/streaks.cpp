// Work in the upper half of the physical walk, starting and stopping at homes.
// The separate full replay verifies the reflection rule move by move.
#include <fstream>
#include <cstdint>
#include <iostream>
#include <array>
#include <algorithm>
#include <string>
using namespace std;
using U=uint64_t;
constexpr int W=132,N=152*W,H=76*W+55;
constexpr int dx[]={0,1,0,-1},dy[]={1,0,-1,0},turn[]={1,3,3,3,3,1,1,1,1,1};
struct Site {U n,last;};
Site ledger[N];U a[N],b[N];
int id(int x,int y){return H+x+W*y;}
bool rewindTo(ifstream&in,U off,U t,U goal,int x,int y,int h,U*d){
 in.seekg(off);in.read((char*)ledger,sizeof(ledger));
 for(int i=0;i<N;i++)d[i]=ledger[i].n;
 for(;t>goal;--t){
  x-=dx[h];y-=dy[h];int k=id(x,y);if(k<0||k>=N||!d[k])return false;
  h=(h-turn[--d[k]%10])&3;
 }
 if(x||y||h)return false;
 for(int y=0;y<76;++y)for(int x=-55;x<=76;++x)if(d[id(x,y)]!=d[id(x,-1-y)])return false;
 return true;
}

int main(int argc,char**argv){
 U t,T,off,off2,start,end,i,limit;int x,y,h,X,Y,h2;
 if(argc!=2||!(cin>>t>>x>>y>>h>>off>>T>>X>>Y>>h2>>off2>>start>>end>>i>>limit))return 1;
 ifstream in(argv[1],ios::binary);in.exceptions(ios::failbit|ios::badbit);
 if(!rewindTo(in,off,t,start,x,y,h,a)||!rewindTo(in,off2,T,end,X,Y,h2,b))return 2;

 const auto initial=i;
 // Replay at most twelve earlier departures to include boundary runs.
 t=start;
 for(int n=0;n<12 && i;++n,--i){
   int x=0,y=0,h=0;
   do{
     x-=dx[h];y-=dy[h];int k=id(x,y);
     if(k<0||k>=N||!a[k])return 6;
     h=(h-turn[--a[k]%10])&3;--t;
   }while(x||y||h);
 }
 constexpr int ceiling[100]={
   0,12,7,6,5,0,0,0,0,0, 12,12,11,6,5,4,4,12,12,12,
   11,11,10,5,4,3,3,3,11,11, 10,10,9,4,3,2,2,2,2,10,
   9,9,8,3,2,1,1,1,1,1, 0,8,7,2,1,0,0,0,0,0,
   0,8,7,2,1,0,0,0,0,0, 0,8,7,6,1,0,0,0,0,0,
   0,8,7,6,1,0,0,0,0,0, 0,12,7,6,5,0,0,0,0,0};
 U tally[13][13]={},first[13][13]={},totals[100][100][2]={},clock[13]={};
 int run=0,free=0;
 for(;t<end;++i){
   U c=a[H],d=a[H+1];int v=10*(c%10)+d%10;
   int x=0,y=0,h=0,len=0;
   do{
     if(x< -55||x>76||y>75||++len>N)return 3;
     h=(h+turn[a[id(x,y)]++%10])&3;
     x+=dx[h];y+=dy[h];
   }while(y>=0);
   int w=10*(a[H]%10)+a[H+1]%10;
   bool longTrip=len>2;
   run=longTrip?run+1:0;
   free=ceiling[v]?free+1:0;
   if(ceiling[v]?ceiling[w]>=ceiling[v]:len!=2||a[H]!=c+1||a[H+1]!=d+1)return 7;
   if(run>12||free>12||run>free)return 8;
   clock[i%13]=t;
   if(i>=initial){
     if(!tally[run][free]++)first[run][free]=clock[(i+13-(run?run-1:0))%13];
     ++totals[v][w][longTrip];
   }
   t+=2*len;
 }
 if(t!=end||i!=limit)return 5;
 for(int j=76*W;j<N;++j)if(a[j]!=b[j])return 6;
 ofstream out("runs"),edges("edges");
 out.exceptions(ios::badbit|ios::failbit);edges.exceptions(ios::badbit|ios::failbit);
 for(int r=0;r<=12;r++)for(int f=0;f<=12;f++)if(tally[r][f])
   out<<r<<','<<f<<','<<tally[r][f]<<','<<first[r][f]<<'\n';
 for(int v=0;v<100;++v)for(int w=0;w<100;++w)for(int l=0;l<2;++l)if(totals[v][w][l])
   edges<<v<<','<<w<<','<<l<<','<<totals[v][w][l]<<'\n';
 cout<<initial<<' '<<i<<' '<<start<<' '<<end<<'\n';
}
