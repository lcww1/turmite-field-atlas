// Full board from the 40T cut, no use of home reflection.
#include <cstdio>
#include <stdexcept>
using U=unsigned long long;
constexpr int W=132,N=W*152,H=76*W+55,delta[]={W,1,-W,-1};
unsigned char d[N];
void need(bool ok){if(!ok)throw std::runtime_error("physical replay");}
int main(int argc,char**){
    need(fread(d,1,N,stdin)==N);
    U t=40000000000000ULL,end=0;
    int j=H+2,h=2;
    U cap=40010000000000ULL;
    if(argc==2){
        int x=0,y=0;
        need(fread(&t,8,1,stdin)==1&&fread(&x,4,1,stdin)==1&&fread(&y,4,1,stdin)==1&&fread(&h,4,1,stdin)==1);
        need(t>=40000000000000ULL&&t<41000000000000ULL&&x>=-55&&x<=76&&y>=-76&&y<=75&&h>=0&&h<4);
        j=H+x+y*W;cap=t+10000000000ULL;
    }
    while(fread(&end,8,1,stdin)==1){
        need(t<end&&end<=cap);
        for(;t<end;t++){
            need(j>=0&&j<N&&j%W>0&&j%W<W-1);
            int c=d[j];d[j]=(c==9?0:c+1);h=(h+(c==0||c>=5?1:3))&3;
            j+=delta[h];
        }
        need(j==H&&h==0);
        need(fwrite(&t,8,1,stdout)==1&&fwrite(d,1,N,stdout)==N);
    }
}
