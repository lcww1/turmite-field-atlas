// Independently unstep from the retained LRR checkpoint to preceding heartbeats.
// Uses the original cyclic colours only. Reversal cannot recover visited history.
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <string>
#include <cstdint>
using namespace std;
using U=uint64_t;
void check(bool ok){if(!ok)abort();}
template<class T>T readLE(ifstream& in){
    U value=0;
    for(size_t i=0;i<sizeof(T);i++){int b=in.get();check(b>=0);value|=U(b)<<(8*i);}
    return T(value);
}
U slot(int x,int y){
    check(min(x,y)>=-32768&&max(x,y)<32768);
    return U(x+32768)*65536+(y+32768);
}
int main(int argc,char**argv){
    check(argc==2);
    ifstream f(argv[1],ios::binary);
    check(readLE<unsigned>(f)==0x544d4b01);
    unsigned len=readLE<unsigned>(f);
    f.seekg(len,ios::cur);
    U t=readLE<U>(f);check(t==10000009265152ULL);
    f.seekg(16,ios::cur);
    int x=readLE<int>(f),y=readLE<int>(f),d=f.get();
    check(x==-7306&&y==17878&&d==0);
    f.seekg(81+3*8+17-33,ios::cur);
    auto k=readLE<unsigned>(f);check(k==302236);
    auto *a=(unsigned char*)calloc(1ULL<<32,1);check(a);
    for(unsigned j=0;j<k;++j){
        int x0=64*readLE<int>(f),y0=64*readLE<int>(f);
        unsigned char s[4608];check(bool(f.read((char*)s,sizeof s)));
        for(int i=0;i<4096;++i)a[slot(x0+i%64,y0+i/64)]=s[i];
    }
    int u=0,v=1;
    for(int j=0;j<8;++j){
        U target=(t-1)>>30<<30;
        while(t>target){
            x-=u;y-=v;
            auto &c=a[slot(x,y)];c=(c+2)%3;
            int oldU=u;
            if(c==0){u=v;v=-oldU;}else{u=-v;v=oldU;}
            --t;
        }
        int count[3]={};
        for(int i=-10;i<=10;i++)for(int j=-10;j<=10;j++)++count[a[slot(i,j)]];
        cout<<t<<","<<x<<","<<y<<","<<u<<","<<v<<","<<count[0]<<","<<count[1]<<","<<count[2]<<endl;
    }
    free(a);
}
