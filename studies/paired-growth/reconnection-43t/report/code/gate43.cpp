// Exhaust all 2^21 paired site choices on the two full home-cut boards.
// Each assignment follows the literal route from H to its next return.
// Bytes in the output are indexed by mask, offset order from gate43.py.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
#include <bit>
constexpr int W=132,N=20064,H=76*W+55,D[]={W,1,-W,-1};
void need(bool b){if(!b)throw std::runtime_error("passage mismatch");}
using B=unsigned char;
B d[N],f[N],turn[N];
int cells[21],other[21];
int main(){
    need(fread(d,1,N,stdin)==N && fread(f,1,N,stdin)==N);
    need(fread(cells,sizeof(int),21,stdin)==21);
    auto right=[](B b){return b==0||b>=5;};
    int changed=0;
    for(int j=0;j<N;j++){
        need(d[j]<=9 && f[j]<=9);
        turn[j]=right(d[j])?1:3;
        changed+=right(d[j])!=right(f[j]);
    }
    need(changed==42);
    for(int i=0;i<21;i++){
        int j=cells[i],q=other[i]=(151-j/W)*W+j%W;
        need(j>=76*W && j<N && d[j]==d[q] && f[j]==f[q] && right(d[j])!=right(f[j]));
        for(int a=0;a<i;a++)need(cells[a]!=j);
    }
    for(unsigned mask=0;mask<(1u<<21);mask++){
        for(unsigned m=mask^(mask?mask-1:0);m;m&=m-1){
            int i=std::countr_zero(m);
            turn[cells[i]]^=2;turn[other[i]]^=2;
        }
        int v=H,h=0,len=0; bool found=false;
        do {
            need(0<=v && v<N && v%W && v%W<W-1 && len<4*N);
            if(v==H+46*W-6 && h==0)found=true;
            h=(h+turn[v])&3;v+=D[h];++len;
        }while(v!=H||h!=0);
        need(fputc(found,stdout)!=EOF);
    }
}
