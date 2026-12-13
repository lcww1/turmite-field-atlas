// Reproduce one unedited board at a selected failing read. Output
// coarsened cell counts in 16 x 16 blocks for the comparison figure.
#include <algorithm>
#include <array>
#include <cstdlib>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>

using namespace std;
using cell=uint8_t;
constexpr int C=2560,N=2*C,K=16;
constexpr int D[4]={N,1,-N,-1};
static cell grid[N*N];
int main(int argc,char** argv)try{
    if(argc!=7)throw runtime_error("word clock x y heading colour");
    string w=argv[1];
    int m=w.size(),z=C*N+C,h=0;
    cell next[64],turn[64];
    for(int i=0;i<=m;i++){next[i]=i%m+1;turn[i]=(w[i%m]=='R'?1:3);}
    long long remaining=stoll(argv[2]);
    while(remaining){
        int margin=min({z%N,N-1-z%N,z/N,N-1-z/N,512});
        if(margin<=0)throw runtime_error("figure margin");
        int batch=min<long long>(remaining,margin);
        remaining-=batch;
        while(batch--){
            cell old=grid[z];
            grid[z]=next[old];
            h=(h+turn[old])%4;
            z+=D[h];
        }
    }
    if(z%N-C!=stoi(argv[3])||z/N-C!=stoi(argv[4])||h!=stoi(argv[5])||grid[z]%m!=stoi(argv[6]))
        throw runtime_error("current state");
    cout<<"east,north,departed,nonzero\n";
    for(int y=0;y<N;y+=K)for(int x=0;x<N;x+=K){
        int n=0,q=0;
        for(int j=y;j<y+K;j++)for(int i=x;i<x+K;i++){
            cell a=grid[j*N+i];n+=a!=0;q+=a!=0&&a!=m;
        }
        if(n)cout<<x-C<<','<<y-C<<','<<n<<','<<q<<'\n';
    }
}catch(const exception& e){cerr<<e.what()<<'\n';return 1;}
