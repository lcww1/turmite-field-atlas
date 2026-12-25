// Reduced exact walk for a race among reflection-paired guards at home.
// Input carries no answer or mid-run boards. The origin has y=0.
// Only complete trips are doubled. Stop at the first upper switch.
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
    for(int k:offset)check(!ports[origin+k]);
    U moves=0,trips=0,calls=0,skipped=0,seen=0,miss=0;
    int maxskip=0;auto start=chrono::steady_clock::now();
    U report=10000000000ull;
    while(moves<limit){
        Patch p;
        for(int j=0;j<6;++j)p.cells[j]=field[origin+offset[j]];
        Jump &a=table[key(p)];
        if(!a.steps){a=compute(p);++miss;}
        for(int j=0;j<6;++j)field[origin+offset[j]]=a.out.cells[j];
        ++calls;skipped+=a.homes;
        if(a.homes>maxskip)maxskip=a.homes;
        moves+=2*(a.steps-a.partial);trips+=a.homes;
        int h=a.heading,i=a.stop,k=a.partial;
        while(i>=0){
            check(i<area && i%W>0 && i%W<W-1);
            D c=field[i];
            if(ports[i] && (c==0||c==4)){
                check(ports[i]==h+1);
                printf("%llu %llu %llu %d %d %d %d %llu %llu %llu %llu %d\n",
                    (unsigned long long)trips,(unsigned long long)moves,(unsigned long long)(moves+k),
                    i%W-55,i/W,h,c,(unsigned long long)calls,(unsigned long long)skipped,
                    (unsigned long long)seen,(unsigned long long)miss,maxskip);
                return 0;
            }
            field[i]=inc(c);h=(h+turn(c))&3;
            i+=delta[h];++k;
        }
        check(h==2 && k%4==2);
        moves+=2*k;++trips;seen+=k-a.partial;
        if(moves>=report){
            fprintf(stderr,"%llu moves, %llu trips, %llu jumps, %.2f seconds\n",
              (unsigned long long)moves,(unsigned long long)trips,(unsigned long long)skipped,
              chrono::duration<double>(chrono::steady_clock::now()-start).count());
            report+=10000000000ull;
        }
    }
    printf("quiet %llu %llu\n",(unsigned long long)moves,(unsigned long long)trips);
    check(fwrite(field,1,area,stdout)==area);
    return 0;
}
