// A separate writing stepper using Cartesian coordinates. Record an opening
// only after actually traversing the post-write circuit and finding home.
#include <array>
#include <string>
#include <vector>
#include <iostream>
#include <stdexcept>
#include <cstdint>
using namespace std;
constexpr int S=20064;
using Board=array<uint8_t,S>;
int at(int x,int y) {
    if (x< -55 || x>76 || y< -76 || y>75)throw runtime_error("outside the recorded box");
    return (y+76)*132+x+55;
}
struct Ant{
    int x=0,y=0,h=0;
    int code()const {return 4*at(x,y)+h;}
    bool origin()const {return x==0 && y==0 && h==0;}
    void advance(int old){
        h=(h+("RLLLLRRRRR"[old]=='R'?1:3))%4;
        if(h==0)++y;
        if(h==1)++x;
        if(h==2)--y;
        if(h==3)--x;
    }
};
bool connected(const Board& d, int z, Board* support=nullptr){
    Ant a{(z/4)%132-55,(z/4)/132-76,z%4};
    int count=0;
    do{
        if(a.origin())return true;
        if(++count>40128)throw runtime_error("circuit");
        int j=at(a.x,a.y);
        if(support)(*support)[j]=1;
        a.advance(d[j]);
    }while(a.code()!=z);
    return false;
}
int main(){
    ios::sync_with_stdio(false); cin.tie(nullptr);
    int limit,n;
    while(cin>>limit>>n){
        vector<int> goals(n);
        for(auto&x:goals)cin>>x;
        Board board={},support={};
        if(cin.get()!='\n'||!cin.read((char*)board.data(),S))throw runtime_error("short input");
        for(int q:goals)if(connected(board,q,&support))throw runtime_error("initially connected");
        Ant a;
        int trips=0,hit=-1,pose=-1,read=-1;
        long long t=0,start=-1,clock=-1,home=0;
        do{
            if(a.origin()){home=t;++trips;}
            int cell=at(a.x,a.y), c=board[cell];
            board[cell]=(c+1)%10;
            if(hit<0 && support[cell] && (c==0||c==4)){
                bool linked=false;
                for(int q:goals)linked|=connected(board,q);
                if(!linked)throw runtime_error("unexpected change to isolated circuit");
                start=home;clock=t;hit=trips;pose=a.code();read=c;
            }
            a.advance(c);
            ++t;
            if(t-home>40128)throw runtime_error("long trip");
        }while(!a.origin()||(hit<0 && trips<limit));
        cout<<hit<<' '<<start<<' '<<clock<<' '<<pose<<' '<<read<<' '<<t<<' '<<trips<<'\n';
        cout.write((char*)board.data(),S);
    }
}
