// Independent full-board replay. A pose, not a site, is a vertex.
// Toggling a site exchanges its two outgoing edges in the reachable
// heading parity. The second parity is irrelevant to both circuits.
#include <cstdio>
#include <stdexcept>
#include <map>
#include <utility>
using U=unsigned long long;
using D=unsigned char;
constexpr int W=132,N=W*152,H=4*(W*76+55),delta[]={W,1,-W,-1};
D digit[N],turn[N],change[4*N];
int pose[4*N],switches[4*N];
U mark[4*N],seen[N];
void need(bool v){if(!v)throw std::runtime_error("multi-switch check");}
inline bool right(int c){return c==0||c>=5;}
inline int move(int v,bool r){
    int k=v/4,h=((v&3)+(r?1:3))&3;
    need(k>=0 && k<N && k%W && k%W<W-1);
    return (k+delta[h])*4+h;
}
inline int next(int v){need(v>=0&&v<4*N);return move(v,turn[v/4]);}
inline int length(int v){
    int z=v,k=0;
    do{z=next(z);need(++k<=4*N);}while(z!=v);
    return k;
}
// Binary labels are constant on a cycle of the intermediate map.
// The unknowns are one jump per secondary pair plus the label at a.
// Start at A with label 0, then scan the two OLD cycles only.
#include <bitset>
#include <tuple>
#include <algorithm>
int Q[4*N],id[N],component[4*N];
struct Forecast {int count,across,away,other,external;};
template<int K> Forecast predict(int n,int m,int y,int i,int s) {
    using Bits=std::bitset<K>;
    int k=0;
    for(int j=0;j<s;j++){
        int u=switches[j];
        if(u!=i && u!=i+1)id[pose[u]/4]=k++;
    }
    need(k+2==s && k<K);
    Bits eq[K],basis[K],origin,across,home;
    int count[K]={},external=0;
    for(int j=0;j<k;j++)eq[j].set(j);
    across.set(k);
    auto endpoint=[&](int v,Bits &label,bool externalCycle){
        if(v==H)home=label;
        if(seen[v/4]!=seen[pose[i]/4] || v/4==pose[i]/4 || v/4==pose[i+1]/4)return;
        int j=id[v/4];
        need(j>=0 && j<k);
        count[j]++; external+=externalCycle;
        eq[j]^=label;
        label.flip(j);
    };
    for(int j=i;j<n;j++)endpoint(pose[j],origin,false);
    for(int j=0;j<i;j++)endpoint(pose[j],origin,false);
    Bits q=across;
    for(int j=y;j<m;j++)endpoint(Q[j],q,true);
    for(int j=0;j<y;j++)endpoint(Q[j],q,true);
    need((origin^q)==across);
    // The two closing equations coincide since every pair occurs twice.
    eq[k]=origin;
    int rank=0;
    for(int j=0;j<=k;j++){
        if(j<k)need(count[j]==2);
        Bits r=eq[j];
        for(int h=0;h<=k;h++)if(r[h]){
            if(basis[h][h])r^=basis[h];
            else{basis[h]=r;rank++;break;}
        }
    }
    auto diff=[&](Bits r){
        for(int h=0;h<=k;h++)if(r[h]){
            if(!basis[h][h])return 1;
            r^=basis[h];
        }
        return 0;
    };
    return {k+2-rank,diff(across),diff(home),diff(home^across),external};
}
struct Row {
    U eligible,away,joined,extra,ready,keep,wrongSide,pairedOffHome,justTwo,firstReady,firstAway,firstExtra;
};
std::map<std::pair<int,int>,Row> rows;
std::map<std::tuple<int,int,int,int,int,int>,U> strata;
U mid=0,paired=0,closed=0,witness=0;
int trace(int v,int label,U t){
    int z=v,k=0;
    do{
        need(mark[z]==t && !component[z]);
        component[z]=label;
        z=next(z);need(++k<=4*N);
    }while(z!=v);
    return k;
}
void test(U t,int n,int s){
    int i=n/2-1;mid++;
    for(int j=0;j<s;j++){
        int k=pose[switches[j]]/4;
        need(seen[k]!=t);seen[k]=t;
    }
    for(int j=0;j<n;j++){
        int z=pose[j];
        need(next(z)==pose[j+1==n?0:j+1]&&mark[z]!=t);
        mark[z]=t;component[z]=0;
    }
    int A=pose[i],B=pose[i+1],a=A^2,b=B^2;
    if(mark[b]==t)return;
    int m=0,y=0,p=b;
    bool hit=false;
    do{
        need(mark[p]!=t && m<4*N);mark[p]=t;
        Q[m]=p;component[p]=0;
        if(!y&&m>0&&seen[p/4]==t)hit=true;
        p=next(p);++m;
        if(p==a)y=m;
    }while(p!=b);
    if(!y)return;
    ++paired;need(!hit);
    for(int j=0;j<s;j++)if(mark[pose[switches[j]]^2]!=t)return;
    ++closed;
    auto pred=s<=65?predict<64>(n,m,y,i,s):predict<1024>(n,m,y,i,s);
    auto others=[&](){
        for(int j=0;j<s;j++){
            int z=switches[j];
            if(z!=i&&z!=i+1)turn[pose[z]/4]^=1;
        }
    };
    others();
    int c=1,l=trace(H,1,t);
    for(int j=0;j<n;j++)if(!component[pose[j]])trace(pose[j],++c,t);
    for(int j=0;j<m;j++)if(!component[Q[j]])trace(Q[j],++c,t);
    need(component[A]==component[B]&&component[a]==component[b]);
    bool away=component[A]!=1,across=component[A]!=component[a],other=component[a]!=1;
    need(pred.count==c && pred.away==away && pred.across==across && pred.other==other);
    int kind=away?1:!across?2:c!=2?3:0;
    auto &r=rows[{n,s}];++r.eligible;
    r.away+=kind==1;r.joined+=kind==2;r.extra+=kind==3;r.ready+=kind==0;
    r.justTwo+=c==2;
    r.wrongSide+=c==2&&away&&across;
    r.pairedOffHome+=c==2&&away&&!across;
    ++strata[{s,pred.external,c,away,across,other}];
    if(kind==0){
        if(!r.firstReady)r.firstReady=t;
        need(next(A)==B&&l+length(b)==m+n);
        turn[A/4]^=1;turn[B/4]^=1;
        int h=length(H),d=length(B);
        need(h==m+n-1-y&&d==y+1&&((h==m)==(y==n-1)));
        r.keep+=h==m;
        turn[A/4]^=1;turn[B/4]^=1;
    }else if(kind==1&&!r.firstAway)r.firstAway=t;
    else if(kind==3&&!r.firstExtra)r.firstExtra=t;
    if(t<41000100000000ULL && n<=44 && m<=160 && s<=14 && witness<50000){
        printf("W %llu %d %d %d %d %d %d %d %d %d\n",t,n,m,y,s,pred.external,c,away,across,other);
        ++witness;
    }
    others();
}

