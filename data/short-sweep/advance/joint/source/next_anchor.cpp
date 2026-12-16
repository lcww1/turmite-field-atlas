// Continue the verified first anchor to the second failure. All old colours
// and departure flags are preserved. This is NOT a visit-history restart.
#include "alignment_walker.hpp"
#include <iostream>
#include <fstream>
int main(){
    Walker w;
    std::string name;int i,j,width;
    std::cin>>name>>w.time>>w.area>>i>>j>>w.heading>>w.laps>>width;
    check(name=="LLRR"&&width==w.width&&std::cin.get()=='\n',"format");
    std::cin.read((char*)w.board.data(),w.board.size());
    w.cell=Walker::origin+j*width+i;
    check(std::cin&&std::cin.get()==EOF&&w.time==157152880611ULL&&!w.board[w.cell],"first");
    w.runTo(179162615624ULL);
    check(w.area==8063729&&!w.board[w.cell],"second");
    std::cout<<"LLRR "<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<" "<<w.laps<<" "<<width<<"\n";
    std::cout.write((const char*)w.board.data(),w.board.size());
    check(bool(std::cout.flush()),"write");
    std::cerr<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<" "<<w.laps<<"\n";
    w.step();
    unsigned k=w.laps;
    while(w.board[w.cell]&&w.time<=179423882782ULL)w.step();
    check(!w.board[w.cell]&&w.time==179423882782ULL,"closing");
    std::cerr<<w.time<<" "<<w.area<<" "<<w.x()<<" "<<w.y()<<" "<<w.heading<<" "<<w.laps-k<<"\n";
}
