// Independent enumeration with a byte per site, absolute row limits and depth-first traversal.
#include <algorithm>
#include <cstdlib>
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

int main() {
    int h,p;
    string steps;
    while (cin >> h >> p >> steps) {
        if (h < 7 || h > 8 || p < 0 || p > 1 || steps.size() > 13) return 3;
        vector<int> offsets = {0};
        for (char ch : steps) {
            if (ch<'0' || ch>'2') return 3;
            offsets.push_back(offsets.back()+ch-'1');
        }
        size_t n = offsets.size();
        vector<string> stack = {string(n*h,0)};
        unordered_set<string> known = {stack.front()};
        long long returned=0, left=0, count=0;
        int longest=0, farthest=0;
        while (!stack.empty()) {
            string base = stack.back();
            stack.pop_back();
            for (int r=h-1; r>=0; --r) {
                if ((r&1)!=p) continue;
                string tape = base;
                // East, South, West, North. The board is stored in row order.
                int heading=0, col=0, row=r, length=0;
                while (col>=0) {
                    if (size_t(col)>=n) return 4;
                    if (row<offsets[col] || row>=offsets[col]+h) break;
                    farthest=max(farthest,col);
                    char& ink=tape[(row-offsets[col])*n+col];
                    heading=(heading+(ink==1 ? 1 : 3))%4;
                    ink=(ink+1)%3;
                    switch (heading) {
                        case 0: ++col; break;
                        case 1: --row; break;
                        case 2: --col; break;
                        default: ++row;
                    }
                    if (++length>=4096) return 5;
                }
                longest=max(longest,length);
                count+=length;
                if (col<0) {
                    ++returned;
                    if (known.insert(tape).second) stack.push_back(tape);
                    if (known.size()>200000) return 6;
                } else ++left;
            }
        }
        cout << h << "," << p << "," << steps << "," << known.size() << "," << returned
             << "," << left << "," << farthest << "," << longest << "," << count << "\n";
    }
}
