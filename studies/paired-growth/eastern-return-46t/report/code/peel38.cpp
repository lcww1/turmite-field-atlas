// Check the directed transition budgets of proposed exact count fields.
// Input: little-endian words for clock, limit, then 20064 visit counts for
// each case. Decline a home with negative edge or transition counts, then
// remove the uniquely determined past, checking each directed transition.
#include <array>
#include <cstdint>
#include <cstdio>
#include <stdexcept>
#include <algorithm>
using I=std::int64_t;
constexpr int W=132,N=152*W,H=76*W+55;
constexpr int gap[]={W,1,-W,-1};
I a[N],r[N],u[N],remaining[N][4];
void need(bool b){if(!b)throw std::runtime_error("invalid input field");}
void score(I t,I limit){
    auto out=[&](const char* why,I k,int j,int h,int c,I m){
        std::printf("%s,%lld,%lld,%d,%d,%d,%d,%lld\n",why,(long long)k,(long long)(t-k),
                    j%W-55,j/W-76,h,c,(long long)m);
    };
    I mass=0;
    for(int j=0;j<N;++j){
        I n=a[j];need(n>=0);mass+=n;
        int x=j%W-55,y=j/W-76;
        int h=(x+y+200)&1;
        I west=(x==-55?0:r[j-1]),south=(y==-76?0:u[j-W]);
        r[j]=n-west;u[j]=n-south;
        need((x<76 || r[j]==0)&&(y<75 || u[j]==0));
        if(h==0 && x!=0 && y==0 && south!=0){out("axis",0,j,0,-1,south);return;}
        I i=h?west:south,o=h?south:r[j];
        I left=n/10*4+std::clamp<I>(n%10-1,0,4);
        if((i+left-o)%2){out("odd",0,j,h,-1,i+left-o);return;}
        I l=(i+left-o)/2;
        auto &w=remaining[j];
        w[h]=l;w[h+1]=i-l;w[h+2]=left-l;w[(h+3)&3]=n-i-left+l;
        for(int k=0;k<4;k++)if(w[k]<0){out("budget",0,j,k,-1,w[k]);return;}
    }
    need(mass==t);
    int j=H,h=0;
    for(I k=1;k<=limit;++k){
        int previous=j-gap[h];
        need(previous>=0 && previous<N && (h%2==0 || previous/W==j/W));
        j=previous;
        if(!a[j]){out("empty",k,j,h,-1,0);return;}
        int c=(--a[j])%10;
        bool right=c==0 || c>=5;
        h=(h+(right?3:1))&3;
        I m=--remaining[j][(h+right)&3];
        if(m<0){out("transition",k,j,h,c,m);return;}
        if(j/W==76 && j!=H && h==0){out("north",k,j,h,c,m);return;}
    }
    out("open",limit,j,h,-1,0);
}
int main(){
    I t,limit;
    while(std::fread(&t,8,1,stdin)==1){
        need(std::fread(&limit,8,1,stdin)==1 && std::fread(a,8,N,stdin)==N);
        score(t,limit);std::fflush(stdout);
    }
}
