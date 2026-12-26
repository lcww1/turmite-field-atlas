// Track both incoming gate poses on every move of a closed interval.
// The input consists of two little-endian 20064-word departure ledgers.
#include <array>
#include <cstdint>
#include <cstdio>
#include <stdexcept>
#include <vector>
#include <algorithm>
using U=std::uint64_t;
constexpr int W=132,N=152*W,H=76*W+55,G=H+45+W,F=G-3*W;
constexpr int shift[]={W,1,-W,-1};
constexpr int turn[]={1,3,3,3,3,1,1,1,1,1};
using Field=std::array<U,N>;
void need(bool b){if(!b)throw std::runtime_error("gate replay");}
struct Loop {
  int origin,dir;
  std::array<bool,N> hit{};
  std::vector<int> poses;
  bool connected=false;
  void trace(const Field& a){
    for(auto z:poses)hit[z/4]=false;
    poses.clear();connected=false;
    int j=origin,h=dir;
    do{
      need(unsigned(j)<N && poses.size()<2*N);
      if(j==H && h==0)connected=true;
      hit[j]=true;
      poses.push_back(4*j+h);
      h=(h+turn[a[j]%10])&3;j+=shift[h];
    }while(j!=origin || h!=dir);
  }
};
int main(int argc,char** argv){
  need(argc==2);FILE* save=std::fopen(argv[1],"wb");need(save!=nullptr);
  Field a,b;
  need(std::fread(a.data(),8,N,stdin)==N && std::fread(b.data(),8,N,stdin)==N);
  U first=0,last=0;
  for(int j=0;j<N;++j){first+=a[j];last+=b[j];}
  need(first==37034201190776ULL && last==37036964576520ULL);
  Loop upper{G,2},lower{F,3};
  upper.trace(a);lower.trace(a);
  int j=H,h=0;U saved=0;std::array<int,2*N> past;
  U start=first,rank=0;
  std::puts("read_clock,home,relative_trip,x,y,h,digit,upper_length,lower_length,upper_home,lower_home,same");
  for(U t=first;t<last;t++){
    need(unsigned(j)<N);
    if(j==H && h==0){start=t;++rank;}
    need(j!=G && j!=F);
    need(t-start<2*N);past[t-start]=j;
    int d=a[j]++%10;
    if((d==0 || d==4) && (upper.hit[j]||lower.hit[j])){
       if(saved!=start){
          Field header=a;
          for(U i=0;i<=t-start;i++)--header[past[i]];
          need(std::fwrite(&start,8,1,save)==1 && std::fwrite(header.data(),8,N,save)==N);
          saved=start;
       }
       if(upper.hit[j])upper.trace(a);
       if(lower.hit[j])lower.trace(a);
       bool same=std::find(upper.poses.begin(),upper.poses.end(),4*F+3)!=upper.poses.end();
       std::printf("%llu,%llu,%llu,%d,%d,%d,%d,%zu,%zu,%d,%d,%d\n",
         (unsigned long long)t,(unsigned long long)start,(unsigned long long)rank,
         j%W-55,j/W-76,h,d,upper.poses.size(),lower.poses.size(),upper.connected,lower.connected,same);
    }
    h=(h+turn[d])&3;j+=shift[h];
  }
  need(j==H && h==0 && a==b && upper.connected && lower.connected);
  need(std::fclose(save)==0);
  std::fprintf(stderr,"Complete trips %llu\n",(unsigned long long)rank);
}
