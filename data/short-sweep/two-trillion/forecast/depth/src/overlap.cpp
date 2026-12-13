// Check the imported state and the reversible colour dynamics across the join.
// The backwards pass never attempts to infer history flags.
#define main depth_main
#include "depth.cpp"
#undef main
int main(int argc,char**argv)try{
    require(argc==4,"overlap RULE SNAPSHOT ANCHORS");
    string w=argv[1],history;G g(w);
    snapshot(g,w,argv[2],history,true);
    require(g.t==1000000000000LL,"wrong starting clock");
    ifstream in(argv[3]);string line,last,h;
    for(int i=0;i<73;++i){require(bool(getline(in,line)),"schedule");h+=line+'\n';last=line;}
    ostringstream raw;g.print(raw);require(h==history&&raw.str()==last+'\n',"schedule or endpoint mismatch");
    I sites=0;int m=w.size(),l=0,r=0,b=0,u=0;
    for(int j=g.b;j<=g.u;j++)for(int i=g.l;i<=g.r;i++){
        unsigned c=g.at(i,j);if(!c&&!(i==g.x&&j==g.y))continue;
        if(c>unsigned(m))throw runtime_error("colour");
        ++sites;l=min(l,i);r=max(r,i);b=min(b,j);u=max(u,j);
    }
    require(sites==g.area()&&l==g.l&&r==g.r&&b==g.b&&u==g.u,"support");
    using Key=pair<int,int>;
    using Stack=unordered_map<I,int>;
    Stack cells;
    auto code=[](int i,int j){return I(i+1000000)*2000001+(j+1000000);};
    auto get=[&](int i,int j)->int&{
        return cells.try_emplace(code(i,j),g.at(i,j)%m).first->second;
    };
    int x=g.x,y=g.y,d=g.d;
    const int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
    constexpr int N=250000;
    for(int k=0;k<N;k++){
        x-=dx[d];y-=dy[d];require(x>=g.l&&x<=g.r&&y>=g.b&&y<=g.u,"history support");
        int &a=get(x,y); a=(a+m-1)%m;d=(d+(w[a]=='L'?1:3))%4;
    }
    auto start=make_tuple(x,y,d);
    auto forward=[&](){
        int& z=get(x,y);d=(d+(w.at(z)=='L'?3:1))%4;z=(z+1)%m;
        x+=dx[d];y+=dy[d];
    };
    for(int j=0;j<N;j++)forward();
    require(x==g.x&&y==g.y&&d==g.d,"reversible overlap pose");
    for(auto q:cells)require(g.at(q.first/2000001-1000000,q.first%2000001-1000000)%m==q.second,"overlap colour");
    cells.clear();
    for(int i=0;i<N;i++)forward();
    g.run(g.t+N);
    require(x==g.x&&y==g.y&&d==g.d,"post-join pose");
    for(auto q:cells)require(g.at(q.first/2000001-1000000,q.first%2000001-1000000)%m==q.second,"post-join colour");
    cout<<w<<" "<<sites<<" "<<std::get<0>(start)<<" "<<std::get<1>(start)<<" "<<std::get<2>(start)<<" ";g.print(cout);
    return 0;
}catch(exception& e){cerr<<e.what()<<"\n";return 1;}
