// Exploratory first-passage replication after inspection of the primary panel.
// A separate direct byte-grid walker, no jump or forecast logic. One-byte labels
// are zero for untouched and one plus the current residue for departed sites.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <stdexcept>
#include <string>
using namespace std;
using T=int64_t;
constexpr int N=1024;
constexpr int jump[]={N,1,-N,-1};
struct Lane {
   unsigned char cell[N*N]={}, turn[256]={}, updated[256]={};
   int pos=N*N/2+N/2,h=0,west=0,east=0,south=0,north=0,A=1,S=1;
   ofstream file;
   void init(string path,string w){
      file.open(path+"/"+w+".csv");
      if(!file)throw runtime_error("open");
      file<<"t,visited,width,height,x,y,h,west,east,south,north,arrival\n";
      for(unsigned j=0;j<=w.size();++j) {
         size_t k=j?j-1:0;
         updated[j]=1+((k+1)%w.size());
         turn[j]=w[k]=='R'?1:3;
      }
      cell[pos]=1;
   }
   void record(T t,bool arrival){
      file<<t<<','<<A<<','<<east-west+1<<','<<north-south+1<<','<<pos%N-N/2<<','<<pos/N-N/2<<','<<h
          <<','<<west<<','<<east<<','<<south<<','<<north<<','<<arrival<<'\n';
   }
   inline void step(T t){
      unsigned char c=cell[pos];
      cell[pos]=updated[c];
      h=(h+turn[c])%4;
      pos+=jump[h];
      if(__builtin_expect(!cell[pos],false)) {
         int x=pos%N-N/2,y=pos/N-N/2;
         if(x<=-N/2||x>=N/2-1||y<=-N/2||y>=N/2-1)throw runtime_error("guard");
         ++A;
         west=min(west,x); east=max(east,x); south=min(south,y); north=max(north,y);
         int s=1+max(east-west,north-south);
         if(s>S) { S=s;record(t,true); }
      }
   }
};
static Lane a,b,c;
int main(int argc,char**argv){
    if(argc!=2)return 1;
    a.init(argv[1],"LLLLRLLLRLLLLL"); b.init(argv[1],"LLLLRLLLRLLLLLL"); c.init(argv[1],"LLRLLLRLLLLLLLL");
    T t=0;
    for(T end=1000000;end<=100000000000LL;end=end<100000000?end*10:end+100000000) {
        while(t<end){
            ++t;a.step(t);b.step(t);c.step(t);
        }
        for(auto z:{&a,&b,&c}){
            z->record(t,false);
            if(end%1000000000LL==0)z->file.flush();
            if(!z->file)throw runtime_error("write");
        }
    }
}
