// Search the measured 12-step shape and its six switch sites.
// For each match, check the four opposite poses occur in the required order
// in one other cycle. Compare predicted lengths with both new frozen cycles.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
#include <algorithm>
using U=unsigned long long;
constexpr int W=132,N=W*76,O=55,delta[]={W,1,-W,-1};
using D=unsigned char;
D b[N];
inline void need(bool v){if(!v)throw std::runtime_error("transfer check");}
inline bool right(int v){return v==0 || v>=5;}
inline int code(int j,int h){return (N+j)*4+h;}
constexpr int q8=4*(N+O-2*W)+0,q6=4*(N+O+1-W)+0,q5=4*(N+O+1)+3,q3=4*(N+O+W)+3;
constexpr int U43=4*(N+O+43+W)+2,L43=4*(N+O+43-2*W)+1;
inline int next(int p){
    int j=p/4,h=p%4;
    need(j>=0 && j<2*N && j%W>0 && j%W<W-1);
    int k=j>=N?j-N:(75-j/W)*W+j%W;
    h=(h+(right(b[k])?1:3))&3;
    return 4*(j+delta[h])+h;
}
inline int length(int p){
    int n=0,v=p;
    do{v=next(v);need(++n<=4*N);}while(v!=p);
    return n;
}
int main(){
    U t,stop;
    need(fread(&t,8,1,stdin)==1 && fread(&stop,8,1,stdin)==1 && fread(b,1,N,stdin)==N);
    U n=0,twelve=0,candidate=0,ordered=0,preserved=0,big=0,exact=0,both=0,first=0,focus=0;
    while(t<stop){
        bool test=b[O]==3 && b[O+W]==0 && b[O+1]==0 && b[O-1]>=5 && b[O+W-1]>=5;
        int old=0,y=0;bool pair=false;
        if(test){
            ++candidate;
            int p=q8,k=0,a=0,c=0,d=0,u=0,l=0;
            do{
                p=next(p);need(++k<=4*N);
                if(p==q6)a=k;
                if(p==q5)c=k;
                if(p==q3)d=k;
                if(p==U43)u=k;
                if(p==L43)l=k;
            }while(p!=q8);
            if(a>0 && a<c && c<d){
                old=k;y=c-a;ordered++;pair=u && l && !(u>a&&u<=c) && !(l>a&&l<=c);
                if(y==11){
                    preserved++;
                    if(old==868){
                        big++;
                        if(b[O-1]==6&&b[O+W-1]==8)exact++;
                        if(pair){if(!both)first=t;both++;if(t==39117280675316ULL)focus++;}
                    }
                }
            }
        }
        int j=O,h=0,m=0;
        do{
            need(j<N && j%W>0 && j%W<W-1 && m<2*N);
            int c=b[j];b[j]=c==9?0:c+1;
            h=(h+(right(c)?1:3))&3;j+=delta[h];m++;
        }while(j>=0);
        need(h==2 && m%4==2 && (!test||m==6));
        if(old)need(length(code(O,0))==old-y+11 && length(code(O+1-W,2))==y+1);
        t+=2*m;++n;twelve+=m==6;
    }
    need(t==stop);
    printf("%llu %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",n,twelve,candidate,ordered,preserved,big,exact,both,first,focus);
    need(fwrite(b,1,N,stdout)==N);
}
