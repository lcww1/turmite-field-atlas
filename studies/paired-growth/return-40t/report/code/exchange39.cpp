// Count paired transfers at every complete home departure. No table jumps.
// Upper half only. Coordinates in the lower half are reflected across y=-1/2.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
#include <cstring>
using U=unsigned long long;
using D=unsigned char;
constexpr int W=132,N=W*76,O=55;
constexpr int delta[]={W,1,-W,-1};
D b[N],sample[2][N];
struct Bucket {U count,first,last,exact;};
Bucket a[2][4*N+1];
inline bool right(int c){return !c || c>=5;}
inline void need(bool flag){if(!flag)throw std::runtime_error("exchange replay failed");}
template<bool update> inline int trip(){
    int j=O,h=0,k=0;
    do{
        need(j<N && j%W>0 && j%W<W-1 && k<2*N);
        int c=b[j];
        h=(h+(right(c)?1:3))&3;
        if(update)b[j]=c==9?0:c+1;
        j+=delta[h];++k;
    }while(j>=0);
    need(h==2 && k%4==2);
    return 2*k;
}
int main(){
    U t,end,n=0,small=0,examples[2]={},flips[2]={},both[2]={};
    need(std::fread(&t,8,1,stdin)==1 && std::fread(&end,8,1,stdin)==1);
    need(std::fread(b,1,N,stdin)==N);
    int recent=-1,origin=0;
    for(;t<end;++n){
        int c=b[O],side=right(c),s=side?1:-1;
        int pair=b[O+s]==(side?0:4);
        bool steady=c!=0 && c!=4;
        bool swap=pair && steady && right(b[O+2*s])!=side;
        int len=trip<true>();
        if(recent>=0){
            auto &v=a[recent][len];
            if(!v.count++)v.first=t-4;
            v.last=t-4;
            v.exact+=recent && origin==8;
        }
        small+=(len==4);
        if(pair){need(len==4);++flips[side];if(!steady)++both[side];}
        recent=-1;
        if(swap){
            recent=side;origin=c;
            if(!examples[side] && trip<false>()==388){
                examples[side]=t;
                std::memcpy(sample[side],b,N);
                sample[side][O]=c;sample[side][O+s]=side?0:4;
            }
        }
        t+=len;
    }
    need(t==end);
    if(recent>=0){
        auto &v=a[recent][trip<false>()];
        if(!v.count++)v.first=t-4;
        v.last=t-4;v.exact+=recent && origin==8;
    }
    std::printf("%llu %llu %llu %llu %llu %llu %llu %llu\n",n,small,flips[0],flips[1],both[0],both[1],examples[0],examples[1]);
    for(int i=0;i<2;++i)for(int j=0;j<=4*N;++j){
        auto &v=a[i][j];
        if(v.count)std::printf("%d %d %llu %llu %llu %llu\n",i,j,v.count,v.first,v.last,v.exact);
    }
    std::putchar('\n');
    need(std::fwrite(b,1,N,stdout)==N && std::fwrite(sample,N,2,stdout)==2);
}
