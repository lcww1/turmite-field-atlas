// Check the finite square of a polygon certificate in parallel-independent
// x strips, processed one at a time. No writes cross a site boundary.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>
#include <utility>
using namespace std;
struct Pt { int x,y,a; };
struct Piece {
    int r,s,dx,dy;
    bool repeats;
    int xlo,xhi,ylo,yhi;
    vector<Pt> pts;
};
int main(){
    ios_base::sync_with_stdio(false);cin.tie(nullptr);
    int T,last,n,len;
    cin>>T>>last>>n>>len;
    assert(cin && T>0 && T<=20000 && last>=0 && last<1000 && n>=2 && n<=21);
    assert(len>=0 && len<=2000000);
    vector<Pt> prelude(len);
    for(Pt &q:prelude) {
        cin>>q.x>>q.y>>q.a;
        assert(cin && abs(q.x)<=T && abs(q.y)<=T && q.a>0 && q.a<n);
    }
    int m;cin>>m;
    assert(cin && m>0 && m<100000);
    vector<Piece> schedule(m);
    int64_t total=0;
    for(Piece &p:schedule){
        cin>>p.r>>p.s>>p.dx>>p.dy>>p.repeats>>len;
        assert(cin && 0<len && len<=2000000 && abs(p.r)<=10000 && abs(p.s)<=10000 && abs(p.dx)<=10000 && abs(p.dy)<=10000);
        p.pts.resize(len);
        p.xlo=p.ylo=1000000;p.xhi=p.yhi=-1000000;
        for(Pt &q:p.pts){
            cin>>q.x>>q.y>>q.a;
            assert(cin && abs(q.x)<=1000000 && abs(q.y)<=1000000 && q.a>=0 && q.a<n);
            p.xlo=min(p.xlo,q.x);p.xhi=max(p.xhi,q.x);
            p.ylo=min(p.ylo,q.y);p.yhi=max(p.yhi,q.y);
        }
    }
    string extra;assert(!(cin>>extra));
    constexpr int width=4096;
    int side=2*T+1;
    for(int low=-T;low<=T;low+=width){
        const int high=min(T,low+width-1);
        vector<uint8_t> grid(int64_t(high-low+1)*side);
        for(auto q:prelude) if(low<=q.x && q.x<=high){
            auto &a=grid[(q.x-low)*side+q.y+T];assert(a==0);a=q.a;
        }
        int64_t count=0;
        for(int k=0;k<=last;k++){
            for(auto &p:schedule){
                const int reps=p.repeats?k:1;
                for(int j=0;j<reps;j++){
                    const int sx=k*p.r+j*p.dx,sy=k*p.s+j*p.dy;
                    if(sx+p.xhi<low || sx+p.xlo>high || sy+p.yhi< -T || sy+p.ylo>T)continue;
                    for(const auto &q:p.pts){
                        int x=sx+q.x,y=sy+q.y;
                        if(x<low || x>high || y< -T || y>T)continue;
                        auto &a=grid[(x-low)*side+y+T];
                        if(a!=q.a){
                            cerr<<"read mismatch at "<<x<<","<<y<<" block "<<k<<" expected "<<q.a<<" actual "<<int(a)<<"\n";
                            return 1;
                        }
                        a=(a+1==n?0:a+1);
                        ++count;
                    }
                }
            }
        }
        cerr<<"strip "<<low<<" "<<high<<" "<<count<<"\n";
        total+=count;
    }
    cout<<total<<'\n';
}
