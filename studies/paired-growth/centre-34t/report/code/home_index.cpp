// Independent physical stepper. Check both ledgers and number every recorded home circuit.
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
using namespace std;
using U=uint64_t;
struct Cell{U count,last; bool operator==(const Cell&) const=default;};
constexpr int N=132*152;
static_assert(sizeof(Cell)==16);
array<Cell,N> a,b;
array<bool,N> recordCell;
int idx(int x,int y){return (y+76)*132+x+55;}
int main(int argc,char**argv){
 if(argc!=2)return 1;
 int x,y,h,X,Y,H;U t,u,off,off2,home,rank,finish;
 if(!(cin>>t>>x>>y>>h>>off>>u>>X>>Y>>H>>off2>>home>>rank>>finish))return 2;
 ifstream f(argv[1],ios::binary);f.exceptions(ios::badbit|ios::failbit);
 f.seekg(off);f.read((char*)a.data(),sizeof(a));
 f.seekg(off2);f.read((char*)b.data(),sizeof(b));
 int k=idx(x,y),origin=idx(0,0);
 for(int i=0;i<N;i++){
   int xx=i%132-55,yy=i/132-76;
   recordCell[i]=xx<=-27||xx>=27||yy>=27||yy<=-28;
 }
 while(cin>>x>>y)recordCell[idx(x,y)]=true;
 ofstream out("events");out.exceptions(ios::badbit|ios::failbit);
 ofstream times("returns");times.exceptions(ios::badbit|ios::failbit);
 times<<"home,rank,end,outer_departures,first_outer,last_outer\n";
 int tail=0; U seen=0,start=0,last=0;
 constexpr int dir[4]={132,1,-132,-1};
 #include "observer.inc"
 while(t<u){
   if((unsigned)k>=N)return 3;
   auto &v=a[k];
   if(k==origin&&h==0){
     if(recording||contact)arrive();
     if(tail){
       times<<home<<','<<rank<<','<<t<<','<<seen<<','<<start<<','<<last<<'\n';
       --tail;seen=start=last=0;
     }
     ++rank;home=t;
   }
   unsigned c=v.count%10;
   if(recording||mask[k])trace(c);
   if(recordCell[k]){
     if(!seen++)start=t;
     last=t;tail=4;
     out<<t<<','<<k%132-55<<','<<k/132-76<<','<<h<<','<<c<<','<<int64_t(v.last)-1<<','<<home<<','<<rank<<'\n';
   }
   ++v.count;v.last=++t;
   h=(h+((c>=1&&c<=4)?3:1))&3;
   k+=dir[h];
 }
 if(a!=b||k!=idx(X,Y)||h!=H||rank!=finish)return 4;
 out.close();times.close();
 ofstream info("observer");info<<(recording?1:0)<<","<<(contact?1:0)<<"\n";
 cout<<rank<<' '<<home<<'\n';
}
