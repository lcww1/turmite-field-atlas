#define main horizon_original
#include "horizon.cpp"
#undef main
int main(){
    Run r;
    auto& w=r.w;
    int a=0;
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,S,IB,WB,IBS,WBS,core,width,height,empty_edges,min_ring\n";
    while(std::cin>>a){
        check(w.area<unsigned(a),"area order");
        while(w.area<unsigned(a))w.step();
        r.begin=w.time;
        unsigned laps=w.laps;
        while(w.board[w.cell]){check(w.time-r.begin<500000000,"clock");r.step(w.laps-laps);}
        int v=r.measure(a);
        if(a==6376630){
            std::cerr<<"bridge "<<a<<" "<<r.begin<<" "<<w.time<<" "<<v<<"\n";
            check(r.begin<120000000000ULL&&w.time+1==120001028624ULL,"bridge");
        }else check(v>0,"positive");
        std::cout.flush();
    }
    return 0;
}
