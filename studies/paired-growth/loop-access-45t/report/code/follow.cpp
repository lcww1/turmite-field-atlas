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
struct Entry { U t,rank; int u,v,n; }; // u entry, v outgoing, n entries

// Second census. Output every sixth consecutive matching contact with
// its next contact if local and the boundary records for independent joins.
ofstream sequences;
struct Stats{
 U visits=0;
 Entry first[7]{},last[7]{};
 int old=0,run=0;
 void observe(int axis,int line,U t,U rank,int u,int v,int n){
  Entry e{t,rank,u,v,n};
  if(run==6){
    sequences<<axis<<','<<line;
    auto put=[](Entry q){sequences<<','<<q.t<<','<<q.rank<<','<<q.u<<','<<q.v<<','<<q.n;};
    for(U i=visits-6;i<visits;++i)put(last[i%7]);
    put(e);sequences<<'\n';
  }
  if(visits<7)first[visits]=e;
  last[visits%7]=e;
  run=(n==1&&v==u-1)?(u==old?min(6,run+1):1):0;
  ++visits;old=u;
 }
};
struct Plane {int u=0,v=-999,n=0;
 void enter(int x){if(!n++)u=x;}
};
Stats s[2][77];
Plane p[2][77];
int main(int argc,char**argv){
 U t,T,off,off2,start,end,i,limit;int x,y,h,X,Y,h2;
 if(argc!=2||!(cin>>t>>x>>y>>h>>off>>T>>X>>Y>>h2>>off2>>start>>end>>i>>limit))return 1;
 ifstream in(argv[1],ios::binary);in.exceptions(ios::failbit|ios::badbit);
 if(!rewindTo(in,off,t,start,x,y,h,a)||!rewindTo(in,off2,T,end,X,Y,h2,b))return 2;
 sequences.open("sequences");sequences.exceptions(ios::badbit|ios::failbit);const auto initial=i;
 for(t=start;t<end;++i){
  int x=0,y=0,h=0,peak[2]={0,0};
  int len=0;
  do {
   if(x< -55||x>76||y>75||++len>N)return 3;
   h=(h+turn[(a[id(x,y)]++)%10])&3;
   switch(h){
    case 0:p[0][++y].enter(x);peak[0]=max(peak[0],y);break;
    case 1:if(++x>0){if(x>76)return 4;p[1][x].enter(-y);peak[1]=max(peak[1],x);}break;
    case 2:if(y>0)p[0][y].v=x;--y;break;
    case 3:if(x>0)p[1][x].v=-y;--x;break;
   }
  }while(y>=0);
  for(int m=0;m<2;m++)for(int j=1;j<=peak[m];j++){
    auto &r=p[m][j];s[m][j].observe(m,j,t,i,r.u,r.v,r.n);r=Plane{};
  }
  t+=2*len;
 }
 if(t!=end||i!=limit)return 5;
 for(int j=76*W;j<N;++j)if(a[j]!=b[j])return 6;
 ofstream r("seams");
 for(int m=0;m<2;++m)for(int j=1;j<=(m?76:75);++j){
  auto &z=s[m][j];
  auto emit=[&](U k,Entry e){r<<m<<','<<j<<','<<k<<','<<e.t<<','<<e.rank<<','<<e.u<<','<<e.v<<','<<e.n<<'\n';};
  for(U k=0;k<min(z.visits,U(7));k++)emit(k,z.first[k]);
  if(z.visits>7)for(U k=max(U(7),z.visits-7);k<z.visits;k++)emit(k,z.last[k%7]);
 }
 cout<<initial<<' '<<i<<' '<<start<<' '<<end<<'\n';
}
