// Independent upper-half enumeration. Uses no intermediate or final orbits.
// A singular system signals closed upper loops away from both entry paths.
#include <bitset>
#include <cstdio>
#include <map>
#include <stdexcept>
#include <tuple>
using U=unsigned long long;
constexpr int W=132,N=76*W,H=4*55,delta[]={W,1,-W,-1};
unsigned char board[N];bool rightward[N];
int P[4*N],Q[4*N],which[N],sites[4*N];
U visit[4*N],tog[N];
void need(bool x){if(!x)throw std::runtime_error("upper test");}
inline bool right(int v){return v==0||v>=5;}
inline int succ(int v){
    int j=v/4;need(0<=v&&j<N&&j%W&&j%W<W-1);
    int h=(v+(rightward[j]?1:3))&3;
    return 4*(j+delta[h])+h;
}
inline int prev(int v){
    int h=v&3,j=v/4-delta[h];
    if(j<0){need(h==0);return -1;}
    need(j<N&&j%W&&j%W<W-1);
    return 4*j+((h+(rightward[j]?3:1))&3);
}
template<int K> int loops(U t,int r,int m,int k){
    using B=std::bitset<K>;
    need(k<=K);
    B eq[K],basis[K];
    int seen[K]={};
    for(int j=0;j<k;j++)eq[j].set(j);
    auto scan=[&](int *path,int n){
        B prefix;
        for(int j=0;j<n;j++){
            int x=path[j]/4;
            if(tog[x]!=t)continue;
            int v=which[x];need(v<k);seen[v]++;
            eq[v]^=prefix;prefix.flip(v);
        }
    };
    scan(P,r);scan(Q,m);
    int rank=0;
    for(int j=0;j<k;j++){
        need(seen[j]==2);
        B z=eq[j];
        for(int a=k-1;a>=0;--a)if(z[a]){
            if(basis[a][a])z^=basis[a];
            else{basis[a]=z;rank++;break;}
        }
    }
    return k-rank;
}
using Key=std::tuple<int,int,int,int,int,int>;
std::map<Key,U> groups;
struct Counts{U eligible,away,joined,extra,ready,keep,wrong,off,justTwo,firstReady,firstAway,firstExtra;};
std::map<std::pair<int,int>,Counts> rows;
U mid=0,paired=0,closed=0;
#ifdef COLOUR42
#include "colour42.hpp"
#endif
void analyse(U t,int r,int k){
    int A=P[r-1],a=A^2;
    for(int i=0;i<r;i++){
        int z=P[i];need(visit[z]!=t);visit[z]=t;
        if(i+1<r)need(succ(z)==P[i+1]);
    }
    if(visit[a]==t)return; // The mirror switch is delayed on a repeated site.
    ++mid;
    int start=a,z,steps=0;
    while((z=prev(start))>=0){
        if(z==a)return; // No crossing on the other circuit.
        need(++steps<4*N);start=z;
    }
    need(start!=H);
    int m=0,u=-1,ext=0;
    for(int p=start;p>=0;p=succ(p)){
        need(p<4*N&&visit[p]!=t&&m<4*N);
        if(p==a)u=m;
        visit[p]=t;Q[m++]=p;
    }
    need(u>=0);++paired;
    for(int j=0;j<k;j++){
        int pos=sites[j],x=P[pos]/4;
        if(visit[P[pos]^2]!=t)return;
        need(tog[x]!=t);tog[x]=t;which[x]=j;
    }
    ++closed;
    for(int j=0;j<m;j++)if(tog[Q[j]/4]==t){need(j>u);++ext;}
    int p=k<=64?loops<64>(t,r,m,k):loops<1024>(t,r,m,k);
    int c=2+2*p,s=2+2*k;
    bool away=(p+k)%2,ready=!away&&p==0;
#ifdef COLOUR42
    if(k<=64)colours<64>(t,r,m,k,ext,p,away,r-1==u);
    else colours<1024>(t,r,m,k,ext,p,away,r-1==u);
#endif
    ++groups[{s,ext*2,c,away,!away,1}];
    auto &w=rows[{2*r,s}];
    ++w.eligible;w.away+=away;w.extra+=!away&&!ready;w.ready+=ready;
    w.keep+=ready&&r-1==u;w.justTwo+=p==0;w.off+=p==0&&away;
    if(away&&!w.firstAway)w.firstAway=t;
    if(ready&&!w.firstReady)w.firstReady=t;
    if(!away&&!ready&&!w.firstExtra)w.firstExtra=t;
}
int main(){
    U t=0,end=0,trips=0;
    need(fread(&t,8,1,stdin)==1&&fread(&end,8,1,stdin)==1&&fread(board,1,N,stdin)==N);
    for(int j=0;j<N;j++)rightward[j]=right(board[j]);
    while(t<end){
        int j=55,h=0,r=0,s=0;
        do{
            need(j<N&&j%W&&j%W<W-1&&r<4*N);
            int d=board[j];P[r]=4*j+h;
            if(d==0||d==4)sites[s++]=r;
            ++r;board[j]=d==9?0:d+1;
            h=(h+(right(d)?1:3))&3;j+=delta[h];
        }while(j>=0);
        need(h==2&&r%4==2);
        if(s>=2&&sites[s-1]==r-1)analyse(t,r,s-1);
        for(int i=0;i<s;i++)rightward[P[sites[i]]/4]^=1;
        t+=2*r;trips++;
    }
    need(t==end);
    for(int j=0;j<N;j++)need(rightward[j]==right(board[j]));
    printf("T %llu %llu %llu %llu\n",trips,mid,paired,closed);
    for(const auto &[key,r]:rows)printf("R %d %d %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",
        key.first,key.second,r.eligible,r.away,r.joined,r.extra,r.ready,r.keep,r.wrong,r.off,r.justTwo,r.firstReady,r.firstAway,r.firstExtra);
    for(const auto &[key,q]:groups){
        auto [s,j,c,d,e,f]=key;
        printf("S %d %d %d %d %d %d %llu\n",s,j,c,d,e,f,q);
    }
#ifdef COLOUR42
    emit42();
#endif
    printf("END\n");
    need(fwrite(board,1,N,stdout)==N);
}
