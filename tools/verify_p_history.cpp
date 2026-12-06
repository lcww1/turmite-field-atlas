// Replay from the blank north-facing start and log every occupation of P through C+30.
// Run from the repository root, or supply the path to data/late-highways as argv[1].
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

struct Walk {
    int period;
    std::string word;
    std::int64_t entrance;
    int c_phase, px, py;
};
struct Pose { int x, y, heading, symbol; };

std::vector<Pose> read_prefix(const std::string& path, int last) {
    std::ifstream input(path);
    std::string row;
    if (!std::getline(input, row) || row != "phase,x,y,incoming_heading,read")
        throw std::runtime_error("Missing period table or unexpected header: " + path);
    std::vector<Pose> prefix;
    for (int i = 0; i <= last; ++i) {
        if (!std::getline(input,row)) throw std::runtime_error("Incomplete period table");
        for (char& ch : row) if (ch == ',') ch = ' ';
        std::istringstream in(row);
        int phase;
        Pose p{};
        if (!(in >> phase >> p.x >> p.y >> p.heading >> p.symbol) || phase != i)
            throw std::runtime_error("Invalid period row");
        prefix.push_back(p);
    }
    return prefix;
}

void replay(const Walk& w, const std::string& directory) {
    const int last = w.c_phase + 30;
    const auto prefix = read_prefix(directory + "/period-" + std::to_string(w.period) + ".csv", last);
    if (prefix.back().x != w.px || prefix.back().y != w.py)
        throw std::runtime_error("Target P disagrees with the period table");
    // The bounds check aborts if the walk ever leaves the allocated window.
    constexpr int side = 4096, middle = side / 2;
    std::vector<std::uint8_t> cells(side * side, 0);
    const std::array<int,4> dx{0,1,0,-1}, dy{1,0,-1,0};
    std::array<int,14> turn{}, successor{};
    for (int i = 0; i < 14; ++i) {
        turn[i] = w.word.at(i) == 'R' ? 1 : 3;
        successor[i] = (i+1) % 14;
    }
    const auto stop = w.entrance + last;
    int x = 0, y = 0, h = 0;
    for (std::int64_t t = 0; t <= stop; ++t) {
        if (x < -middle || x >= middle || y < -middle || y >= middle)
            throw std::runtime_error("Walk exceeded replay window");
        auto& cell = cells[(y+middle)*side+x+middle];
        const int symbol = cell;
        if (t >= w.entrance) {
            const auto& q = prefix.at(static_cast<std::size_t>(t-w.entrance));
            if (q.x != x || q.y != y || q.heading != h || q.symbol != symbol)
                throw std::runtime_error("Blank replay differs from archived period at step " + std::to_string(t));
        }
        if (x == w.px && y == w.py) {
            std::cout << w.period << ',' << t << ',' << t-w.entrance << ','
                      << t-w.entrance-w.c_phase << ',' << x << ',' << y << ',' << h
                      << ',' << symbol << ',';
            if (t < stop) std::cout << successor[symbol];
            std::cout << '\n';
        }
        if (t == stop) break;
        h = (h+turn[symbol])%4;
        cell = static_cast<std::uint8_t>(successor[symbol]);
        x += dx[h]; y += dy[h];
    }
    std::cerr << w.period << ": checked " << stop << " physical moves from blank and "
              << prefix.size() << " archived poses through the read at C+30.\n";
}
int main(int argc, char** argv) {
    try {
        const std::string directory = argc > 1 ? argv[1] : "data/late-highways";
        std::cout << "period,absolute_move,period_move,offset_from_C,x,y,incoming_heading,read,write\n";
        replay({1888,"LLRLLLLRLLRLRR",3250037234LL,1639,-1354,677},directory);
        replay({6244,"LLRLLLLRLLRRRR",2743486042LL,4801,385,-106},directory);
    } catch (const std::exception& e) {
        std::cerr << e.what() << '\n';
        return 1;
    }
}