int main(){
    U t=0,stop=0,trips=0;
    need(fread(&t,8,1,stdin)==1&&fread(&stop,8,1,stdin)==1&&fread(digit,1,N,stdin)==N);
    for(int j=0;j<N;j++)turn[j]=right(digit[j]);
    while(t<stop){
        int z=H,n=0,s=0;
        do{
            need(n<4*N&&z>=0&&z<4*N);
            int j=z/4,c=digit[j];digit[j]=c==9?0:c+1;
            pose[n]=z;
            if((change[n]=(c==0||c==4)))switches[s++]=n;
            z=move(z,right(c));n++;
        }while(z!=H);
        need(n%8==4);
        if(s>2&&change[n/2-1]&&change[n/2])test(t,n,s);
        for(int j=0;j<s;j++)turn[pose[switches[j]]/4]^=1;
        ++trips;t+=n;
    }
    need(t==stop);
    for(int j=0;j<N;j++)need(turn[j]==right(digit[j]));
    printf("T %llu %llu %llu %llu\n",trips,mid,paired,closed);
    for(const auto &[key,r]:rows)printf("R %d %d %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",
        key.first,key.second,r.eligible,r.away,r.joined,r.extra,r.ready,r.keep,r.wrongSide,r.pairedOffHome,r.justTwo,r.firstReady,r.firstAway,r.firstExtra);
    for(const auto &[key,v]:strata){
        auto [s,j,c,d,e,f]=key;
        printf("S %d %d %d %d %d %d %llu\n",s,j,c,d,e,f,v);
    }
    printf("END\n");
    need(fwrite(digit,1,N,stdout)==N);
}
