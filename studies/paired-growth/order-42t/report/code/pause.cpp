// Replay an unedited home board. Head starts north at the physical origin.
// Inputs are the 16 oriented poses of a rotated / translated pair of circuits.
// Results use departure clocks for the first switch and arrival clocks for returns.
#include <array>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using U = uint64_t;
constexpr int W=132, N=W*152, O=76*W+55;
constexpr int delta[]={W,1,-W,-1}, turn[]={1,3,3,3,3,1,1,1,1,1};
uint8_t d[N], watched[N], member[4*N];
void check(bool ok){if(!ok)throw runtime_error("invalid replay");}
bool left(int i){return turn[d[i]]==3;}
// Forecast protocol. Pause before advancing beyond the opening home,
// then at separation, then at the first changed circuit with equal digits.
// A switch on the old P orbit is necessary for its next orbit to differ.
uint8_t seen[N];
vector<int> occupied;
bool common(int a,int b,int f) {
    for(int x:occupied)seen[x]=0;
    occupied.clear();
    int p=a+delta[f],h=f;
    bool same=false;
    do {
        check((unsigned)p<N && occupied.size()<2*N);
        same|=p==b && h==f;
        seen[p]|=1;occupied.push_back(p);
        h=(h+turn[d[p]])%4;p+=delta[h];
    }while(p!=a+delta[f]||h!=f);
    return same;
}
// Mark the second circuit at separation. The two bits distinguish
// a first change to P, Q, or both. For complete trips there are at
// most two visits per site and no two consecutive turn changes.
void second(int b,int f){
    int p=b,h=f;
    int n=0;
    do {
        check((unsigned)p<N && ++n<=2*N);
        seen[p]|=2;occupied.push_back(p);
        h=(h+turn[d[p]])%4;p+=delta[h];
    }while(p!=b||h!=f);
}
void freeze(char stage,U t,U rank,bool together,int matched){
    cout<<stage<<' '<<t<<' '<<rank<<' '<<together<<' '<<matched<<'\n';
    cout.write((char*)d,N);cout.flush();
    check(cin.get()=='G');
}
int main(){
    U start,limit;
    int a,b,sites[16],head[16];
    check(bool(cin>>start>>limit));
    for(int k=0;k<16;k++){
        int j,h;
        check(bool(cin>>j>>h) && (unsigned)j<N && (unsigned)h<4);
        sites[k]=j;head[k]=h;
        watched[j]=1;member[j*4+h]=1;
    }
    check(cin.get()=='\n');
    cin.read((char*)d,N);
    check(cin.gcount()==N);
    for(auto v:d)check(v<10);
    a=sites[0];b=sites[4];check(d[a]==d[b]);
    watched[b+delta[head[0]]]=2;
    int j=O,h=0;
    U home=start, rank=0, hit=0, opened=0, trip0=0, rank0=0;
    U after=0, split=0, split0=0, rank1=0, disagree=0, desired=0, example=0;
    int who=-1,heading=-1,paired=-1,ua=0,ub=0,ua1=-1,ub1=-1,v0=-1,v1=-1;
    bool active=false, shared=false, following=false; int changed=0;
    for(U t=start;t<limit;++t){
        check((unsigned)j<N);
        int c=d[j];
        if((shared || following) && seen[j] && (c==0||c==4))changed|=seen[j];
        if(watched[j]){
            active=true;
            if(watched[j]==1 && !hit)hit=t;
            if(watched[j]==1 && !opened){
                check(!member[j*4+h]);
                if(c==0 || c==4){
                    check(c==0 && j!=b);
                    opened=t;trip0=home;rank0=rank;who=j;heading=h;
                }
            }
            if(j==a && ((h+turn[c])&3)==((head[0]+1)&3))++ua;
            if(j==b && h==head[4])++ub;
        }
        d[j]=c==9?0:c+1;
        h=(h+turn[c])&3;
        j+=delta[h];
        if(j==O && !h){
            if(active){
                if(opened && !after){
                    check(d[a]==d[b] && ua==0 && ub==0);
                    after=t+1;paired=d[a];
                    shared=common(a,b,head[4]);
                    freeze('O',after,rank,shared,0);
                    if(!shared){second(b,head[4]);following=true;}
                }
                if(!split){
                    check(ua<=1 && ub<=1 && (d[a]==d[b])==(ua==ub));
                    if(d[a]!=d[b]){
                        check(after && after<=home);
                        split=t+1; split0=home;rank1=rank;ua1=ua;ub1=ub;v0=d[a];v1=d[b];
                    }
                }
                if(left(a)!=left(b) && !disagree)disagree=t+1;
                if(left(a) && !left(b)){
                    if(!desired)desired=t+1;
                    if(!example && left(sites[3]) && left(sites[14]) &&
                       left(sites[7]) && left(sites[5])){
                        // The eighth-pose target uses (46,9), one step left of B.
                        // In local coordinates its successor goes down to (46,8).
                        int west=b+delta[head[0]];
                        if(left(west))example=t+1;
                    }
                }
            }
            if(shared && changed){
                check(!split && d[a]==d[b] && ua==ub);
                shared=common(a,b,head[4]);
                if(!shared){
                    freeze('S',t+1,rank,false,ua);
                    second(b,head[4]);
                    following=true;
                }
            }else if(following && (changed || split)){
                following=false;
                if(!split){
                    check(d[a]==d[b] && ua==ub);
                    bool joined=common(a,b,head[4]);
                    freeze('C',t+1,rank,joined,changed);
                }
            }
            changed=0;
            active=false;ua=0;ub=0;home=t+1;++rank;
        }
    }
    for(U v:{home,rank,hit,opened,trip0,rank0,after,split,split0,rank1,disagree,desired,example})cout<<v<<' ';
    for(int v:{who,heading,paired,ua1,ub1,v0,v1})cout<<v<<' ';
    cout<<'\n';
}
