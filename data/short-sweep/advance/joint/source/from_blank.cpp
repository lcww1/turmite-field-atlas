// Separate top-down LLRR prefix producing a compatible state at the
// discovery preceding 130 billion moves. No input checkpoint.
#include <cassert>
#include <iostream>
#include <cstdint>
#include <vector>
using namespace std;
int main(){
    constexpr int W=8192,H=W/2,Z=(H-1)*W+H;
    constexpr int delta[4]={-W,1,W,-1};
    vector<unsigned char> v(W*W);
    for(int i=0;i<W;i++)v[i]=v[W*(W-1)+i]=v[i*W]=v[i*W+W-1]=128;
    uint64_t t=0,area=0,laps=0;
    int z=Z,d=0;
    auto go=[&](){
        int c=v[z];
        assert(c<5);
        area+=!c;
        d=(d+((c==3||c==4)?1:3))&3;
        v[z]=(c%4)+1+(c==0);
        z+=delta[d];++t;
        laps+=(z==Z&&d==0);
    };
    for(int k=1;k<=12;k++){
        while(t<k*10000000000ULL)go();
        cerr<<t<<" "<<area<<" "<<z%W-H<<" "<<(H-1)-z/W<<" "<<d<<endl;
    }
    while(t<129999622123ULL)go();
    assert(!v[z]&&area==6679851);
    cerr<<t<<" "<<area<<" "<<z%W-H<<" "<<(H-1)-z/W<<" "<<d<<" "<<laps<<endl;
    cout<<"LLRR "<<t<<" "<<area<<" "<<z%W-H<<" "<<(H-1)-z/W<<" "<<d<<" "<<laps<<" "<<W<<"\n";
    for(int y=-H;y<H;y++){
        vector<unsigned char> row(W,128);
        if(y==-H||y==H-1){cout.write((char*)row.data(),W);continue;}
        for(int i=1;i<W-1;i++){
            int c=v[(H-1-y)*W+i];
            assert(c!=128);
            row[i]=c?3+c:0;
        }
        cout.write((char*)row.data(),W);
    }
    assert(cout.flush());
}
