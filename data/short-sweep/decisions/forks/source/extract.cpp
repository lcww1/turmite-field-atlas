#include <cstdlib>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <fstream>
#include <vector>
using namespace std;
int main(int argc,char**argv){
    assert(argc==6||argc==7);
    string w=argv[1],file="work/sides/"+w;
    int h=atoi(argv[2]),limit=atoi(argv[3]);
    const int Q=4096,M=2*Q;
    vector<uint8_t> grid(M*M),codes;
    constexpr int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
    ofstream marks(file+".txt"),reads(file+".bin",ios::binary);
    int x=0,y=0,r=0;
    string init=argv[4];int clock=atoi(argv[5]);assert(init.size()==w.size());
    int base=argc==7?atoi(argv[6]):0;
    for(int i=0;r<limit&&i<base+100000000;i++){
        assert(abs(x)<Q&&abs(y)<Q);
        uint8_t &c=grid[(x+Q)*M+y+Q];if(i>=base)codes.push_back(c);
        h=(h+((i<clock?init:w)[c]=='R'?1:3))%4;c=(c+1)%w.size();
        x+=dx[h];y+=dy[h];
        if(x>r){r=x;marks<<i+1<<" "<<x<<" "<<y<<" "<<h<<"\n";}
    }
    reads.write((char*)codes.data(),codes.size());
}
