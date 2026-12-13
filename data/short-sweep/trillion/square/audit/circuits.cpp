#include "grid.hpp"
using namespace std;
using G=Grid<17>;
int main(){
 G g("LRRRRLLR");
 ifstream snap("work/entrance.bin",ios::binary);
 snap.read((char*)(State*)&g,sizeof(State));
 for(int j=g.b;j<=g.u;j++)snap.read((char*)&g.at(g.l,j),g.r-g.l+1);
 if(!snap || g.t!=14087182578LL)return 1;
 ofstream f("work/events"),o("work/cuts");
 int count=0,deep=0;
 while(count<20001){
    if(max(abs(g.x),abs(g.y))>=65000)return 1;
    auto& z=g.at(g.x,g.y);g.n+=!z;
    g.d=(g.d+g.turn[z])&3;z=g.next[z];
    g.x+=g.dx[g.d];g.y+=g.dy[g.d];++g.t;
    if(!g.x||!g.y)g.print(o);
    int depth=min({g.r-g.x,g.x-g.l,g.u-g.y,g.y-g.b});
    deep=max(deep,depth);
    if(depth<0){
        g.r=max(g.r,g.x);g.l=min(g.l,g.x);g.u=max(g.u,g.y);g.b=min(g.b,g.y);
        if(g.d==0)++count;
        f<<count<<" "<<deep<<" ";g.print(f);deep=0;
        if(g.d==0&&(count==1||count==18000||count==18001||count==20000)){
            string path="work/rim"+to_string(count);
            ofstream out(path,ios::binary);
            out.write((char*)(State*)&g,sizeof(State));
            int depth=128;
            for(int j=g.b;j<=g.u;j++){
                if(min(j-g.b,g.u-j)<depth)out.write((char*)&g.at(g.l,j),g.r-g.l+1);
                else{out.write((char*)&g.at(g.l,j),depth);out.write((char*)&g.at(g.r-depth+1,j),depth);}
            }
            if(!out)return 2;g.print(cerr);
        }
    }
 }
}
