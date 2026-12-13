#pragma once
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <limits>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

using Step = std::int64_t;
constexpr int side = 32768;
constexpr int middle = side / 2;
constexpr std::array<int,4> delta = {side, 1, -side, -1};

struct Pose {
    int cell, heading;
};
struct Sample {
    Pose pose;
    unsigned char read;
};
int x(int cell) { return cell % side - middle; }
int y(int cell) { return cell / side - middle; }
int shifted(int cell, int dx, int dy) {
    int a = x(cell) + dx, b = y(cell) + dy;
    if (a < -middle || a >= middle || b < -middle || b >= middle) return -1;
    return (b + middle) * side + (a + middle);
}

class Walker {
    std::unique_ptr<unsigned char,decltype(&std::free)> tape{
        static_cast<unsigned char*>(std::calloc(size_t(side)*side, 1)), std::free};
    std::array<int,256> turn{};
    std::array<unsigned char,256> next{}, previous{};
    void move_unchecked() {
        auto &s = tape.get()[pose.cell];
        pose.heading = (pose.heading + turn[s]) & 3;
        s = next[s];
        pose.cell += delta[pose.heading];
    }
public:
    Pose pose{middle*side+middle,0};
    explicit Walker(const std::string &rule) {
        if (!tape) throw std::bad_alloc();
        if (rule.empty() || rule.size()>255 || rule.find_first_not_of("LR")!=std::string::npos)
            throw std::invalid_argument("expected a nonempty uppercase L/R rule of length <=255");
        for (size_t i=0; i<rule.size(); ++i) {
            turn[i] = rule[i]=='R' ? 1 : 3;
            next[i] = (i+1)%rule.size();
            previous[next[i]] = i;
        }
    }
    unsigned char at(int cell) const { return cell<0 ? 0 : tape.get()[cell]; }
    void advance(Step count) {
        while (count>0) {
            int margin = std::min({middle+x(pose.cell),middle-1-x(pose.cell),
                                   middle+y(pose.cell),middle-1-y(pose.cell)});
            int batch = int(std::min<Step>({count, 512, margin}));
            if (!batch) throw std::runtime_error("replay reached allocation guard");
            for (int i=0; i<batch; ++i) move_unchecked();
            count -= batch;
        }
    }
    void undo() {
        pose.cell -= delta[pose.heading];
        auto &s = tape.get()[pose.cell];
        s = previous[s];
        pose.heading = (pose.heading + 4 - turn[s]) & 3;
    }
    Sample sample() const { return {pose,at(pose.cell)}; }

    // Prove W_after(z+D) = W_before(z) on the union of all forward
    // rays through this period. Induction then supplies every translated copy.
    std::vector<Sample> certify(int p, int dx, int dy) {
        std::map<int,unsigned char> before;
        std::vector<Sample> trace;
        for (int i=0; i<p; ++i) {
            trace.push_back(sample());
            before.emplace(pose.cell,trace.back().read);
            advance(1);
        }
        const Pose entry=trace.front().pose;
        bool closes = pose.heading==entry.heading && pose.cell==shifted(entry.cell,dx,dy);
        bool reset = closes;
        for (const auto &site : before) {
            if (!reset) break;
            for (int z=site.first; z>=0; z=shifted(z,dx,dy)) {
                const auto it=before.find(z);
                const auto old=it==before.end() ? at(z) : it->second;
                if (old!=at(shifted(z,dx,dy))) { reset=false; break; }
            }
        }
        for (int i=0; i<p; ++i) undo();
        if (!closes) throw std::runtime_error("period does not close at the supplied entrance");
        if (!reset) throw std::runtime_error("translated future ray differs");
        return trace;
    }
};
