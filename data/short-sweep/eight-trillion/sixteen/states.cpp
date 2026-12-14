// Generate candidate intermediate integer states, one per line. The
// proofs replay and check all physical moves between these candidates.
#include <array>
#include <cstdint>
#include <iostream>
#include <iomanip>
#include <stdexcept>

int main() {
    constexpr int side = 68;
    constexpr int times[5] = {124245760, 124253146, 124254056, 124254974, 124255940};
    constexpr int dx[4] = {0, 1, 0, -1}, dy[4] = {1, 0, -1, 0};
    std::array<uint32_t, side * side> board{};
    int x=0, y=0, direction=0, high=0, split=0;
    std::cout << std::setfill('0');
    for(int t=0;t<=times[4];t++){
        if(x<=-34 || x>=33 || y<=-33 || y>=34)
            throw std::runtime_error("outside the inner frame");
        int index=x+34+side*(y+33);
        if(t%20000==0 || t==times[split]){
            std::cout << std::dec << t << " " << 32*index+direction << " 0x" << std::hex << board[high];
            for (int j=high-1;j>=0;j--) std::cout << std::setw(8) << board[j];
            std::cout << "\n";
            if(t==times[split]) ++split;
            if(split==5) break;
        }
        if(index>high) high=index;
        auto c=board[index]++%16;
        direction=(direction+((c==1 || c==14)?1:3))%4;
        x+=dx[direction];
        y+=dy[direction];
    }
    if(!std::cout || split!=5) throw std::runtime_error("incomplete output");
}
