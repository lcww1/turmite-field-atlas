// Rebuild a short independently usable starting field from blank. The stored
// byte is zero if virgin and 4 + (departures mod 4) otherwise. No history reset.
#include "alignment_walker.hpp"
#include <fstream>
#include <iostream>
int main(){
    Walker w;
    for(unsigned k=1;k<=15;k++){
        w.runTo(10000000000ULL*k);
        std::cerr<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<std::endl;
    }
    w.runTo(157152880611ULL);
    check(w.area==7472365 && !w.board[w.cell],"opening");
    std::ofstream out("work/anchor.bin",std::ios::binary);
    out<<"LLRR "<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<" "<<w.laps<<" "<<w.width<<"\n";
    out.write((const char*)w.board.data(),w.board.size());
    out.close();check(bool(out),"write");
    std::cerr<<"opening "<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<" "<<w.laps<<std::endl;
    w.step();
    auto laps=w.laps;
    while(w.board[w.cell] && w.time<=157373261512ULL)w.step();
    check(w.time==157373261512ULL && !w.board[w.cell],"closing");
    std::cerr<<"closing "<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<" "<<w.laps-laps<<std::endl;
}
