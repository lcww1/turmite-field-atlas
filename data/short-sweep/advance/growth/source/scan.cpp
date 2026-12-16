// Rotated frame for the exceptional 19-letter start. North maps to south.
// Record each first entry at a larger x, and the first north-going crossing.
#define main prior_main
#include "depth.cpp"
#undef main
int main(){
    string w="LLRLRRLLLRLLLLLLLLL";
    G g(w);g.d=2;
    int side=0;I entry=0,base=1,first=0,top=0;int y=0;
    constexpr int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
    cout<<"column,clock,start_y,visited,first_cross,cross_gain,steps,new_sites\n";
    while(g.t<4000000000LL){
        require(abs(g.x)<32500&&abs(g.y)<32500,"grid");
        auto& v=g.at(g.x,g.y);
        g.n+=!v;g.d=(g.d+g.turn[v])&3;v=g.next[v];
        g.x+=dx[g.d];g.y+=dy[g.d];++g.t;
        if(g.x>side){
            if(side)cout<<side<<','<<entry<<','<<y<<','<<base<<','<<first<<','<<top<<','<<g.t-entry<<','<<g.area()-base<<'\n';
            side=g.x;y=g.y;entry=g.t;base=g.area();first=top=0;
        }
        if(!first&&g.y>=side-2&&side>=10){
            first=g.t-entry;top=g.area()-base;
        }
    }
    cerr<<side<<' '<<entry<<' '<<base<<' '<<g.x<<' '<<g.y<<' '<<g.d<<' '<<g.area()<<'\n';
    require(g.x==19922&&g.y==-472&&g.d==2&&g.area()==396455108,"endpoint");
}
