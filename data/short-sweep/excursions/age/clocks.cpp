/* Exhaust all recent paint states at crossings into a fresh half-plane.
   Each state is identified by its entire string, never just a hash.
   Build with c++ -std=c++17 -O3 clocks.cpp -o clocks. */
#include <algorithm>
#include <cstdlib>
#include <deque>
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

struct Paint { int x, y, c, time; };
static constexpr int limit=4096;
int main(int argc,char **argv){
    if (argc<3 || argc>4) return 1;
    const string w=argv[1];
    const int D=stoi(argv[2]);
    const size_t budget=argc==4?stoull(argv[3]):16000000;
    if (w.empty() || w.size()>127 || w.find_first_not_of("LR")!=string::npos ||
        D<4 || D>120 || D%4 || !budget) return 1;
    unordered_set<string> seen;
    deque<const string *> queue;
    auto add=[&](const string &s){
        auto [it,newState]=seen.insert(s);
        if (newState) queue.push_back(&*it);
        if (seen.size()>budget){ cerr<<"state budget exhausted\n"; exit(2); }
    };
    add("");
    long long exits=0,alarms=0;
    int depth=0,latest=0;
    vector<Paint> table;
    string key;
    // x,y at t=0 are the entry position. Previous departures have time <0.
    while (!queue.empty()){
        const string &s=*queue.front(); queue.pop_front();
        // The empty state represents a first, or fully reset, entry.
        // Only the shortest outside time for each odd displacement is needed.
        for (int b=1-D/2; b<D/2; b+=2){
            if (s.empty() && b!=1) continue;
            int g=2*abs(b);
            table.clear();
            for (size_t i=0;i<s.size();i+=4){
                int age=g+s[i+3], ry=s[i+1]-64-b;
                if (age+max(2*s[i],2*abs(ry)-1)<=D)
                    table.push_back({s[i],ry,s[i+2],-age});
            }
            if (!s.empty() && table.empty()) continue;
            int x=0,y=0,dx=1,dy=0,t=0;
            for (;;){
                if (t>=limit){ cerr<<"excursion guard reached\n"; return 3; }
                depth=max(depth,x);
                latest=max(latest,t);
                auto p=find_if(table.begin(),table.end(),[&](Paint a){return a.x==x && a.y==y;});
                if (p!=table.end() && t-p->time>D){ ++alarms; break; }
                int c=0;
                if (p!=table.end()){ c=p->c; table.erase(p); }
                if (c+1<int(w.size())) table.push_back({x,y,c+1,t});
                int turn=w[c]=='L'?1:-1;
                int nx=-turn*dy,ny=turn*dx;
                dx=nx; dy=ny;
                x+=dx; y+=dy; ++t;
                if (x>=0) continue;
                ++exits;
                // Store nonzero writes at the exit relative to (-1,y), oldest first.
                key.clear();
                for (auto a:table){
                    int age=t-a.time, ry=a.y-y;
                    if (age+max(2*(a.x+1),2*abs(ry)-1)>D) continue;
                    key+=char(a.x); key+=char(ry+64);
                    key+=char(a.c); key+=char(age);
                }
                add(key);
                break;
            }
        }
    }
    cout<<w<<','<<D<<','<<seen.size()<<','<<exits<<','<<alarms<<','<<depth<<','<<latest<<'\n';
}
