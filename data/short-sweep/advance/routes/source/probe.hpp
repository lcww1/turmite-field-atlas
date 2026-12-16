#define main prior_main
#include "depth.cpp"
#undef main
#include "parallel.hpp"
// Scratch evolution over the small rectangle needed for look-ahead.
// Keep previously changed off-board cells in a side table. Restore g exactly.
int period(G&g,int m,int M) {
    vector<Cell> h(3*M),before(3*M);
    vector<int> pi(3*M),X(3*M),Y(3*M);
    int x=g.x,y=g.y,d=g.d;
    unordered_map<uint64_t,int> extra;
    auto inside=[&](){return x>=g.l&&x<=g.r&&y>=g.b&&y<=g.u;};
    for(int i=0;i<3*M;i++){
        X[i]=x;Y[i]=y;h[i]=d;
        int a;
        if(inside()){
            Cell &v=g.at(x,y);before[i]=v;a=(v>>1)%m;v=g.next[v];
        }else{
            auto &v=extra[(uint64_t(uint32_t(x))<<32)|uint32_t(y)];a=v;v=(v+1)%m;
        }
        d=(d+g.rawturn[a])&3;x+=G::dx[d];y+=G::dy[d];
        if(i){int k=pi[i-1];while(k&&h[k]!=h[i]) k=pi[k-1];pi[i]=k+(h[k]==h[i]);}
    }
    for(int i=3*M-1;i>=0;i--){x=X[i];y=Y[i];if(inside())g.at(x,y)=before[i];}
    return 3*M-pi.back();
}
