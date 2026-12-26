// Two adjacent exchanges. Input and output are upper halves at home.
// A digit increment changes a turn only on 0 and 4. Where there is exactly
// one such upper read and it is last, undo its turn to recover the entire
// pre-trip frozen successor map, including the reflection below the seam.
#include <cstdio>
#include <cstdint>
#include <stdexcept>
using U=unsigned long long;
constexpr int W=132,N=W*76,O=55,delta[]={W,1,-W,-1};
using D=unsigned char;
D b[N];
inline void need(bool v){if(!v)throw std::runtime_error("seam test");}
inline bool right(int c){return c==0||c>=5;}
inline int code(int j,int h){return (N+j)*4+h;}
inline int next(int p){
    int j=p/4,h=p%4;
    need(j>=0 && j<2*N && j%W>0 && j%W<W-1);
    int k=j>=N?j-N:(75-j/W)*W+j%W;
    h=(h+(right(b[k])?1:3))&3;
    return 4*(j+delta[h])+h;
}
inline int length(int p){
    int n=0,v=p;
    do{v=next(v);need(++n<=8*N);}while(v!=p);
    return n;
}
struct Row {
    U trips,sole,last,internal,separate,valid,lose,gain,unequal,keep,equalKeep;
    U first[4];
};
Row rows[4*N+1];
int main(){
    U t=0,stop=0;
    need(fread(&t,8,1,stdin)==1 && fread(&stop,8,1,stdin)==1 && fread(b,1,N,stdin)==N);
    const int H=code(O,0);
    while(t<stop){
        int j=O,h=0,r=0,k=0,ph=0,c=0,changes=0;
        do{
            need(j<N && j%W>0 && j%W<W-1 && r<2*N);
            k=j;ph=h;c=b[j];b[j]=c==9?0:c+1;
            changes+=(c==0||c==4);
            h=(h+(right(c)?1:3))&3;j+=delta[h];++r;
        }while(j>=0);
        need(h==2 && r%4==2);
        int n=2*r;
        Row &v=rows[n];
        ++v.trips;
        if(changes==1){
            ++v.sole;
            if(c==0||c==4){
                ++v.last;
                need(k>=0&&k<W&&(ph==1||ph==3));
                int A=code(k,ph),B=code(j,2),Qa=A^2,Qb=B^2;
                b[k]=c;
                need(next(A)==B && length(H)==n);
                int p=Qb,m=0,y=0;bool inside=false;
                do{
                    p=next(p);need(++m<=8*N);
                    if(p==Qa)y=m;
                    inside|=(p==H);
                }while(p!=Qb);
                b[k]=c+1;
                if(inside)++v.internal;
                else if(!y)++v.separate;
                else{
                    ++v.valid;
                    int home=length(H),piece=length(B);
                    need(home==n-1+m-y&&piece==y+1);
                    need((home==m)==(y==n-1) && (piece==n)==(home==m));
                    v.lose+=home<m;v.gain+=home>m;v.unequal+=n!=m;
                    v.keep+=home==m;v.equalKeep+=home==m&&n==m;
                    int i=home<m?0:home>m?1:n==m?2:3;
                    if(!v.first[i])v.first[i]=t;
                }
            }
        }
        t+=n;
    }
    need(t==stop);
    for(int i=0;i<=4*N;i++){
        Row &v=rows[i];
        if(v.trips)printf("%d %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",
            i,v.trips,v.sole,v.last,v.internal,v.separate,v.valid,v.lose,v.gain,v.unequal,v.keep,v.equalKeep,
            v.first[0],v.first[1],v.first[2],v.first[3]);
    }
    printf("END\n");
    need(fwrite(b,1,N,stdout)==N);
}
