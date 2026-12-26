// A separate literal replay from the physical, off-home 38T checkpoint.
// Record the earliest rightward 8,0,0,8 instance followed by 388 moves.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
#include <cstring>
using D=unsigned char;using U=uint64_t;
constexpr int W=132,N=W*152,O=55+76*W;
D d[N],sample[N];
int main(){
    if(fread(d,1,N,stdin)!=N)return 2;
    int x=2,y=0,h=2;
    U mark=0,first=0;
    for(U t=38000000000000ull;t<38010000000000ull;++t){
        if(!x&&!y&&!h){
            if(mark && t==mark+4+388){
                std::printf("%llu\n",(unsigned long long)mark);
                if(fwrite(sample,1,N,stdout)!=N)return 3;
                return 0;
            }
            if(mark && t>mark+4)mark=0;
            if(d[O]==8&&d[O+1]==0&&d[O-W+1]==0&&d[O-W]==8&&
               d[O+2]>=1&&d[O+2]<=4&&d[O+2]==d[O+2-W]){
                if(mark)return 4;
                mark=t;
                std::memcpy(sample,d,N);
            }
        }
        if(x < -55||x>76||y< -76||y>75)return 5;
        auto &c=d[O+x+W*y];h=(h+("RLLLLRRRRR"[c]=='L'?3:1))&3;
        c=(c+1)%10;
        x+=(h==1)-(h==3);y+=(h==0)-(h==2);
    }
    return 1;
}
