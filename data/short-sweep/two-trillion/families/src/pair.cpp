// Independent check of the mixed family with a reflected, south-positive walk.
// The first column of a padded block is a guard, not a neighbour of its last.
// No value on a retired tile may ever be consulted. A violation aborts the run.
#include <algorithm>
#include <array>
#include <climits>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <list>
#include <map>
#include <memory>
#include <set>
#include <stdexcept>
#include <string>
using namespace std;
using Byte=unsigned char;
using I=long long;
using Point=pair<int,int>;
constexpr int N=256,B=N+2,step[4]={-B,1,B,-1};
constexpr size_t limit=16384;
struct Tile{
    array<Byte,B*B> grid;
    list<Point>::iterator visit;
    explicit Tile(list<Point>::iterator q):visit(q){
        grid.fill(0);
        for(int i=0;i<B;i++)grid[i]=grid[B*(B-1)+i]=grid[i*B]=grid[(i+1)*B-1]=255;
    }
};
struct Strip{
    map<Point,unique_ptr<Tile>> resident;
    set<Point> retired;
    list<Point> recent;
    Tile* get(Point id){
        auto it=resident.find(id);
        if(it!=resident.end()){
            recent.splice(recent.begin(),recent,it->second->visit);
            return it->second.get();
        }
        if(retired.count(id))throw runtime_error("reference to retired tile");
        if(resident.size()==limit){
            retired.insert(recent.back());
            resident.erase(recent.back());
            recent.pop_back();
        }
        recent.push_front(id);
        return resident.emplace(id,make_unique<Tile>(recent.begin())).first->second.get();
    }
};
int base(int a){return ((a+N/2+N*400000)/N-400000)*N-N/2;}
int main(int argc,char**argv)try{
    if(argc!=4)throw runtime_error("pair RULE LIMIT OUTPUT");
    string w=argv[1];I final=stoll(argv[2]);int m=w.size();
    if(final>100000000000LL||m!=12||w[0]!='L')throw runtime_error("arguments");
    // Complement the turns. In this frame x points east, y south.
    int turns[256]={};Byte next[256]={};
    for(int i=0;i<=m;i++){
        int code=i==m?0:128+i;
        turns[code]=w[i%m]=='L'?1:3;
        next[code]=128|(i+1)%m;
    }
    Strip board;
    I t=0,count=0;
    int x=0,y=0,h=0,l=0,r=0,b=0,u=0;
    ofstream out(argv[3]);
    for(I goal=1000000;goal<=final;goal*=10){
        while(t<goal){
            int ox=base(x),oy=base(y);
            auto mem=board.get({ox,oy})->grid.data();
            int p=(y-oy+1)*B+x-ox+1;
            while(t<goal){
                Byte z=mem[p];
                if(z==255)break;
                if(!z){
                    int a=p%B+ox-1,c=p/B+oy-1;
                    l=min(l,a);r=max(r,a);b=min(b,c);u=max(u,c);++count;
                }
                mem[p]=next[z];
                h=(h+turns[z])%4;
                p+=step[h];++t;
            }
            x=p%B+ox-1;y=p/B+oy-1;
            if(abs(x)>50000000||abs(y)>50000000)throw runtime_error("coordinate bound");
        }
        int a=base(x),c=base(y);
        Byte z=board.get({a,c})->grid[(y-c+1)*B+x-a+1];
        int L=-max(r,x),R=-min(l,x),D=-max(u,y),U=-min(b,y);
        out<<t<<" "<<count+int(!z)<<" "<<R-L+1<<" "<<U-D+1<<" "<<-x<<" "<<-y<<" "<<(4-h)%4
           <<" "<<L<<" "<<R<<" "<<D<<" "<<U<<" "<<board.resident.size()<<" "<<board.retired.size()<<"\n";
        out.flush();
    }
    if(!out||t!=final)throw runtime_error("output or final clock");
    return 0;
}catch(const exception&e){cerr<<e.what()<<"\n";return 1;}
