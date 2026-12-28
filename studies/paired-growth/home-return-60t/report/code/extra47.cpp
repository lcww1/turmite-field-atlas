// Reduced exact walk for a race among reflection-paired guards at home.
// Input carries no answer or mid-run boards. The origin has y=0.
// Only complete trips are doubled. Return the full upper board at the end of the first trip with a watched change.
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <stdexcept>
#include <chrono>
using namespace std;
using U=uint64_t;
using D=unsigned char;
constexpr int W=132,area=76*W,origin=55;
constexpr int delta[]={W,1,-W,-1};
constexpr int offset[]={-1,0,1,W-1,W,W+1};
D field[area],ports[area];
struct Patch{D cells[6];};
struct Jump{
    Patch out;
    int stop,heading,partial,steps,homes;
};
Jump table[1000000];
void check(bool b){if(!b)throw runtime_error("tile bounds");}
static inline int key(Patch p){
    int v=0;
    for(int j=0;j<6;++j)v=v*10+p.cells[j];
    return v;
}
static inline int turn(D v){return v>=1 && v<=4?-1:1;}
static inline D inc(D v){return v==9?0:v+1;}
Jump compute(Patch p){
    int i=origin,h=0,n=0,partial=0,count=0;
    for(;;){
        if(i<0){
            check(h==2 && partial%4==2);
            partial=0;i=origin;h=0;count++;
        }
        int j=0;
        while(j<6 && origin+offset[j]!=i)++j;
        if(j==6)return {p,i,h,partial,n,count};
        check(++n<10000);
        ++partial;
        D c=p.cells[j];p.cells[j]=inc(c);
        h=(h+turn(c))&3;
        i+=delta[h];
    }
}
int main(int argc,char**argv){
    U limit=argc>1?strtoull(argv[1],nullptr,10):1000000000000ull;
    check(fread(field,1,area,stdin)==area && fread(ports,1,area,stdin)==area);
    bool use=true;
    for(int k:offset)if(ports[origin+k])use=false;
    U moves=0,trips=0,internal=0;
    int span=0,hit=0;
    while(moves<limit){
        int h=0,i=origin,k=0;
        if(use){
            Patch p;
            for(int j=0;j<6;++j)p.cells[j]=field[origin+offset[j]];
            Jump &a=table[key(p)];
            if(!a.steps)a=compute(p);
            for(int j=0;j<6;++j)field[origin+offset[j]]=a.out.cells[j];
            internal+=a.homes;
            moves+=2*(a.steps-a.partial);trips+=a.homes;
            h=a.heading;i=a.stop;k=a.partial;
        }
        while(i>=0){
            check(i<area && i%W>0 && i%W<W-1);
            D c=field[i];
            if(ports[i] && (c==0 || c==4 || ports[i]==2))hit=1;
            field[i]=inc(c);h=(h+turn(c))&3;
            i+=delta[h];++k;
        }
        check(h==2 && k%4==2);
        span=2*k;
        moves+=span;++trips;
        if(hit)break;
    }
    printf("%d %llu %llu %llu %d\n",hit,(unsigned long long)moves,
        (unsigned long long)trips,(unsigned long long)internal,span);
    check(fwrite(field,1,area,stdout)==area);
    return 0;
}
