// RLLLLRRRRR. Continuous physical walk on the unfurled 132 by 152 field.
// Input one home board. Outputs changed trips, their squares and all outer departures.
#include <array>
#include <fstream>
#include <iostream>
#include <cstdint>
#include <stdexcept>
using namespace std;
using Tick = int64_t;
struct Pose { int x,y,h; };
bool same(Pose a, Pose b){return a.x==b.x && a.y==b.y && a.h==b.h;}
constexpr Pose home{0,0,0}, mark{-36,7,3};
constexpr Tick beginClock=57859800081812LL,endClock=57860529984495LL;
constexpr int N=132*152;
array<unsigned char,N> grid{},mask{};
void require(bool ok){if(!ok)throw runtime_error("unexpected trace");}
int cell(Pose p){
    require(p.x>=-55 && p.x<=76 && p.y>=-76 && p.y<=75);
    return (p.y+76)*132+p.x+55;
}
Pose advanceOne(Pose p,int c){
    constexpr int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
    int h=(p.h+((c>=1&&c<=4)?3:1))&3;
    return {p.x+dx[h],p.y+dy[h],h};
}
bool track(){
    mask.fill(0);
    bool attached=false;
    int i=0;
    Pose q=mark;
    do {
        int index=cell(q);
        mask[index]=1;
        if(same(q,home))attached=true;
        q=advanceOne(q,grid[index]);
        require(++i<=4*N);
    }while(!same(q,mark));
    return attached;
}
int main(){
    ifstream input("first.bin",ios::binary);
    input.read(reinterpret_cast<char*>(grid.data()),N);
    require(input.gcount()==N && !track());
    ofstream squares("squares.bin",ios::binary),affected("affected.csv"),outer("outer.csv");
    Tick u=beginClock,count=0;
    Pose p=home;
    bool linked=false;
    int touches=0,joins=0,locations[4]={},digits[4]={};
    for(Tick t=u;t<=endClock;++t){
        int a=cell(p),c=grid[a]; require(c<10);
        if(p.x<=-27 || p.x>=27 || p.y>=27 || p.y<=-28)
            outer<<t<<','<<p.x<<','<<p.y<<','<<p.h<<','<<c<<'\n';
        require(same(p,mark)==(t==endClock));
        if(t==endClock)break;
        if(t-u<4){locations[t-u]=a;digits[t-u]=c;}
        grid[a]=(c==9?0:c+1);
        if(mask[a]&&(c==0||c==4)){
            bool next=track();
            if(!linked&&next)++joins;
            linked=next;++touches;
        }
        p=advanceOne(p,c);
        if(!same(p,home))continue;
        ++count;
        if(touches){
            affected<<u<<','<<t+1<<','<<count<<','<<joins<<','<<linked<<'\n';
            if(t-u==3){
                auto before=grid;
                for(int j=3;j>=0;--j)before[locations[j]]=digits[j];
                squares.write(reinterpret_cast<char*>(before.data()),N);
            }
        }
        require(linked==(t+1==endClock-111));
        u=t+1;touches=joins=0;
    }
    require(count==53469361 && u==endClock-111);
    squares.close();affected.close();outer.close();
    require(squares.good() && affected.good() && outer.good());
    cout<<endClock-beginClock<<" moves, "<<count<<" complete home trips, first marker at "<<endClock<<'\n';
}
