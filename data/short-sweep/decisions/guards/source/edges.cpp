// Independent short scan. Clock records an arrival at a new extremal row or column.
// Physical north is +y, and the only frame transform is a quarter turn to put
// the outward record direction on +x.
#include <cstdio>
#include <cassert>
#include <cstdint>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;
int main(int argc,char **argv){
    assert(argc==2);
    string w=argv[1];
    assert(w.size()==21 && w.find_first_not_of("LR")==string::npos);
    constexpr int R=3800,M=2*R+1;
    vector<uint8_t> board(M*M);
    int a=1,x=0,y=0,h=0;
    // 1..21 encode actual colour 0..20 at sites already departed. Unvisited sites store 0.
    int best[4]={};
    constexpr int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
    puts("rotated_north,column,level,clock,area");
    for(int t=1;t<=150000000;t++){
        auto &p=board[(y+R)*M+x+R];
        int c=p?p-1:0;
        p=1+(c+1)%21;
        h=(h+(w[c]=='L'?3:1))%4;
        x+=dx[h];y+=dy[h];
        if(!board[(y+R)*M+x+R])a++;
        const int frame=(1-h+4)%4;
        int col=x*dx[h]+y*dy[h],level=-x*dy[h]+y*dx[h];
        if(col>best[frame]){
            best[frame]=col;
            printf("%d,%d,%d,%d,%d\n",frame,col,level,t,a);
        }
        if(col>=R)break;
    }
}
