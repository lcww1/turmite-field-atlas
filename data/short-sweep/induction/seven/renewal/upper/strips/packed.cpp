// LRL on a finite moving strip. Exact trits per column. Coordinates have y north.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

using Board = array<uint16_t,14>;
struct Hash {
    size_t operator()(const Board& z) const noexcept {
        size_t h = 17;
        for (auto n : z) h = 31*h + n;
        return h ^ (h >> 15);
    }
};

int main() {
    constexpr int pow3[] = {1,3,9,27,81,243,729,2187};
    string word;
    int rows, phase;
    while (cin >> rows >> phase >> word) {
        int width = int(word.size())+1;
        if (width > 14 || (rows!=7 && rows!=8) || (phase!=0 && phase!=1)) return 2;
        int bottom[14] = {};
        for (int i=1; i<width; ++i) {
            int d = word[i-1]-'1';
            if (abs(d)>1) return 2;
            bottom[i] = bottom[i-1] + d;
        }
        unordered_set<Board,Hash> seen;
        vector<const Board*> queue;
        auto add = [&](const Board& b) {
            auto [it, fresh] = seen.insert(b);
            if (fresh) queue.push_back(&*it);
            if (queue.size()>200000) abort();
        };
        add({});
        uint64_t west = 0, outside = 0, visits = 0;
        int depth = 0, duration = 0;
        for (size_t i=0; i<queue.size(); ++i) {
            for (int a=phase; a<rows; a+=2) {
                Board b = *queue[i];
                int x=0, y=a, dx=1, dy=0, time=0;
                while (true) {
                    if (x<0) { add(b); ++west; break; }
                    // Even the arrival at the next column would defeat this test.
                    if (x>=width) abort();
                    int k = y-bottom[x];
                    if (k<0 || k>=rows) { ++outside; break; }
                    if (++time > 4096) abort();
                    depth = max(depth,x);
                    duration = max(duration,time);
                    ++visits;
                    int c = b[x]/pow3[k] % 3;
                    b[x] += (c==2 ? -2 : 1)*pow3[k];
                    int sign = c==1 ? -1 : 1;
                    int nx = -sign*dy;
                    dy = sign*dx;
                    dx = nx;
                    x += dx;
                    y += dy;
                }
            }
        }
        cout<<rows<<','<<phase<<','<<word<<','<<seen.size()<<','<<west<<','
            <<outside<<','<<depth<<','<<duration<<','<<visits<<'\n';
    }
}
