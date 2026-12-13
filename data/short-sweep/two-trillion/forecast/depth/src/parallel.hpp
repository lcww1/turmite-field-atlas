// Four disjoint walks on one core. All moved-to cells are counted on
// first departure, except a still virgin final head, handled on flush.
struct Lane {
    G *g;
    I p,n;
    int d;
    Cell *a,*t,*r;
    static constexpr I delta[]={G::W,1,-G::W,-1};
    void setup(G* h) {
        g=h;n=g->n;p=G::index(g->x,g->y);d=g->d;a=g->mem;t=g->turn;r=g->next;
    }
    static int X(I q){return (q&(G::W-1))-G::H;}
    static int Y(I q){return q/G::W-G::H;}
    void mark() {
        g->l=min(g->l,X(p));g->r=max(g->r,X(p));g->b=min(g->b,Y(p));g->u=max(g->u,Y(p));
    }
    void out(I k) {
        g->n=n;g->x=X(p);g->y=Y(p);g->d=d;g->t+=k;mark();
    }
    template<bool track> inline void step() {
        Cell z=a[p];
        d=(d+t[z])&3;
        a[p]=r[z];
        n+=!z; if constexpr(track)if(!z)mark();
        p+=delta[d];
    }
    bool inner(int k){return X(p)-g->l>=k&&g->r-X(p)>=k&&Y(p)-g->b>=k&&g->u-Y(p)>=k;}
    bool guard(){return abs(X(p))>=G::H-1024||abs(Y(p))>=G::H-1024||n>=2000000000LL;}
};
template<int N> I advance_group(G** h,I requested) {
    Lane s[N];
    for(int j=0;j<N;j++)s[j].setup(h[j]);
    I left=requested;
    while(left>0){
        // 512 moves from >1023 cells away cannot touch an edge
        bool halt=false;
        for(int j=0;j<N;j++)halt|=s[j].guard();
        if(halt)break;
        int k=int(min(left,256LL));left-=k;
        // The ant turns at every step. Either coordinate changes by at
        // most ceil(k/2). Only the boundary case can change the extents.
        bool inner=true;
        for(int j=0;j<N;j++)inner&=s[j].inner((k+1)/2);
        if(__builtin_expect(inner,1)){
            for(int i=0;i<k;i++){
                #pragma clang loop unroll(full)
                for(int j=0;j<N;j++)s[j].template step<false>();
            }
        }else for(int i=0;i<k;i++){
            #pragma clang loop unroll(full)
            for(int j=0;j<N;j++)s[j].template step<true>();
        }
    }
    for(int j=0;j<N;j++)s[j].out(requested-left);
    return requested-left;
}
