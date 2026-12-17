// Original north-up dynamics. Transpose the tape. Report the frozen half-turn.
#include <cassert>
#include <cstdio>
#include <cstdlib>
#include <cstring>
using I=long long;
int main(int argc, char**argv){
    constexpr I W=131072, H=W/2;
    constexpr int u[4]={0,1,0,-1},v[4]={1,0,-1,0};
    const char* rule="LLRLRRLLLRLLLLLLLLL";
    bool control=argc>1 && !std::strcmp(argv[1],"control");
    if(control)rule="LLRLRRLLLRLLLLLLLLLL";
    unsigned n=std::strlen(rule);
    auto g=static_cast<unsigned char*>(std::calloc(W*W,1)); if(!g)return 4;
    int x=0,y=0,h=0,best=0;
    I area=0,when=608405,k=0;
    puts("column,clock,start_y,visited,heading");
    for(I t=0;;t++){
        if(t>55000000000LL||std::abs(x)>64000||std::abs(y)>64000||area>3900000000LL){
            std::fprintf(stderr,"Censored t=%lld area=%lld x=%d y=%d\n",t,area,x,y);return 3;
        }
        auto &z=g[(x+H)*W+H-y];
        area+=!z;
        if(control&&when==t){
            std::fprintf(stderr,"%lld,%lld,%d,%d,%d,%lld\n",k,t,-x,-y,(h+2)%4,area);
            when+=366272+136968*k++;
        }
        if(-x>best){
            best=-x;
            std::printf("%d,%lld,%d,%lld,%d\n",best,t,-y,area,(h+2)%4);
            if(best%5000==0)std::fflush(stdout);
            if(best==(control?4000:60000))break;
        }
        // Store raw label plus one after the first visit. Virgin label is zero.
        unsigned c=z ? z-1 : 0;
        h=(h+(rule[c]=='L'?3:1))&3;
        z=(c+1==n ? 1 : c+2);
        x+=u[h];y+=v[h];
    }
    std::free(g);
}

