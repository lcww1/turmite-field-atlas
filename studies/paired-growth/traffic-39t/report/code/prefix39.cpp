// Literal replay at the first crossing of edit 10's directional capacity.
// Inputs include the remaining allowance at the starting home for each
// (source cell, incoming direction, turn) and two absolute count fields.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
using I=std::int64_t;
constexpr int W=132,N=W*152;
I g[N],target[N],room[4*N];
void check(bool good){if(!good)throw std::runtime_error("prefix check");}
int main(){
    I begin,end;
    check(fread(&begin,8,1,stdin)&&fread(&end,8,1,stdin));
    check(fread(g,8,N,stdin)==N && fread(target,8,N,stdin)==N && fread(room,8,4*N,stdin)==4*N);
    for(auto v:room)check(v>=0);
    int x=0,y=0,h=0;
    I most=begin;bool crossed=false;
    for(I t=begin;t!=end;++t){
        if(x==0 && y==0 && h==0)most=t;
        check(x>=-55&&x<=76&&y>=-76&&y<=75);
        int j=x+55+W*(y+76);
        int c=(g[j]++)%10;
        int right=(c==0 || c>=5);
        int k=(h&2)+right;
        if(--room[4*j+k]<0 && !crossed){
            crossed=true;
            printf("%lld,%lld,%d,%d,%d,%d,%d\n",(long long)t,(long long)most,x,y,h,c,k);
            check(fwrite(g,8,N,stdout)==N);
        }
        h=(h+(right?1:3))&3;
        x+=(h==1)-(h==3);y+=(h==0)-(h==2);
    }
    check(x==0 && y==0 && h==0 && crossed);
    for(int j=0;j<N;++j)check(g[j]==target[j]);
}
