// Recover reference counts at one clock by undoing physical moves literally.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
using U=uint64_t;
constexpr int W=132,N=20064,step[]={W,1,-W,-1};
void need(bool b){if(!b)throw std::runtime_error("rewind");}
U a[N];
int main(){
    U t,end,j,h;
    need(fread(&t,8,1,stdin)&&fread(&end,8,1,stdin)&&fread(&j,8,1,stdin)&&fread(&h,8,1,stdin));
    need(fread(a,8,N,stdin)==N && t>=end);
    while(t>end){
        auto v=j-step[h];need(v<N && a[v] && (!(h&1)||v/W==j/W));
        j=v;
        U d=--a[j]%10;
        h=(h+((1<=d&&d<=4)?1:3))&3;--t;
    }
    need(fwrite(&j,8,1,stdout)&&fwrite(&h,8,1,stdout)&&fwrite(a,8,N,stdout)==N);
}
