// Exhaustive 3x3 first exit vs north return. Each integer 0..n^9-1 is one
// context, digits read least significant first from NW to SE, row by row.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#ifdef CHECK_VULKAN
#include "vulkan.hpp"
#endif
using namespace std;

uint32_t outcome(const string& word, uint32_t seed) {
    int c[9];
    const int n = word.size();
    for (int& a : c) {
        a = seed % n;
        seed /= n;
    }
    int x = 0, y = 0, dx = 0, dy = 1;
    for (int t=1; t <= 4*n; ++t) {
        auto& a = c[4 + x - 3*y];
        const bool left = word[a] == 'L';
        if (++a == n) a = 0;
        const int oldDx = dx;
        dx = left ? -dy : dy;
        dy = left ? oldDx : -oldDx;
        x += dx; y += dy;
        if (abs(x) == 2 || abs(y) == 2) return 2*t;
        if (x == 0 && y == 0 && dy == 1) return 2*t + 1;
    }
    throw runtime_error("4n bound failed");
}

int main() {
#ifdef CHECK_VULKAN
    Compute device("local.spv");
    uint64_t compared = 0;
#endif
    ifstream in("cases.txt");
    cout << "rule,contexts,event,steps,count\n";
    string word;
    int duration;
    while (in >> word >> duration) {
        const uint32_t n = word.size();
        if (n == 0 || n > 8 || word.find_first_not_of("LR") != string::npos)
            throw runtime_error("invalid rule");
        uint32_t total = 1;
        for (int i = 0; i < 9; ++i) total *= n;
        array<uint32_t,66> counts{};
#ifdef CHECK_VULKAN
        uint32_t mask = 0;
        for (uint32_t i = 0; i < n; ++i) mask |= uint32_t(word[i] == 'R') << i;
        for (uint32_t base = 0; base < total; base += device.batch) {
            const uint32_t num = min(device.batch,total-base);
            const auto gpu = device.run(base,num,n,mask);
            for (uint32_t k = 0; k < num; ++k) {
                const uint32_t answer = outcome(word,base+k);
                if (gpu[k] != answer)
                    throw runtime_error("GPU mismatch " + word + " " + to_string(base+k));
                ++counts[answer];
            }
            compared += num;
        }
#else
        for (uint32_t k = 0; k < total; ++k) ++counts[outcome(word,k)];
#endif
        for (size_t k = 0; k < counts.size(); ++k) {
            if (counts[k]) cout << word << ',' << total << ','
                << ((k & 1) ? "north" : "exit") << ',' << k/2 << ',' << counts[k] << '\n';
        }
    }
    if (!in.eof() || !cout) throw runtime_error("I/O failed");
#ifdef CHECK_VULKAN
    cerr << "Exact CPU/GPU comparisons " << compared << ", mismatches 0\n";
#endif
}
