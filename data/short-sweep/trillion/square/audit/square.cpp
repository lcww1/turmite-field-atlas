#include "grid.hpp"
int main(){
 Grid<17> g("LRRRRLLR");
 I t,n;int w,h,x,y;
 std::ofstream f("work/entrances.txt"),checks("work/checks.txt");
 int count=0;
 while(std::cin>>t>>n>>w>>h>>x>>y){
    g.run(t);
    if(g.area()!=n || w!=g.r-g.l+1 || h!=g.u-g.b+1 || (x!=999999&&(g.x!=x||g.y!=y))){
        std::cerr<<"mismatch "<<t<<' '<<n<<' '<<w<<' '<<h<<' '<<x<<' '<<y<<"\n";
        g.print(std::cerr); return 1;
    }
    ++count;
    if(x!=999999 || t==21664540532LL || t==14087182578LL){g.print(checks); checks.flush();}
    if(t==14087182578LL){
       g.print(std::cerr);
       std::ofstream snap("work/entrance.bin",std::ios::binary);
       snap.write((const char*)(State*)&g,sizeof(State));
       for(int j=g.b;j<=g.u;j++)snap.write((const char*)&g.at(g.l,j),g.r-g.l+1);
       snap.close(); if(!snap)return 2;
    }
    if(t>=14087182578LL && t<14200000000LL)g.print(f);
 }
 std::cout<<count<<" records matched\n";g.print(std::cout);
}
