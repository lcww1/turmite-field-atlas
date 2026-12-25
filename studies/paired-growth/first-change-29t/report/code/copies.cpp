// Replay a single substitution from the specified home. The unchanged
// board and the copy differ at most at site c until their first turn gap.
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <stdexcept>
using namespace std;
using U = uint64_t;
constexpr int W=134, origin=77*W+56;
constexpr int stride[]={W,1,-W,-1},turn[]={1,3,3,3,3,1,1,1,1,1};
int padded(int j){return (j/132+1)*W+j%132+1;}
int main(){
    U start;
    int a,k,c,u;
    if(!(cin>>start>>a>>k>>c>>u) || cin.get()!='\n')return 2;
    array<unsigned char,154*W> d;
    d.fill(255);
    for(int i=0;i<20064;i++){
        int w=cin.get();
        if(w<0||w>9)return 2;
        d[padded(i)]=w;
    }
    a=padded(a);
    int b=a-stride[k],p=4*(a+stride[k])+k,q=4*b+k;
    int ref=0;
    if(c>=0){
        c=padded(c);
        if(c==a || c==b || u<0 || u>9)return 2;
        ref=d[c];
        if(ref==u || (u-ref)%2 || turn[u]!=turn[ref])return 2;
        d[c]=u;
    }
    if(d[a]!=d[b])return 2;
    U t=start,last=t,trip=0,visits=0,first=0,diff=0;
    int j=origin,h=0,seen=0,at=0;
    auto output=[&](int status,int solo){
        cout<<status<<' '<<last<<' '<<trip<<' '<<solo<<' '<<first<<' '<<diff<<' '<<at<<' '<<t<<'\n';
    };
    while(t<start+1000000000ULL){
        int v=d[j];
        if(v>9){output(2,0);return 0;}
        if(j==c && !diff){
            if(!visits)first=t;
            ++visits;
            if(turn[v]!=turn[ref]){diff=t;at=visits;}
            ref=(ref+1)%10;
        }
        if(4*j+h==p)seen|=1;
        if(4*j+h==q)seen|=2;
        d[j]=v==9?0:v+1;
        h=(h+turn[v])&3;
        j+=stride[h];++t;
        if(j==origin && h==0){
            ++trip;last=t;
            bool solo=seen==1 || seen==2;
            if((d[a]!=d[b])!=solo){output(3,0);return 0;}
            if(solo){output(1,seen==1?1:-1);return 0;}
            seen=0;
        }
    }
    output(0,0);
}
