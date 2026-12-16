#pragma once

#include <array>
#include <cstdint>
#include <stdexcept>
#include <vector>

using Clock = std::uint64_t;
static void check(bool ok, const char* why) {
    if (!ok) throw std::runtime_error(why);
}

struct Walker {
    static constexpr int width = 8192, half = width / 2, origin = half * width + half;
    const std::array<int, 4> delta{width, 1, -width, -1};
    std::vector<std::uint8_t> board = std::vector<std::uint8_t>(width * width);
    Clock time = 0;
    int cell = origin, heading = 0;
    unsigned area = 0, laps = 0;

    Walker() {
        for (int i = 0; i < width; ++i) {
            board[i] = board[(width - 1) * width + i] = 128;
            board[i * width] = board[i * width + width - 1] = 128;
        }
    }

    bool home() const { return cell == origin && heading == 0; }
    int x() const { return cell % width - half; }
    int y() const { return cell / width - half; }
    bool corner() const {
        return (board[cell-1] == 0 || board[cell+1] == 0)
            && (board[cell-width] == 0 || board[cell+width] == 0);
    }
    void step() {
        const unsigned s = board[cell];
        check(s != 128, "walk reached the finite guard border");
        area += (s == 0);
        heading = (heading + ((s & 2) ? 1 : 3)) & 3;
        board[cell] = 4 | ((s + 1) & 3);
        cell += delta[heading];
        laps += home();
        ++time;
    }
    void runTo(Clock stop) { while (time < stop) step(); }
};
