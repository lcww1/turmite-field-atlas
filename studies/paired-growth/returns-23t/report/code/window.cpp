// Fill gaps where a target cycle leaves the monitored outer band.
// Rebuild the frozen target cycle whenever a write could alter it.
#include <array>
#include <iostream>
#include <fstream>
#include <cstdint>
#include <stdexcept>
using namespace std;
using U=uint64_t;
constexpr int N=20064,origin=76*132+55;
constexpr int ds[]={132,1,-132,-1};
using Field=array<unsigned char,N>;
void need(bool b){ if(!b)throw runtime_error("mismatch"); }
int turn(int h,int c){return (h+(c>=1&&c<=4?3:1))&3;}
int main(int argc,char**argv){
    need(argc==6);
    ofstream save(argv[5],ios::binary);
    save.exceptions(ios::badbit|ios::failbit);
    U saved=0;
    array<int,2*N> path;
    U t=stoull(argv[1]),u=stoull(argv[2]),home=t;
    int site=stoi(argv[3]),heading=stoi(argv[4]);
    Field f,b,mask;cin.read((char*)f.data(),N);cin.read((char*)b.data(),N);need(bool(cin));
    auto rebuild=[&](){
        mask.fill(0);
        int k=site,h=heading,n=0;
        bool linked=false;
        do {
            need(unsigned(k)<N && ++n<=2*N);
            mask[k]=1;
            if(k==origin && h==0) linked=true;
            h=turn(h,f[k]);k+=ds[h];
        }while(k!=site||h!=heading);
        return linked;
    };
    bool linked=rebuild();
    int k=origin,h=0;
    for(;t<u;++t){
        if(k==origin&&h==0)home=t;
        need(unsigned(k)<N);
        need(t-home<path.size());
        path[t-home]=k;
        int c=f[k];
        f[k]=(c+1)%10;
        if(mask[k]&&(c==0||c==4)){
            bool after=rebuild();
            if(after!=linked)cout<<t<<' '<<home<<' '<<k<<' '<<h<<' '<<c<<' '<<after<<'\n';
            if(after!=linked && saved!=home){
                auto d=f;
                for(U j=0;j<=t-home;++j){
                    auto &v=d[path[j]];
                    v=(v+9)%10;
                }
                save.write((char*)d.data(),N);
                saved=home;
            }
            linked=after;
        }
        h=turn(h,c);k+=ds[h];
    }
    need(k==origin&&h==0&&f==b);
}
