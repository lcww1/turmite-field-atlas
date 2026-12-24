// Save the complete digit field at the first outward departure of a deep trip.
// This replay uses a lookup table and checks both the count and time ledgers.
#include <cstdint>
#include <fstream>
#include <iostream>
#include <array>
#include <algorithm>
using namespace std;
using U=uint64_t;
constexpr int W=132,N=W*152,H=76*W+55;
struct Cell{U count,last;bool operator==(const Cell &)const=default;};
static_assert(sizeof(Cell)==16);
array<Cell,N>a,b;
array<uint8_t,N>d,flag;
int main(int argc,char**argv){
 if(argc!=2)return 1;
 int x,y,h,X,Y,H1;U t,u,off,off2,home,rank,finish;
 if(!(cin>>t>>x>>y>>h>>off>>u>>X>>Y>>H1>>off2>>home>>rank>>finish))return 2;
 ifstream f(argv[1],ios::binary);f.exceptions(ios::badbit|ios::failbit);
 f.seekg(off);f.read((char*)a.data(),sizeof(a));f.seekg(off2);f.read((char*)b.data(),sizeof(b));
 for(int j=0;j<N;j++){
  d[j]=a[j].count%10;
  flag[j]=max({abs(j%W-55),j/W-76,75-j/W})>=34;
 }
 ofstream out("frames.bin",ios::binary),index("frames.csv");
 out.exceptions(ios::badbit|ios::failbit);index.exceptions(ios::badbit|ios::failbit);
 const int delta[]={W,1,-W,-1},turn[]={1,3,3,3,3,1,1,1,1,1};
 int k=H+y*W+x;U observed=0;
 while(t<u){
   if((unsigned)k>=N)return 3;
   if(k==H&&h==0){++rank;home=t;}
   if(flag[k]&&home!=observed){
     observed=home;
     index<<t<<','<<home<<','<<rank-1<<','<<k%W-55<<','<<k/W-76<<','<<h<<','<<out.tellp()<<'\n';
     out.write((char*)d.data(),N);
   }
   int c=d[k];d[k]=(c+1==10)?0:c+1;
   ++a[k].count;a[k].last=++t;
   h=(h+turn[c])&3;k+=delta[h];
 }
 if(k!=H+Y*W+X||h!=H1||a!=b||rank!=finish)return 4;
 cout<<rank<<' '<<home<<'\n';
}
