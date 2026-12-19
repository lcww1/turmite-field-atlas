// Independent depth-first enumeration. Check displacements by reading the head trail.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

namespace {
constexpr int size_limit=1024;
struct Slot { uint64_t stamp; int turn, time; };
Slot grid[size_limit+16][2*size_limit+32];
struct Head { int x,y; };
Head trail[size_limit+1];
uint64_t serial;
Slot &cell(int x,int y){
    return grid[x][y+size_limit+16];
}
bool far(int x,int y,int from,int to,int r){
    for(int t=from;t<=to;++t)
        if(abs(trail[t].x-x)>r || abs(trail[t].y-y)>r) return true;
    return false;
}
}

int main(int argc,char** argv){
    if(argc!=3) return 1;
    const string rule=argv[1];
    const int r=stoi(argv[2]);
    if(rule.empty() || rule.size()>8 || rule.find_first_not_of("LR")!=string::npos ||
       r<1 || r>12) return 1;
    unordered_set<u16string> closed;
    vector<const u16string*> tasks;
    tasks.push_back(&*closed.emplace().first);
    long long returns=0, stale=0;
    int peak=0,last=0;
    int vx[]={0,1,0,-1}, vy[]={1,0,-1,0};
    u16string next;
    while(!tasks.empty()){
        const auto &state=*tasks.back(); tasks.pop_back();
        for(int j=0;j<2*r;j++){
            if(state.empty() && j!=0) break;
            int offset=(j%2?1:-1)*(1+2*(j/2));
            ++serial;
            bool seeded=false;
            for(int a:state){
                int x=a/512,y=(a/16)%32-16-offset,c=a%16;
                if(y<-r || y>r) continue;
                cell(x,y)={serial,c,0};
                seeded=true;
            }
            if(!seeded && !state.empty()) continue;
            int x=0,y=0,d=1,t=0;
            while(x>=0){
                if(t==size_limit){ cerr<<"excursion guard reached\n"; return 3; }
                peak=max(peak,x); last=max(last,t);
                trail[t]={x,y};
                Slot q=cell(x,y);
                int c=q.stamp==serial?q.turn:0;
                if(c && far(x,y,q.time,t,r)){ ++stale; break; }
                cell(x,y)={serial,(c+1)%int(rule.size()),t};
                d=(d+(rule[c]=='R'?1:3))%4;
                x+=vx[d]; y+=vy[d]; ++t;
            }
            if(x>=0) continue;
            ++returns;
            trail[t]={x,y};
            next.clear();
            for(int u=0;u<r;u++){
                for(int v=y-r;v<=y+r;v++){
                    Slot q=cell(u,v);
                    if(q.stamp==serial && q.turn && !far(u,v,q.time,t,r))
                        next.push_back(512*u+16*(16+v-y)+q.turn);
                }
            }
            auto pair=closed.insert(next);
            if(pair.second) tasks.push_back(&*pair.first);
            if(closed.size()>16000000){ cerr<<"state budget exhausted\n"; return 2; }
        }
    }
    cout<<rule<<','<<r<<','<<closed.size()<<','<<returns<<','<<stale<<','<<peak<<','<<last<<'\n';
}
