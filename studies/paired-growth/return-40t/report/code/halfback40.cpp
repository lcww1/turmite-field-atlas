// Undo complete reflected trips from a symmetric home. For each upper departure,
// the reverse walk on the lower half traverses its reflected edge backwards.
// The colour is read AFTER decrementing the count. Keep every count, including
// untouched cells. Stop at the first whole trip reaching or exceeding the limit.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <stdexcept>
using I=std::int64_t;
constexpr int W=132,A=W*76,O=55,delta[]={W,1,-W,-1};
I a[A],changed[A];
void need(bool b){if(!b)throw std::runtime_error("inverse trip bound");}
int main(int argc,char**argv){
    need(argc==2 && fread(a,8,A,stdin)==A);
    I limit=std::atoll(argv[1]),moves=0,trips=0;
    while(moves<limit){
        int j=O,h=0,n=0;
        do{
            need(j<A && j%W && j%W!=W-1 && a[j]>0 && n<A*4);
            need(changed[j]!=trips+1);
            auto c=--a[j]%10;
            if(c==1 || c==5) changed[j]=trips+1;
            h=(h+((c>=1&&c<=4)?3:1))&3;
            j+=delta[h];++n;
        }while(j>=0);
        need(h==2 && n%4==2);
        moves+=2*n;++trips;
    }
    need(fwrite(&moves,8,1,stdout)==1 && fwrite(&trips,8,1,stdout)==1 && fwrite(a,8,A,stdout)==A);
}
