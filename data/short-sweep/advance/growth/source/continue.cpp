// Direct transposed blank grid in the ORIGINAL frame. Report first arrivals
// at negative x records in the half-turned frame used by the search.
#include <cstdio>
#include <cstdlib>
#include <cassert>
#include <string>
#ifdef NDEBUG
#error Enable assertions
#endif
using I=long long;
static unsigned char a[65536][65536];
int main(){
    std::string word="LLRLRRLLLRLLLLLLLLL";
    assert(word.size()==19);
    constexpr int H=32768;
    int x=0,y=0,d=0,best=0;
    I n=0;
    std::puts("column,clock,start_y,visited,heading");
    int unexpected=0;
    for(I t=0;t<=12000000000LL;t++){
        if(std::abs(x)>32000||std::abs(y)>32000||t==12000000000LL)break;
        unsigned char& v=a[x+H][H-y];
        n+=v==0;
        if(-x>best){
            best=-x;
            std::printf("%d,%lld,%d,%lld,%d\n",best,t,-y,n,(d+2)%4);
            if(best>19923){
                I m=best-123;
                unexpected+=(-y!=41-best||d!=3||n!=29797+m*(best+122)-21*((m+1)/2)-28*(m/2));
            }
            if(best==30000)break;
        }
        if(t==4000000000LL)assert(x==-19922&&y==472&&d==0&&n==396455108);
        unsigned c=v==0?0:v-1;
        d=(d+(word[c]=='R'?1:3))&3;
        v=1+(c+1)%19;
        x+=(d==1)-(d==3);
        y+=(d==0)-(d==2);
    }
    std::fprintf(stderr,"last %d, failures %d\n",best,unexpected);
}
