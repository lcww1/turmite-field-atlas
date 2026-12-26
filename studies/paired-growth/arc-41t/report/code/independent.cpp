// Independent Cartesian replay. Turns act on an integer direction vector.
// Use physical cumulative counts and last-write stamps from both raw ledgers.
#include <array>
#include <cstdint>
#include <exception>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <vector>
#include <string>
using U = uint64_t;
struct Cell { U n, stamp; bool operator==(const Cell&) const = default; };
using Field = std::array<Cell,20064>;
void insist(bool ok){ if(!ok) throw std::runtime_error("independent replay mismatch"); }
struct Pose { int x,y,dx,dy; };
Pose pose(){
    int x,y,h;
    std::cin>>x>>y>>h;
    insist(0<=h && h<4);
    return {x,y,(h==1)-(h==3),(h==0)-(h==2)};
}
int main(int argc,char** argv) {
    insist(argc==2);
    std::ifstream input(argv[1],std::ios::binary);
    input.exceptions(std::ios::badbit|std::ios::failbit);
    U first,off,last,stop;
    std::cin>>first>>off;
    auto p=pose();
    std::cin>>last>>stop;
    auto end=pose();
    Field grid,expected;
    static_assert(sizeof(Field)==321024);
    input.seekg(off); input.read(reinterpret_cast<char*>(&grid),sizeof(grid));
    input.seekg(stop); input.read(reinterpret_cast<char*>(&expected),sizeof(expected));
    const std::string rule="RLLLLRRRRR";
    U clock=first;
    U target;
    while(std::cin>>target) {
        insist(clock<=target && target<=last);
        while(clock<target) {
            insist(p.x>=-55 && p.x<=76 && p.y>=-76 && p.y<=75);
            auto &q=grid[(p.y+76)*132+p.x+55];
            char c=rule[q.n%10];
            q.n++; q.stamp=++clock;
            int x=p.dx, y=p.dy;
            if(c=='R'){p.dx=y;p.dy=-x;}else{p.dx=-y;p.dy=x;}
            p.x+=p.dx;p.y+=p.dy;
        }
        if(clock==last)break;
        insist(!p.x && !p.y && !p.dx && p.dy==1);
        std::array<uint8_t,20064> d;
        for(unsigned j=0;j<d.size();j++)d[j]=grid[j].n%10;
        std::cout.write(reinterpret_cast<char*>(d.data()),d.size());
    }
    insist(clock==last && p.x==end.x && p.y==end.y && p.dx==end.dx && p.dy==end.dy && grid==expected);
}
