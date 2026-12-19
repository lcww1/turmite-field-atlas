// A second replay in McNamara's own RLRLLL convention, y down.
// Run from blank for the fixed clock. Check the complete constrained half-plane.
#include <array>
#include <vector>
#include <string>
#include <fstream>
#include <iostream>
#include <cstdint>
#include <cassert>
using namespace std;
int main() {
    constexpr int width=5001, half=2500, mid=half*width+half;
    vector<unsigned char> plane(width*width);
    for (int i=0;i<width;i++){
        plane[i]=plane[width*(width-1)+i]=255;
        plane[i*width]=plane[i*width+width-1]=255;
    }
    enum {N,E,S,W};
    const int offset[]={-width,1,width,-1};
    const unsigned char right[]={E,S,W,N},left[]={W,N,E,S};
    const string word="RLRLLL";
    struct Transition { int move; unsigned char heading, colour; };
    Transition next[4][6];
    for(int h=0;h<4;h++)for(int v=0;v<6;v++){
        auto out = word[v]=='R'?right[h]:left[h];
        next[h][v]={offset[out],out,static_cast<unsigned char>((v+1)%6)};
    }
    int p=mid,h=N;
    for(int64_t i=0;i<12676478447LL;++i){
        unsigned char v=plane[p];
        if(v>=6){cerr<<"Guard at "<<i<<"\n";return 1;}
        Transition z=next[h][v];
        plane[p]=z.colour;
        h=z.heading;
        p+=z.move;
    }
    if(plane[p]>=6 || p!=mid-1870-1057*width || h!=W)return 2;
    int x,y,dir,rows;
    ifstream f("q2-n107.txt");
    if(!(f>>x>>y>>dir>>rows)||x!=0||y!=20||dir!=W||rows!=290)return 3;
    vector<string> grid(rows);
    for(auto &line:grid)if(!(f>>line)||line.size()!=51)return 4;
    int paint=0;
    for(int j=1-half;j<half;j++)for(int i=1-half;i<=-1870+47;i++){
        int col=i+1870+3,row=j+1077;
        int want=(col>=0 && row>=0 && row<rows)?grid[row][col]-'0':0;
        int have=plane[mid+j*width+i];
        if(want!=have){cerr<<"mismatch "<<i<<" "<<j<<"\n";return 5;}
        paint+=have!=0;
    }
    cout<<"RLRLLL, 12676478447, (-1870,-1057,W), Good(-1870,-1077), nonzero "<<paint<<", zero mismatches.\n";
    return paint!=11667;
}
