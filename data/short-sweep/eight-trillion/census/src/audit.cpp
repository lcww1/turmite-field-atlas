// Independent forward and inverse check. Uses raw residues and a touched flag.
// No source shared with walk.cpp. East and north are positive.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>
using namespace std;
using Tick=long long;
using P=pair<int,int>;
using Cell=unsigned char;
static void require(bool ok,const string& why){if(!ok)throw runtime_error(why);}
static const int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
struct Event{int x,y,h,c;};
struct Walk {
    static constexpr int N=128;
    using Block=array<Cell,N*N>;
    unordered_map<uint64_t,unique_ptr<Block>> tiles;
    Block* active=nullptr;
    int ox=0,oy=0;
    string rule;
    int x=0,y=0,h=0,left=0,right=0,below=0,above=0,m;
    Tick clock=0,area=1;
    explicit Walk(string w):rule(w),m(w.size()){touch();}
    Cell* find(int a,int b,bool create){
        if(active&&unsigned(a-ox)<N&&unsigned(b-oy)<N)return &(*active)[a-ox+(b-oy)*N];
        int tx=(a>=0?a/N:-1-((-a-1)/N)),ty=(b>=0?b/N:-1-((-b-1)/N));
        uint64_t key=uint64_t(uint32_t(ty))<<32|uint32_t(tx);
        auto q=tiles.find(key);
        if(q==tiles.end()){
            if(!create)return nullptr;
            require(tiles.size()<110000,"audit memory guard");
            q=tiles.emplace(key,make_unique<Block>()).first;
        }
        active=q->second.get();ox=tx*N;oy=ty*N;
        return &(*active)[a-ox+(b-oy)*N];
    }
    void touch(){*find(x,y,true)=128;}
    int at(int a,int b){Cell* ptr=find(a,b,false);return ptr?(*ptr&127):0;}
    void step(){
        Cell& cell=*find(x,y,true);
        int old=cell&127;
        cell=Cell(128|((old+1)%m));
        h=(h+(rule[old]=='L'?3:1))%4;
        x+=dx[h];y+=dy[h];++clock;
        Cell& next=*find(x,y,true);
        if(!next){
            next=128;++area;
            left=min(left,x);right=max(right,x);below=min(below,y);above=max(above,y);
        }
    }
    void undo(){
        x-=dx[h];y-=dy[h];--clock;
        Cell& cell=*find(x,y,true);
        int old=((cell&127)+m-1)%m;cell=128|old;
        h=(h+(rule[old]=='L'?1:3))%4;
    }
    Event event(){return {x,y,h,at(x,y)};}
    string state()const{
        ostringstream s;
        s<<clock<<" "<<area<<" "<<right-left+1<<" "<<above-below+1<<" "<<x<<" "<<y<<" "<<h
         <<" "<<left<<" "<<right<<" "<<below<<" "<<above;
        return s.str();
    }
};
// Project a vector onto the integer drift, returning -1 when it is not kD for k>=0.
int along(int x,int y,int u,int v){
    if(Tick(x)*v!=Tick(y)*u)return -1;
    if(u?x%u!=0:y%v!=0)return -1;
    return u?x/u:y/v;
}
string verify_highway(Walk& a,int period,int u,int v,const string& expected,const string& support){
    require(period>=1&&period<=65536&&(u||v),"invalid candidate");
    Tick start=a.clock;
    vector<Event> ring;
    ifstream in(expected);
    string header;getline(in,header);
    require(header=="phase,x,y,incoming_heading,read","trace header");
    for(int i=0;i<period;i++){
        auto e=a.event();ring.push_back(e);
        string line;getline(in,line);ostringstream s;
        s<<i<<","<<e.x<<","<<e.y<<","<<e.h<<","<<e.c;require(line==s.str(),"trace event");
        a.step();
    }
    require(a.x==ring[0].x+u&&a.y==ring[0].y+v&&a.h==ring[0].h,"end pose");
    for(int i=0;i<period;i++)a.undo();
    require(a.clock==start,"reverse period");
    // Count exactly how many earlier departures reach each phase at each copy.
    // Initial colours on these rays become identically zero outside the old box.
    map<P,int> nonzero;
    Tick checks=0;
    for(int i=0;i<period;i++){
        Event r=ring[i];
        vector<int> gaps;
        for(int j=0;j<period;j++){
            int k=along(ring[j].x-r.x,ring[j].y-r.y,u,v);
            if(k>0||(k==0&&j<i))gaps.push_back(k);
        }
        sort(gaps.begin(),gaps.end());
        size_t n=0;
        for(int k=0;;k++){
            int x=r.x+k*u,y=r.y+k*v;
            bool beyond=x<a.left||x>a.right||y<a.below||y>a.above;
            int z=a.at(x,y);
            if(z)nonzero[{x,y}]=z;
            while(n<gaps.size()&&gaps[n]<=k)++n;
            ++checks;
            require((z+int(n))%a.m==r.c,"future symbol");
            if(beyond&&n==gaps.size())break;
        }
    }
    ofstream file(support);file<<"x,y,colour\n";
    for(auto& pair:nonzero)file<<pair.first.first<<","<<pair.first.second<<","<<pair.second<<"\n";
    file.close();require(file.good(),"support output");
    Tick path=0,pose=0,full=0;
    for(int k=period-1;a.clock>0;k=(k+period-1)%period){
        a.undo();
        Event old=a.event(),later=ring[k];
        bool position=old.x+u==later.x&&old.y+v==later.y;
        bool heading=position&&old.h==later.h;
        if(!full&&(!heading||old.c!=later.c))full=a.clock+1;
        if(!pose&&!heading)pose=a.clock+1;
        if(!position){path=a.clock+1;break;}
        ring[k]=old;
    }
    require(path<=pose&&pose<=full&&full<=start,"onset clocks");
    ostringstream result;result<<path<<" "<<pose<<" "<<full<<" "<<checks<<" "<<nonzero.size();
    return result.str();
}
int main(int argc,char** argv)try{
    require(argc==4||argc==9,"audit RULE T prefix or ... P DX DY PERIOD_CSV SEED_CSV");
    Walk a(argv[1]);Tick t=stoll(argv[2]);
    for(Tick i=0;i<t;i++)a.step();
    ofstream out(argv[3]);out<<a.state()<<"\n";
    if(argc==9)out<<verify_highway(a,stoi(argv[4]),stoi(argv[5]),stoi(argv[6]),argv[7],argv[8])<<"\n";
    out.close();require(out.good(),"audit result");
    return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
