// A prepared start. Read the colours but reset the visited history.
// Neither initial paint nor any previous blank visits count as a discovery.
#define main horizon_main
#include "horizon.cpp"
#undef main
int main(){
    Run r;
    auto &w=r.w;
    std::string name;
    int x,y,d,l,u,b,t;
    Clock origin;
    std::cin>>name>>origin>>x>>y>>d>>l>>u>>b>>t;
    check(name=="LLRR"&&std::cin.get()=='\n'&&l==-1536&&u==1536&&b==l&&t==u,"format");
    int paint=0;
    for(int j=b;j<=t;j++)for(int i=l;i<=u;i++){
        int v=std::cin.get();check(v>=0&&v<=3,"phase");
        if(v){w.board[Walker::origin+i+j*W]=4+v;paint++;}
    }
    check(std::cin.get()==EOF,"end");
    w.cell=Walker::origin+x+y*W;
    w.heading=d;
    std::vector<unsigned char> seen(W*W);
    const Clock opening=9340743728ULL-origin;
    int area=0;
    while(w.time<opening){
        if(!seen[w.cell]){++area;seen[w.cell]=1;}
        w.step();
    }
    check(!seen[w.cell],"fresh opening");
    int a=w.x(),c=w.y();
    seen[w.cell]=1;
    ++area;
    w.step();r.begin=w.time;
    unsigned laps=w.laps;
    while(seen[w.cell]){
        check(w.time-r.begin<6100000,"closing clock");
        r.step(int(w.laps-laps));
    }
    std::cerr<<"restart anchor "<<origin<<" pose "<<x<<" "<<y<<" "<<d<<" painted "<<paint<<"\n";
    std::cerr<<"discovery at "<<opening<<" "<<a<<" "<<c<<" next "<<w.time<<" "<<w.x()<<" "<<w.y()<<" area before arrival "<<area<<" laps "<<w.laps-laps<<"\n";
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,S,IB,WB,IBS,WBS,core,width,height,empty_edges,min_ring\n";
    r.measure(area);
    return 0;
}
