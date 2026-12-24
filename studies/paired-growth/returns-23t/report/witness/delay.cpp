// From the witness directory. Two evolving copies. Both must match all saved poses until the test.
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
using namespace std;
using U=uint64_t;
constexpr int N=20064;
constexpr U t0=22765673076564ULL, t1=22767009205936ULL;
int cell(int x,int y){return (y+76)*132+x+55;}
void need(bool ok){if(!ok)throw runtime_error("comparison failed");}
struct Walk{
    array<unsigned char,N> f;
    int k=cell(0,0),h=0;
    void step(){
        need(unsigned(k)<N);
        auto &v=f[k];
        h=(h+(v>=1&&v<=4?3:1))&3;
        v=(v+1)%10;
        constexpr int ds[]={132,1,-132,-1};
        need(!(h==1 && k%132==131) && !(h==3 && k%132==0));
        k+=ds[h];
    }
    bool marker()const{return k==cell(48,10)&&h==0;}
};
Walk load(U t){
    ifstream in("guard-clocks.txt"),data("guard-boards.bin",ios::binary);
    Walk a;
    for(U u;in>>u;){
        need(bool(data.read((char*)a.f.data(),N)));
        if(u==t)return a;
    }
    throw runtime_error("missing board");
}
Walk edit(Walk a){
    for(int y:{6,-7})for(int x:{42,-49}){
        auto &v=a.f[cell(x,y)];
        v=(v+8)%10;
    }
    return a;
}
int main(){
    Walk a=load(t0),b=edit(a);
    for(U t=t0;t<t1+204;++t){
        if(t==t1){
            need(a.k==cell(0,0)&&a.h==0&&a.f==load(t1).f&&b.f==edit(a).f);
        }
        need((a.f[a.k]!=b.f[b.k])==(t==t0+200||t==t0+299));
        a.step();b.step();
        need(a.h==b.h&&a.k==b.k);
    }
    need(a.k==cell(42,6)&&a.h==2&&a.f[a.k]==1&&b.f[b.k]==9);
    a.step();b.step();
    need(a.k==cell(43,6)&&b.k==cell(41,6));
    cout<<"First different position "<<t1+205<<" after "<<t1+205-t0<<" moves\n";
    int hits=0;
    for(U t=t1+205;t<t1+2256;++t){
        need(!b.marker());
        if(a.marker()){
            need(t==(hits? t1+1368:t1+232));
            ++hits;
        }
        a.step();b.step();
    }
    need(hits==2);
    cout<<"Two measured marker visits vs zero on the edited copy up to "<<t1+2256<<" exclusive\n";
}
