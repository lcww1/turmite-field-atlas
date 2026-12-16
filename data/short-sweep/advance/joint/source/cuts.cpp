// Diagnostic on an earlier *complete* gap. Only its first row has both discovery
// endpoints. All other rows deliberately relax at least one endpoint requirement.
#define main earlier_main
#include "horizon.cpp"
#undef main
#include <set>
int main(){
    Run r;
    constexpr Clock begin=9340743729ULL,end=9346843321ULL;
    auto& w=r.w;
    w.runTo(begin-1);
    check(w.board[w.cell]==0&&w.area==1434965,"opening");
    w.step();
    Walker initial=w;
    std::vector<int> boundaries{0};
    while(w.time<end){
        check(w.board[w.cell]!=0,"interior");
        w.step();
        if(w.home())boundaries.push_back(int(w.time-begin));
    }
    check(w.board[w.cell]==0&&w.area==1434966,"closing");
    boundaries.push_back(int(end-begin));
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,S,IB,WB,IBS,WBS,core,width,height,empty_edges,min_ring\n";
    std::cerr<<"returns "<<boundaries.size()-2<<std::endl;
    std::set<std::pair<int,int>> done;
    auto test=[&](int l,int u){
        if(l>=u||!done.insert({l,u}).second)return;
        w.board=initial.board;w.time=initial.time;w.cell=initial.cell;w.heading=initial.heading;w.area=initial.area;w.laps=initial.laps;
        w.runTo(begin+l);
        r.begin=w.time;
        auto laps=w.laps;
        while(w.time<begin+u)r.step(int(w.laps-laps));
        r.measure(w.area);std::cout.flush();
    };
    int z=int(end-begin);
    test(0,z);
    for(int i=1;i<=64;i++){
        int m=z*i/80;
        test(0,z-m);test(m,z);
        test(m/2,z-(m-m/2));
    }
    for(int i=1;i<z/3;i=i+1+i/4){
        test(0,z-i);test(i,z);
    }
    int n=boundaries.size()-1;
    for(int i=0;i<64;i++){
        int a=1+i*(n-2)/80,b=n-1-i*(n-2)/80;
        test(0,boundaries[b]);test(boundaries[a],z);
        test(boundaries[a],boundaries[b]);
    }
    std::cerr<<"tests "<<done.size()<<std::endl;
    return 0;
}
