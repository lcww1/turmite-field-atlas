// Which portions become actual discovery gaps if tracking begins later?
// Do not change colours, pose, coordinates, absolute lap cuts, or phase.
#include "alignment_walker.hpp"
#include <fstream>
#include <iostream>
#include <algorithm>
#include <set>
#include <map>
#include <vector>
#include <limits>
struct Part {int i,j;Clock floor;};
int main(){
    constexpr Clock A=9340743728ULL, Z=9346843321ULL;
    constexpr Clock proposed=9224853488ULL, last=9231101445ULL;
    Walker w;
    std::vector<Clock> before(Walker::width*Walker::width);
    std::vector<Clock> age,home;
    std::vector<int> cells;
    auto advance=[&](){
        auto& t=before[w.cell];
        if(w.time>=A){
            age.push_back(t);
            cells.push_back(w.cell);
        }
        t=w.time+1;
        if(w.home()&&w.time>=9000000000ULL&&w.time<A)home.push_back(w.time);
        w.step();
    };
    while(w.time<proposed)advance();
    Walker snapshot=w;
    while(w.time<last&&!w.home())advance();
    Clock first=w.home()?w.time:proposed;
    const auto& use=w.home()?w:snapshot;
    std::cerr<<"restart "<<first<<" "<<use.x()<<" "<<use.y()<<" "<<use.heading<<std::endl;
    std::ofstream sample("work/seed.bin",std::ios::binary);
    sample<<"LLRR "<<first<<" "<<use.x()<<" "<<use.y()<<" "<<use.heading<<" -1536 1536 -1536 1536\n";
    int painted=0;
    for(int i=0;i<Walker::width*Walker::width;i++){
        auto v=use.board[i]&3;
        if(v){
            ++painted;
            check(std::abs(i%Walker::width-Walker::half)<=1536&&std::abs(i/Walker::width-Walker::half)<=1536,"crop");
        }
    }
    for(int y=-1536;y<=1536;y++)for(int x=-1536;x<=1536;x++)
        sample.put(char(use.board[Walker::origin+Walker::width*y+x]&3));
    sample.close();check(bool(sample),"seed file");
    std::cerr<<"painted "<<painted<<std::endl;
    while(w.time<=Z)advance();
    check(age.front()==0&&age.back()==0&&age.size()==Z-A+1,"original endpoints");
    check(std::count(age.begin(),age.end(),0)==2,"original gap");
    // Recursively cut at the first old site that becomes newly visited when
    // earlier steps are forgotten. Retain every long candidate in this gap.
    std::vector<Part> stack={{0,int(age.size()-1),0}};
    std::ofstream cuts("output/restarts.csv");
    cuts<<"opening,closing,earliest,latest,north_return,x1,y1,x2,y2\n";
    int hits=0;
    while(!stack.empty()){
        auto p=stack.back();stack.pop_back();
        int i=p.i,j=p.j;
        if(j-i<=3000000)continue;
        int k=std::min_element(age.begin()+i+1,age.begin()+j)-age.begin();
        Clock lo=std::max(age[i],age[j]),hi=std::min(A+i,age[k]-1);
        check(lo<=hi,"order");
        auto it=std::lower_bound(home.begin(),home.end(),lo);
        Clock north=!lo?0:it!=home.end()&&*it<=hi?*it:0;
        cuts<<A+i+1<<","<<A+j<<","<<lo<<","<<hi<<","<<north;
        for(int ix:{i,j})cuts<<","<<cells[ix]%Walker::width-Walker::half<<","<<cells[ix]/Walker::width-Walker::half;
        cuts<<"\n";
        if(lo<=first&&first<=hi)++hits;
        stack.push_back({i,k,lo});stack.push_back({k,j,lo});
    }
    check(hits>=1,"long new gap");
    return 0;
}
