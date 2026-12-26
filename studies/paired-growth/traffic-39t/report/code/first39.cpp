// The other two earlier witnesses, by literal single steps.
#include <cstdint>
#include <cstdio>
#include <stdexcept>
using I=std::int64_t;
constexpr int N=20064,W=132;
I g[N];
void need(bool b){if(!b)throw std::runtime_error("event replay");}
int main(){
    I t,end;
    need(fread(&t,8,1,stdin)&&fread(&end,8,1,stdin)&&fread(g,8,N,stdin)==N);
    int x=0,y=0,h=0;
    I home=t;
    for(;t<end;++t){
        if(x==0 && y==0 && h==0)home=t;
        need(x>=-55 && x<=76 && y>=-76 && y<=75);
        int j=x+55+(y+76)*W,d=g[j]%10;
        if((x==47&&y==-12)||(x==-42&&y==-2)){
            printf("%lld,%lld,%d,%d,%d,%d\n",(long long)t,(long long)home,x,y,h,d);
            need(fwrite(g,8,N,stdout)==N);
        }
        ++g[j];h=(h+("RLLLLRRRRR"[d]=='L'?3:1))&3;
        x+=(h==1)-(h==3);y+=(h==0)-(h==2);
    }
}
