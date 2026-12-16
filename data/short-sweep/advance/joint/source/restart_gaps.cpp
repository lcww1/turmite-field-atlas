#define main alternate_main
#include "independent.cpp"
#undef main
#include <set>
int main(){
    constexpr Clock begin=9340743729ULL;
    std::ifstream source("work/turns.bin",std::ios::binary);
    std::vector<unsigned char> tape((std::istreambuf_iterator<char>(source)),{});
    require(tape.size()==6099592);
    Audit a(297,-542,3,begin);
    std::string line;
    require(bool(std::getline(std::cin,line)));
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,WB\n";
    while(std::getline(std::cin,line)){
        for(auto& c:line)if(c==',')c=' ';
        std::istringstream f(line);
        Clock from,to;
        require(bool(f>>from>>to));
        a.x=297;a.y=-542;a.h=3;a.time=from;
        for(Clock t=begin;t<from;++t){
            int d=tape[t-begin];
            a.x+=(d==1)-(d==3);a.y+=(d==0)-(d==2);a.h=d;
        }
        for(Clock t=from;t<to;++t)a.read(tape.at(t-begin));
        a.report(0); // the restarted history length may vary for this same interval
    }
    return 0;
}
