// Read a checked snapshot, independently recount occupied cells, and collect
// the visited 4-neighbours of the unbounded virgin component.
#define main depth_main
#include "depth.cpp"
#undef main
#include <deque>
int main(int argc,char** argv)try{
    require(argc==3,"frontier WORD SNAPSHOT");
    G g(argv[1]);string hist;
    snapshot(g,argv[1],argv[2],hist,true);
    cout<<g.t<<" "<<g.area()<<" "<<setprecision(12)<<shape(g)<<"\n";
    // Offline only. The rectangle can exceed 2.1 billion cells even if
    // fewer than 2 billion sites have been visited. Every address is 64-bit.
    static_assert(sizeof(I)>=8 && sizeof(size_t)>=8);
    require(min({g.l+G::H,G::H-1-g.r,g.b+G::H,G::H-1-g.u})>=1,"outer rim lacks guard");
    require(G::index(g.l-1,g.b-1)>=0 && G::index(g.r+1,g.u+1)<G::W*G::W,"bounds");
    g.at(g.x,g.y)=1;
    deque<pair<int,int>> q;
    q.emplace_back(g.l-1,g.b-1);g.at(g.l-1,g.b-1)=254;
    while(!q.empty()){
        auto [x,y]=q.front();q.pop_front();
        for(int d=0;d<4;d++){
            int i=x+g.dx[d],j=y+g.dy[d];
            if(i<g.l-1||j<g.b-1||i>g.r+1||j>g.u+1)continue;
            auto& a=g.at(i,j);
            if(a==0){a=254;q.emplace_back(i,j);}
            else if(a<254){a=255;cout<<i<<" "<<j<<"\n";}
        }
    }
    return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
