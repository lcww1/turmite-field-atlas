// Finite over-approximation of record advances in a strip of left faces.
// C++17. A flag, time cap or allocation error is never an exclusion.
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <unordered_set>
#include <vector>

namespace {
using Byte = unsigned char;
// Slots 0,1 are spent D,U allowances of the column just west of the
// retained columns. Slot 2 is the incoming row at a record (0 at idle).
// Then each column stores h west gates and h+1 vertical gates, bottom
// to top. The final h slots encode the east boundary. Padding is zero.
using State = std::array<Byte,80>;
struct Hash {
    std::size_t operator()(const State& a) const {
        return std::hash<std::string_view>{}(
            std::string_view(reinterpret_cast<const char*>(a.data()),a.size()));
    }
};
using States = std::unordered_set<State,Hash>; // full equality, no fingerprint merges
struct Counts { std::size_t idle, front; };

class Strip {
    const std::string word;
    const int h, m, stride;
    int west(int x, int y) const { return 3+x*stride+y; }
    int vertical(int x, int y) const { return 3+x*stride+h+y; }
    bool charge(Byte& spent) const {
        if (spent >= m) return false;
        ++spent;
        return true;
    }
    bool transfer(Byte& phase) const {
        const bool right = word[phase]=='R';
        if (++phase == word.size()) phase = 0;
        return right;
    }

    Counts advance(const States& start, States& next, int width, bool grow) const {
        if (west(width+int(grow),h) > int(State{}.size()))
            throw std::runtime_error("panel too small");
        States idle;
        std::vector<const State*> queue;
        auto add = [&](const State& a) {
            const auto [it,fresh] = idle.insert(a);
            // unordered_set rehash preserves pointers to elements.
            if (fresh) queue.push_back(&*it);
        };

        // After a transfer east into this face the next test is D.
        auto run = [&](State a,int x,int y) {
            int d = 3; // E, U, W, D
            for (int i=0; i<100000; ++i) {
                const int gate = d==0 ? west(x+1,y) : d==1 ? vertical(x,y+1)
                               : d==2 ? west(x,y) : vertical(x,y);
                if (!transfer(a[gate])) {
                    d = (d+1)%4;
                    continue;
                }
                x += (d==0)-(d==2);
                y += (d==1)-(d==3);
                if (y<0 || y>=h) return; // would leave the strip
                if (x<0) {
                    if (y==h-1 && !charge(a[1])) return;
                    add(a);
                    return;
                }
                if (x==width) {
                    if (!grow) {
                        a[0] = a[vertical(0,0)];
                        a[1] = a[vertical(0,h)];
                        std::move(a.begin()+3+stride,a.end(),a.begin()+3);
                        std::fill(a.end()-stride,a.end(),0);
                    }
                    // The new column has untouched gates except its west side.
                    a[2] = Byte(y);
                    next.insert(a);
                    return;
                }
                d = (d+3)%4; // opposite side, then CCW on the new face
            }
            throw std::runtime_error("internal move guard");
        };

        if (start.empty()) add(State{}); // first stage only
        for (State a : start) {
            const int row = a[2];
            a[2] = 0;
            run(a,width-1,row);
        }
        // The unobserved west side may attempt any cut gate, any number
        // of times. Keep only the two unavoidable exterior wall charges.
        for (std::size_t i=0; i<queue.size(); ++i) {
            for (int y=0; y<h; ++y) {
                State a = *queue[i];
                if (y==0 && !charge(a[0])) continue;
                if (transfer(a[west(0,y)])) run(a,0,y);
                else if (y<h-1 || charge(a[1])) add(a);
            }
        }
        return {idle.size(), next.size()};
    }

public:
    Strip(std::string w,int height)
        : word(w), h(height), m(int(w.find('R'))), stride(2*h+1) {
        if (m<=0 || word.size()>8 || word.find_first_not_of("LR")!=std::string::npos)
            throw std::runtime_error("bad rule");
    }
    void verify(bool control) const {
        int width = 1;
        States front;
        for (int stage=1; stage<=64; ++stage) {
            States next;
            Counts c = advance(front,next,width,false);
            // Equality is only a memory-management heuristic. In that case
            // recompute this same stage, retaining the whole extra column.
            const bool grow = !control && !next.empty() && front==next;
            if (grow) {
                next.clear();
                c = advance(front,next,width,true);
            }
            std::cout << word << ',' << h << ',' << stage << ',' << width << ','
                      << front.size() << ',' << c.idle << ',' << int(grow) << ','
                      << c.front << '\n';
            if (next.empty()) {
                if (control) throw std::runtime_error("positive control lost");
                return;
            }
            if (control && stage==10) return;
            front = std::move(next);
            width += int(grow);
        }
        throw std::runtime_error("no exclusion within stage guard");
    }
};
} // namespace

int main() {
    std::cout << "rule,rows,stage,columns,input_records,idle_states,grow,output_records\n";
    for (const char* rule : {"LLR","LLLR"}) Strip(rule,2).verify(true);
    for (const char* rule : {"LLLRR","LLRRL","LLRRR","LRRLL","LRRRL","LRR","LRLL","LRRR"})
        Strip(rule,4).verify(false);
    Strip("LRL",5).verify(false);
    if (!std::cout) throw std::runtime_error("I/O failure");
}
