// clang++ -std=c++17 -O3 entrance.cpp -o entrance && ./entrance > rim.bin
// Independent blank entrance. Output south to north and west to east within
// each row. Zero is virgin, 8+c is visited with colour c (including the head).
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
int main(){
    constexpr int W=45000, H=W/2;
    constexpr long long T=14997281622LL;
    constexpr int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
    constexpr int turn[8]={-1,1,1,1,1,-1,-1,1};
    auto* a=static_cast<unsigned char*>(std::calloc(size_t(W)*W,1));
    if(!a)return 1;
    int x=0,y=0,d=0;
    auto at=[&](int i,int j)->unsigned char&{return a[size_t(H+j)*W+H+i];};
    for(long long t=0;t<T;t++){
        auto& z=at(x,y);
        unsigned c=z&7;
        z=8+((c+1)&7);
        d=(d+4+turn[c])&3;
        x+=dx[d];y+=dy[d];
        if(x< -H || x>=H || y< -H || y>=H)return 2;
    }
    long long count=0;
    int l=0,r=0,b=0,u=0;
    at(x,y)|=8;
    for(int j=-H;j<H;j++)for(int i=-H;i<H;i++)if(at(i,j)){
        ++count;
        l=std::min(l,i);r=std::max(r,i);b=std::min(b,j);u=std::max(u,j);
    }
    std::fprintf(stderr,"T %lld, head %d %d heading %d, area %lld, box %d %d %d %d\n",T,x,y,d,count,l,r,b,u);
    if(x!=13857 || y!=20425 || d!=0 || count!=1669590584LL ||
       l!=-20429 || r!=20448 || b!=-20441 || u!=20425)return 3;
    // Rectangular envelope for the NEXT 19 laps. Only its outer 96 layers
    // are exported. The proof checker refuses to read any omitted cell.
    l-=19;r+=19;b-=19;u+=19;
    for(int j=b;j<=u;j++){
        if(std::min(j-b,u-j)<96)std::fwrite(&at(l,j),1,r-l+1,stdout);
        else{
            std::fwrite(&at(l,j),1,96,stdout);
            std::fwrite(&at(r-95,j),1,96,stdout);
        }
    }
    std::free(a);
    return std::fflush(stdout)||std::ferror(stdout)?4:0;
}
