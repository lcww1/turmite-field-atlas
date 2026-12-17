// A separate physical replay in the requested search frame, stored x-major.
// Bit 7 records all departures even at colour zero.
#include <cstdlib>
#include <string>
#include <cstdio>
#include <cstdint>
#include <cassert>
#include <vector>
using namespace std;
int main(int argc, char** argv){
    assert(argc==4);
    const string word=argv[1];
    int d=atoi(argv[2]),limit=atoi(argv[3]);
    const int R=5200,S=2*R+1;
    assert(0<=d && d<4 && word.size()==21 && 0<limit && limit<R);
    vector<uint8_t> cells(S*S);
    int x=0,y=0,m=0,area=1;
    puts("rotated_north,column,level,clock,area");
    for(int t=0;t<400000000 && m<limit;t++){
        uint8_t &a=cells[(x+R)*S+(y+R)];
        int r=a&127;
        assert(r<21);
        a=128 | (r==20 ? 0 : r+1);
        d=(d+(word[r]=='R'?1:3))&3;
        switch(d){case 0: ++y;break;case 1: ++x;break;case 2: --y;break;case 3: --x;break;}
        assert(abs(x)<R && abs(y)<R);
        if(!(cells[(x+R)*S+(y+R)]&128)) ++area;
        if(x>m){
            m=x;
            assert(d==1);
            printf("%s,%d,%d,%d,%d\n",argv[2],x,y,t+1,area);
        }
    }
    assert(m==limit);
}
