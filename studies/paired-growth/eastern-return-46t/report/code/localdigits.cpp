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

// For an independent test of TwoRow.search, rewind up to five extra trips
// to count windows spanning a checkpoint. At a hit, inspect the next
// upper excursion on a separate copy and report whether it is in range.
void seventh(ofstream& out,U t,U rank,U after){
 static U scratch[N];
 copy(a,a+N,scratch);
 int x=0,y=0,h=0,peak=0,first=999,n=0,len=0;
 do{
  int d=scratch[id(x,y)]++%10;
  h=(h+turn[d])&3;
  x+=dx[h];y+=dy[h];++len;
  if(y==2&&h==0){
   if(!n++)first=x;
  }
  if(!n)peak=max(peak,x);
  if(len>N||x< -55||x>76||y>75)throw 42;
 }while(y>=0);
 out<<t<<','<<rank<<','<<after<<','<<a[H]%10<<','<<2*len<<','<<peak<<','<<first<<','<<n<<'\n';
}
int main(int argc,char**argv){
 U t,T,off,off2,start,end,i,limit;int x,y,h,X,Y,h2;
 if(argc!=2||!(cin>>t>>x>>y>>h>>off>>T>>X>>Y>>h2>>off2>>start>>end>>i>>limit))return 1;
 ifstream in(argv[1],ios::binary);in.exceptions(ios::failbit|ios::badbit);
 if(!rewindTo(in,off,t,start,x,y,h,a)||!rewindTo(in,off2,T,end,X,Y,h2,b))return 2;

 const auto initial=i;
 t=start;
 for(int j=0;j<5&&i;++j){
   int x=0,y=0,h=0;
   do{
     x-=dx[h];y-=dy[h];int k=id(x,y);
     if(k<0||k>=N||!a[k])return 6;
     h=(h-turn[--a[k]%10])&3;--t;
   }while(x||y||h);
   --i;
 }
 int k=0,k3=0;
 ofstream three("three");
 three.exceptions(ios::badbit|ios::failbit);
 ofstream fields("post-six.bin",ios::binary);
 fields.exceptions(ios::badbit|ios::failbit);
 ofstream out("hits");out.exceptions(ios::badbit|ios::failbit);
 for(;t<end;++i){
   int x=0,y=0,h=0,n=0,inlet=0,landing=0,len=0,n3=0,u=0,v=0;
   do {
     if(x< -55||x>76||y>75||++len>N)return 3;
     h=(h+turn[a[id(x,y)]++%10])&3;
     x+=dx[h];y+=dy[h];
     if(y==2&&h==0){++n;inlet=x;}
     if(y==3&&h==0){++n3;u=x;}
     if(y==2&&h==2)v=x;
     if(y==1&&h==2)landing=x;
   }while(y>=0);
   k=(n==1&&inlet==0&&landing== -1)?k+1:0;
   if(k>=6&&t>=start)seventh(out,t,i,t+2*len);
   k3=(n3==1&&u== -1&&v== -2)?k3+1:0;
   if(k3>=6&&t>=start){
     three<<t<<','<<i<<','<<t+2*len<<','<<fields.tellp()<<'\n';
     for(int row=0;row<152;++row)for(int col=0;col<W;++col)
       fields.put(char(a[max(row,151-row)*W+col]%10));
   }
   t+=2*len;
 }
 if(t!=end||i!=limit)return 5;
 for(int j=76*W;j<N;++j)if(a[j]!=b[j])return 6;
 cout<<initial<<' '<<i<<' '<<start<<' '<<end<<'\n';
}
