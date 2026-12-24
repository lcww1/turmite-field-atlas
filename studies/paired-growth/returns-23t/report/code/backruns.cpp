// Independent backward scan. At a return, undo the lower half until the
// single southward crossing. Check counts, then reflect at saved starts.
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
 constexpr int step[]={W,1,-W,-1};
 ofstream starts("starts"),fields("homes.bin",ios::binary);
 starts.exceptions(ios::failbit|ios::badbit);
 fields.exceptions(ios::failbit|ios::badbit);
 t=end;U j=limit,run=0,stop=0,shortTrips=0;
 while(true){
   if(j==initial){
     if(t!=start)return 4;
     for(int m=0;m<76*W;++m)if(a[m]!=b[m])return 5;
     if(run>=12)break;
   }
   if(!j||(j<initial&&!run))break;
   int k=H,h=0,len=0;
   for(;;){
     k-=step[h];
     if(k>=76*W)break;
     if(k<0||!b[k]||++len>N)return 6;
     h=(h-turn[(--b[k])%10])&3;
   }
   if(len%4!=2||h!=2)return 7;
   if(!run)stop=t;
   t-=2*len;--j;
   if(len==2){
     shortTrips+=j>=initial;
     run=0;
   }else if(++run==12){
     if(j+12<=initial)return 8;
     starts<<t<<','<<j<<','<<stop<<','<<fields.tellp()<<'\n';
     for(int row=0;row<152;++row)for(int col=0;col<W;++col)
       fields.put(char(b[min(row,151-row)*W+col]%10));
     if(j<initial)break;
   }else if(run>12)return 9;
 }
 ofstream out("short");out<<shortTrips<<'\n';out.close();if(!out)return 10;
 cout<<initial<<' '<<limit<<' '<<start<<' '<<end<<'\n';
}
