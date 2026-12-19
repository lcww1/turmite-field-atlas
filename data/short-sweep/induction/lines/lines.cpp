// Exhaust symbolic LRL excursions. The four line clocks suffice for the distance test.
// Compile with c++ -O3 -std=c++17 -pthread lines.cpp -o lines.
#include <algorithm>
#include <array>
#include <atomic>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <memory>
#include <thread>
#include <vector>
using namespace std;
using U=uint64_t;
constexpr int T=1024, padding=32, size_x=T/2+1, size_y=T+3;
enum Colour: unsigned char {zero,one,two,zero_or_one,any};
struct Stats{
    U forks=0,returns=0,stops=0;
    int depth=0,last=0;
    void merge(Stats s){
        forks+=s.forks; returns+=s.returns; stops+=s.stops;
        depth=max(depth,s.depth); last=max(last,s.last);
    }
};
struct Search {
    int r,cut,task,side;
    Stats total;
    // A site or a line stores its last departure clock plus one. Zero denotes unseen.
    int site[size_x][size_y]{};
    int xs[size_x+2*padding]{},ys[size_y+2*padding]{};
    Colour paint[T+1]{};
    inline bool own(int level)const{return level>=cut || !(task>>level);}
    void visit(int x,int y,int dx,int dy,int n,int level){
        if(x<0){
            if(own(level))++total.returns;
            return;
        }
        if(n>T){cerr<<"excursion guard reached\n";exit(2);}
        total.depth=max(total.depth,x); total.last=max(total.last,n-1);
        int &s=site[x][y+T/2+1];
        int *cx=xs+(x+padding),*cy=ys+(y+T/2+1+padding);
        int before=s,wx=*cx,wy=*cy;
        const int h=r+1;
        bool far=cx[-h]>s || cx[h]>s || cy[-h]>s || cy[h]>s;
        Colour c;
        if(before==0){
            bool allowed=x<r && y>=-r+(side>0) && y<=r-(side<0);
            c=allowed && !far ? any : zero;
        }else{
            c=paint[before];
            if(far){
                if(c==one || c==two){
                    if(own(level))++total.stops;
                    return;
                }
                c=zero;
            }
        }
        s=*cx=*cy=n;
        if(c==any || c==zero_or_one){
            if(own(level))++total.forks;
            if(level>=cut || ((task>>level)&1)){
                paint[n]=(c==any?zero_or_one:one);
                visit(x-dy,y+dx,-dy,dx,n+1,level+1);
            }
            if(level>=cut || !((task>>level)&1)){
                paint[n]=two;
                visit(x+dy,y-dx,dy,-dx,n+1,level+1);
            }
        }else if(c==one){
            paint[n]=two;
            visit(x+dy,y-dx,dy,-dx,n+1,level);
        }else{
            paint[n]=(c==zero?one:zero);
            visit(x-dy,y+dx,-dy,dx,n+1,level);
        }
        s=before; *cx=wx; *cy=wy;
    }
};
int main(int argc,char** argv){
    if(argc<2 || argc>5)return 1;
    int r=atoi(argv[1]),threads=argc>2?atoi(argv[2]):1;
    int cut=argc>3?atoi(argv[3]):0,side=argc>4?atoi(argv[4]):0;
    if(r<1 || r>15 || threads<1 || threads>32 || cut<0 || cut>20 || side< -1 || side>1)return 1;
    atomic<int> next{0};
    vector<Stats> stats(threads);
    vector<thread> group;
    for(int i=0;i<threads;i++) group.emplace_back([&,i]{
        auto s=make_unique<Search>();
        s->r=r; s->cut=cut; s->side=side;
        for(;;){
            int task=next.fetch_add(1);
            if(task>=(1<<cut)) break;
            s->task=task;
            s->visit(0,0,1,0,1,0);
        }
        stats[i]=s->total;
    });
    for(auto &t:group)t.join();
    Stats all;
    for(auto s:stats)all.merge(s);
    if(all.forks+1!=all.returns+all.stops){cerr<<"tree mismatch\n";return 3;}
    cout<<r<<','<<side<<','<<all.forks<<','<<all.returns<<','<<all.stops<<','<<all.depth<<','<<all.last<<'\n';
}
