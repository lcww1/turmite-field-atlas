// Earliest 12-long-trip occurrence from the blank field.
// Independent full-plane walk with explicit boundary checks, no reflection.
// Usage: c++ -O3 -std=c++17 first.cpp -o first && ./first
#include <cstdint>
#include <cstdio>
#include <algorithm>
using Clock = std::uint64_t;
static unsigned char digit[512][512];
constexpr int dx[] = {0,1,0,-1}, dy[] = {1,0,-1,0};
int main(int argc, char** argv) {
    int x=256, y=256, h=0, streak=0;
    Clock prev=0, departures[13]={}, count=0;
    int pairs[13]={};
    int lo=0,hi=0,south=0,north=0;
    for (Clock t=1;t<=100000000000ULL;++t) {
        unsigned char& d = digit[y][x];
        h=(h+(d>=1 && d<=4 ? 3:1))%4;
        d=(d+1)%10;
        x+=dx[h]; y+=dy[h];
        if (x<0 || x>=512 || y<0 || y>=512) return 2;
        lo=std::min(lo,x-256);hi=std::max(hi,x-256);
        south=std::min(south,y-256);north=std::max(north,y-256);
        if (x!=256 || y!=256 || h!=0) continue;
        // Optional snapshot for a byte comparison with the short Python replay.
        // This value is never consulted by the streak detector.
        if (argc==2 && t==388970720ULL) {
            FILE* file=std::fopen(argv[1],"wb");
            if (!file) return 3;
            for (int row=180; row<332; ++row)
                if (std::fwrite(&digit[row][201],1,132,file)!=132) return 4;
            if (std::fclose(file)) return 5;
        }
        ++count;
        streak=t-prev>4 ? streak+1 : 0;
        prev=t;
        departures[streak]=t;
        pairs[streak]=10*digit[256][256]+digit[256][257];
        if (streak!=12) continue;
        std::printf("Earlier complete trips %llu. Bounds x [%d,%d], y [%d,%d].\n",
            (unsigned long long)(count-12),lo,hi,south,north);
        for(int i=0;i<=12;i++) std::printf("%2d  %llu  %02d\n",i,
            (unsigned long long)departures[i],pairs[i]);
        return 0;
    }
    return 1;
}
