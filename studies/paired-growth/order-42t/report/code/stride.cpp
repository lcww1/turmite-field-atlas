// Reconstruct the nine intermediate home boards inside a 10-billion block.
// Compare the pose, all counts and last departures with its supplied endpoint.
#include <array>
#include <iostream>
#include <stdexcept>
#include <cstdint>
using U=uint64_t;
constexpr int W=132,N=20064,H=W*76+55,shift[]={132,1,-132,-1},turn[]={1,3,3,3,3,1,1,1,1,1};
struct Cell{U count,stamp;bool operator==(const Cell&)const=default;};
using Grid=std::array<Cell,N>;
Grid src,finalGrid;
unsigned char b[N];
int trail[2*N];
void need(bool p){if(!p)throw std::runtime_error("stride");}
int main(){
    U start,home=0;
    int j,h,finish,last,n=0;
    need(bool(std::cin>>start>>j>>h>>finish>>last)&&std::cin.get()=='\n');
    for(Grid* f:{&src,&finalGrid}){
        std::cin.read((char*)f,sizeof(Grid));need(std::cin.gcount()==sizeof(Grid));
    }
    U t=start;
    for(int block=1;block<=10;block++){
        for(;t<start+U(block)*1000000000ULL;t++){
            if(j==H&&!h){home=t;n=0;}
            need((unsigned)j<N&&n<2*N);
            trail[n++]=j;
            auto& v=src[j];
            h=(h+turn[v.count%10])&3;
            ++v.count;
            v.stamp=t+1;
            need(!((j%W==0&&h==3)||(j%W==W-1&&h==1)));
            j+=shift[h];
        }
        if(block<10){
            if(j==H&&!h){home=t;n=0;}
            need(home && t-home==U(n));
            for(int k=0;k<N;k++)b[k]=src[k].count%10;
            for(int k=n-1;k>=0;k--){auto& v=b[trail[k]];v=(v+9)%10;}
            std::cout.write((char*)&home,8);std::cout.write((char*)b,N);
        }
    }
    need(src==finalGrid&&j==finish&&h==last);
}
