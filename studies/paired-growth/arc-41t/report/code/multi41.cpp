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
// Optional second pass. Detect switches in the open arc, then
// independently compare the ordered arc in the intermediate layout.
bool detail=false;
int oldArc[4*N];
struct Detail{
    U paired,touchPaired,closed,touchClosed,prepared,touchPrepared,changedOrder;
    U away,joined,split,extra;
};
std::map<std::pair<int,int>,Detail> details;
struct Row{
    U delayed,mid,original,paired,closed,prepared,altered,misclass,keep,nontrivial,first,firstDiff,firstMiss;
};
std::map<std::pair<int,int>,Row> rows;
void test(U t,int n,int s){
    int i=n/2-1;
    Row &v=rows[{n,s}];++v.mid;
    for(int j=0;j<s;j++){
        int k=pose[switches[j]]/4;
        if(seen[k]==t)return;
        seen[k]=t;
    }
    for(int j=0;j<n;j++){
        int z=pose[j];
        if(next(z)!=pose[j+1==n?0:j+1])return;
        need(mark[z]!=t);mark[z]=t;
    }
    ++v.original;
    int A=pose[i],B=pose[i+1],a=A^2,b=B^2;
    if(mark[b]==t)return;
    int m=0,y=0,p=b;
    bool hit=false;
    do{
        need(mark[p]!=t);mark[p]=t;
        if(detail&&!y){
            oldArc[m]=p;
            if(m>0&&seen[p/4]==t)hit=true;
        }
        p=next(p);need(++m<=4*N);
        if(p==a)y=m;
    }while(p!=b);
    if(!y)return;
    ++v.paired;
    Detail *stat=detail&&s>2?&details[{n,s}]:nullptr;
    if(stat){++stat->paired;stat->touchPaired+=hit;}
    for(int j=0;j<s;j++)if(mark[pose[switches[j]]^2]!=t)return;
    ++v.closed;
    if(stat){++stat->closed;stat->touchClosed+=hit;}
    auto others=[&](){
        for(int j=0;j<s;j++){
            int z=switches[j];
            if(z!=i&&z!=i+1)turn[pose[z]/4]^=1;
        }
    };
    others();
    bool hasA=false,inside=false;
    int n0=0,m0=0,y0=0;
    bool diff=false;
    p=H;
    do{
        need(mark[p]==t);hasA|=(p==A);inside|=(p==b);
        p=next(p);need(++n0<=4*N);
    }while(p!=H);
    p=b;
    do{
        need(mark[p]==t);
        if(stat&&!y0&&(m0>=y||oldArc[m0]!=p))diff=true;
        p=next(p);need(++m0<=4*N);
        if(p==a)y0=m0;
    }while(p!=b);
    if(stat){
        if(!hasA)++stat->away;
        else if(inside)++stat->joined;
        else if(!y0)++stat->split;
        else if(n0+m0!=n+m)++stat->extra;
        else{
            ++stat->prepared;stat->touchPrepared+=hit;
            stat->changedOrder+=(diff||y0!=y);
            need(hit==(diff||y0!=y));
        }
    }
    if(hasA&&!inside&&y0&&n0+m0==n+m){
        ++v.prepared;
        need(next(A)==B);
        turn[A/4]^=1;turn[B/4]^=1;
        int l=length(H),r=length(B);
        need(l==m+n-1-y0&&r==1+y0);
        need((l==m)==(y0==n-1)&&(l==m)==(r==n));
        turn[A/4]^=1;turn[B/4]^=1;
        if(y!=y0){++v.altered;if(!v.firstDiff)v.firstDiff=t;}
        if((l==m)!=(y==n-1)){++v.misclass;if(!v.firstMiss)v.firstMiss=t;}
        if(l==m){
            ++v.keep;
            if(n!=m){++v.nontrivial;if(!v.first)v.first=t;}
        }
    }
    others();
}
int main(int argc,char**){
    detail=argc==2;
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
        if(s>=2&&change[n/2-1]&&change[n/2])test(t,n,s);
        if(s==2&&change[n/2-1]&&!change[n/2]){
            int i=n/2-1;
            need(switches[0]==i&&switches[1]>i+1);
            need(pose[switches[1]]/4==pose[i+1]/4);
            bool earlier=false;
            for(int l=0;l<i;l++)earlier|=(pose[l]==(pose[i]^2));
            need(earlier);
            ++rows[{n,s}].delayed;
        }
        for(int j=0;j<s;j++)turn[pose[switches[j]]/4]^=1;
        ++trips;t+=n;
    }
    need(t==stop);
    for(int j=0;j<N;j++)need(turn[j]==right(digit[j]));
    printf("%llu\n",trips);
    for(const auto &[key,v]:rows)printf("%d %d %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",
        key.first,key.second,v.delayed,v.mid,v.original,v.paired,v.closed,v.prepared,v.altered,v.misclass,v.keep,v.nontrivial,v.first,v.firstDiff,v.firstMiss);
    if(detail)for(const auto &[key,q]:details)
        fprintf(stderr,"%d %d %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",
          key.first,key.second,q.paired,q.touchPaired,q.closed,q.touchClosed,q.prepared,
          q.touchPrepared,q.changedOrder,q.away,q.joined,q.split,q.extra);
    printf("END\n");
    need(fwrite(digit,1,N,stdout)==N);
}
