// Independent literal trajectory check. Input contains no polygon or schedule.
#include <cassert>
#include <cstdint>
#include <cstring>
#include <iostream>
#include <memory>
#include <string>
#include <map>
#include <array>
using namespace std;
struct Cell { uint32_t prior=0; unsigned colour=0, departures=0; };
using Tile=array<Cell,64*64>;
map<pair<int,int>,unique_ptr<Tile>> tiles;
Cell& at(int x,int y) {
    static int qx=0,qy=0;
    static Tile* prev=nullptr;
    int dx=(unsigned)x&63,dy=(unsigned)y&63;
    if(!prev || x-dx!=qx || y-dy!=qy) {
        qx=x-dx;qy=y-dy;
        auto& t=tiles[{qx,qy}];
        if(!t)t=make_unique<Tile>();
        prev=t.get();
    }
    return (*prev)[dx*64+dy];
}
int main() {
    string word;
    int n;
    cin >> word >> n;
    assert(word=="LLRLRRLL");
    while(n--) {
        int x,y,c;
        cin >> x >> y >> c;
        assert(cin && c>=1 && c<8 && !at(x,y).colour);
        at(x,y).colour=c;
    }
    int x=0,y=0,h=0;
    unsigned area=0;
    constexpr int levels[]={1900,3600,6400,7400,7600};
    constexpr int L=sizeof(levels)/sizeof(levels[0]);
    unsigned missed[L]={},fifth[L]={};
    for(unsigned t=0;t<(1u<<26);++t) {
        Cell &a=at(x,y);
        if(!a.prior)++area;
        if(a.colour && a.prior) {
            uint64_t lag=t+1-a.prior;
            for(int i=0;i<L;i++) if(lag*10000>uint64_t(levels[i])*t){
                ++missed[i];
                if(a.departures==4)++fifth[i];
            }
        }
        a.prior=t+1;++a.departures;
        h=(h+(word[a.colour]=='L'?3:1))%4;
        a.colour=(a.colour+1)%8;
        if(h%2) x+=2-h; else y+=1-h;
        if(t+1==(1u<<22) || t+1==(1u<<24) || t+1==(1u<<26)) {
            for(int i=0;i<L;i++)
                cout << t+1 << ' ' << area << ' ' << levels[i] << ' ' << missed[i] << ' ' << fifth[i]
                     << ' ' << x << ' ' << y << ' ' << h << endl;
        }
    }
}
