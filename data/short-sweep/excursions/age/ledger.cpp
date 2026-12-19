// Independent implementation using a clock-indexed ledger and a stamped board.
// Ages are one-based indices in a UTF-16 string (zero means no live write).
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

namespace {
constexpr int guard=1024;
struct Slot { uint64_t generation; int index; };
Slot tape[guard+1][2*guard+1];
struct Event { int x,y,ink,time; };
Event events[guard+64];
int n;
uint64_t generation;
void writeAt(int x,int y,int ink,int time){
    tape[x][guard+y]={generation,n};
    events[n++]={x,y,ink,time};
}
int readAt(int x,int y){
    auto a=tape[x][guard+y];
    return a.generation==generation?a.index:-1;
}
int encode(int x,int y,int c){
    return 512*x+8*(32+y)+c;
}
}

int main(int argc,char** argv){
    if(argc!=3) return 1;
    const string rule=argv[1];
    const int h=stoi(argv[2]);
    if (rule.empty() || rule.size()>8 || rule.find_first_not_of("LR")!=string::npos ||
        h<4 || h%4 || h>48) return 1;
    unordered_set<u16string> closed;
    vector<const u16string*> tasks;
    tasks.push_back(&*closed.emplace().first);
    long long returns=0, stale=0;
    int far=0,last=0;
    int vx[]={0,1,0,-1}, vy[]={1,0,-1,0};
    u16string next;
    while(!tasks.empty()){
        auto &state=*tasks.back(); tasks.pop_back();
        // displacement magnitudes 1,3,5,..., with both signs.
        for (int distance=1; distance<h/2; distance+=2){
            for (int off:{distance,-distance}){
                if (state.empty() && off!=-1) continue;
                ++generation;
                n=0;
                for (int a=1; a<=int(state.size()); ++a){
                    int e=state[a-1];
                    if(!e) continue;
                    int remaining=h-a-2*distance;
                    int x=e/512,y=(e/8)%64-32-off;
                    if (2*x<=remaining && 2*abs(y)<=remaining+1)
                        writeAt(x,y,e%8,remaining-h);
                }
                if(n==0 && !state.empty()) continue;
                int x=0,y=0,d=1,t=0;
                while (x>=0){
                    if(t==guard){ cerr<<"excursion guard reached\n"; return 3; }
                    far=max(far,x); last=max(last,t);
                    int i=readAt(x,y);
                    int c=i<0?0:events[i].ink;
                    if(c && events[i].time<t-h){ ++stale; break; }
                    writeAt(x,y,(c+1)%rule.size(),t);
                    d=(d+(rule[c]=='R'?1:3))%4;
                    x+=vx[d]; y+=vy[d]; ++t;
                }
                if(x>=0) continue;
                ++returns;
                next.clear();
                for(int i=0;i<n;i++){
                    auto e=events[i];
                    int age=t-e.time, v=e.y-y, rem=h-age;
                    if (!e.ink || 2*(e.x-x)>rem || 2*abs(v)>rem+1 ||
                        readAt(e.x,e.y)!=i) continue;
                    if(int(next.size())<age) next.resize(age);
                    next[age-1]=encode(e.x,v,e.ink);
                }
                auto pair=closed.insert(next);
                if(pair.second) tasks.push_back(&*pair.first);
                if(closed.size()>16000000){ cerr<<"state budget exhausted\n"; return 2; }
            }
        }
    }
    cout<<rule<<','<<h<<','<<closed.size()<<','<<returns<<','<<stale<<','<<far<<','<<last<<'\n';
}
