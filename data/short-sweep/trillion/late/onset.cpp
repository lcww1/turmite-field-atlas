#define main depth_main
#include "depth.cpp"
#include <map>
#undef main
struct Point{int x,y,h,c;};
int main(int argc,char **argv)try{
    require(argc==6,"onset WORD CHECKPOINT PERIOD EAST NORTH");
    string w=argv[1],history;
    int m=w.size(),p=stoi(argv[3]),a=stoi(argv[4]),b=stoi(argv[5]);
    require(p>0 && p<=65536 && (a||b),"candidate range");
    G g(w);
    snapshot(g,w,argv[2],history,true);
    string expected=to_string(p)+" "+to_string(a)+" "+to_string(b);
    require(screen(g,m)==expected,"original witness");
    I path=0,pose=0,full=0,start=g.t;
    auto point=[&](){return Point{g.x,g.y,g.d,int(g.at(g.x,g.y)%m)};};
    auto reverse=[&](){
        g.x-=G::dx[g.d];g.y-=G::dy[g.d];--g.t;
        require(g.x>=g.l&&g.x<=g.r&&g.y>=g.b&&g.y<=g.u,"undo geometry");
        Cell& z=g.at(g.x,g.y);
        z=(z+m-1)%m;
        g.d=(g.d+4-g.turn[z])&3;
    };
    vector<Point> ring(p);
    using K=pair<int,int>;
    map<K,int> changes;
    auto generate=[&](G& ref, bool emit){
        changes.clear();
        int x=ref.x,y=ref.y,d=ref.d;
        for(int i=0;i<p;i++){
            K pos(x,y);
            int z=(x<ref.l||x>ref.r||y<ref.b||y>ref.u)?0:ref.at(x,y)%m;
            auto& c=changes.try_emplace(pos,z).first->second;
            if(emit)cout<<i<<','<<x<<','<<y<<','<<d<<','<<c<<'\n';
            else ring[(ref.t+i)%p]={x,y,d,c};
            d=(d+ref.turn[c])&3;c=(c+1)%m;
            x+=G::dx[d];y+=G::dy[d];
        }
        require(x==ref.x+a && y==ref.y+b && d==ref.d,"closure");
    };
    generate(g,false);
    // Undo reconstructs colours exactly. It does not recover the first-visit flag.
    while(g.t>0&&!path){
        reverse();
        auto &later=ring[g.t%p];auto q=point();
        bool pos=later.x==q.x+a&&later.y==q.y+b;
        bool same=pos&&later.h==q.h;
        if(!full&&(!same||later.c!=q.c))full=g.t+1;
        if(!pose&&!same)pose=g.t+1;
        if(!pos)path=g.t+1;
        later=q;
    }
    require(path>0&&pose>=path&&full>=pose,"onsets");
    g.run(full);
    require(screen(g,m)==expected,"full-onset proof");
    cout<<"phase,x,y,incoming_heading,read\n";
    generate(g,true);
    cerr<<w<<','<<p<<','<<a<<','<<b<<','<<path<<','<<pose<<','<<full<<','<<start<<'\n';
    return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
