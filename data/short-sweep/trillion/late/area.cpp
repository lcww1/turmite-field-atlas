#define main depth_main
#include "depth.cpp"
#undef main
#include <map>
#include <set>
struct Point {int x,y,h,c; I added;};
int main(int argc,char** argv)try{
    require(argc==6,"area WORD SNAPSHOT P DX DY");
    string word=argv[1],history;
    int p=stoi(argv[3]),dx=stoi(argv[4]),dy=stoi(argv[5]),m=word.size();
    G g(word);
    snapshot(g,word,argv[2],history,true);
    require(screen(g,m)==to_string(p)+" "+to_string(dx)+" "+to_string(dy),"period closure");
    using K=pair<int,int>;
    auto old=[&](int x,int y){return (x<g.l||x>g.r||y<g.b||y>g.u)?0:int(g.at(x,y));};
    auto visited=[&](int x,int y){return old(x,y)!=0||(x==g.x&&y==g.y);};
    map<K,int> field;
    set<K> footprint;
    int x=g.x,y=g.y,h=g.d;
    int l=g.l,r=g.r,b=g.b,u=g.u;
    I added=0;
    vector<Point> trace;
    for(int i=0;i<=p;i++){
        auto pos=K(x,y);
        auto& c=field.try_emplace(pos,old(x,y)%m).first->second;
        bool first=footprint.insert(pos).second;
        if(first&&!visited(x,y))++added;
        trace.push_back({x,y,h,c,added});
        l=min(l,x);r=max(r,x);b=min(b,y);u=max(u,y);
        if(i==p)break;
        h=(h+g.turn[c])&3;c=(c+1)%m;
        x+=G::dx[h];y+=G::dy[h];
    }
    require(x==g.x+dx&&y==g.y+dy&&h==g.d,"translation");
    I tests=0;
    for(auto [i,j]:footprint){
        for(;i>=l&&i<=r&&j>=b&&j<=u;i+=dx,j+=dy){
            bool after=visited(i+dx,j+dy)||footprint.count({i+dx,j+dy});
            require(visited(i,j)==after,"visit plane fails to translate");
            ++tests;
        }
    }
    cout<<"offset,x,y,heading,read,added\n";
    for(int i=0;i<=p;i++){
        auto e=trace[i];cout<<i<<','<<e.x<<','<<e.y<<','<<e.h<<','<<e.c<<','<<e.added<<'\n';
    }
    cerr<<word<<','<<g.t<<','<<g.area()<<','<<added<<','<<tests<<'\n';
    return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
