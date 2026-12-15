// Four disjoint walks on one core. All moved-to cells are counted on
// first departure, except a still virgin final head, handled on flush.
struct Lane {
    G *g;
    I p,n;
    int d; unsigned parity;
    Cell *a,*t,*r;
    static constexpr I delta[]={G::W,1,-G::W,-1};
    void setup(G* h) {
        g=h;n=g->n;p=G::index(g->x,g->y);d=g->d;
        a=g->mem;t=g->turn;r=g->next;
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
    // Starting at a multiple of four, parity starts at 0 for north and 1 for south.
    // Each right turn toggles parity. Steps alternate axes, with 1 denoting
    // east then north, and west then south during the second half of a quartet.
    template<int stride> inline void fast() {
        unsigned z=a[p];n+=!z;
        parity^=z;
        a[p]=r[z];p+=((I(parity&1u)<<1)-1)*stride;
    }
    bool inner(int k){return X(p)-g->l>=k&&g->r-X(p)>=k&&Y(p)-g->b>=k&&g->u-Y(p)>=k;}
    bool guard(){return abs(X(p))>=G::H-1024||abs(Y(p))>=G::H-1024||n>=2000000000LL;}
};
template<int N> I advance_group(G** h,I requested) {
    Lane s[N];
    for(int j=0;j<N;j++)s[j].setup(h[j]);
    bool aligned=true;
    for(int j=1;j<N;j++) aligned&= ((h[j]->t-h[0]->t)&3)==0;
    I left=requested;
    while(left>0){
        // 512 moves from >1023 cells away cannot touch an edge
        bool halt=false;
        for(int j=0;j<N;j++)halt|=s[j].guard();
        if(halt)break;
        int k=int(min(left,256LL));left-=k;
        // The ant turns at every step. Either coordinate changes by at
        // most ceil(k/2). Only the boundary case can change the extents.
        bool inner=aligned;
        for(int j=0;j<N;j++)inner&=s[j].inner((k+1)/2);
        if(__builtin_expect(inner,1)){
            int i=0;
            while(i<k && ((h[0]->t+requested-left-k+i)&3)){
                for(int j=0;j<N;j++)s[j].template step<false>();
                ++i;
            }
            if(i+4<=k){
                for(int j=0;j<N;j++)s[j].parity=s[j].d>>1;
                for(;i+4<=k;i+=4){
                    #pragma clang loop unroll(full)
                    for(int j=0;j<N;j++)s[j].template fast<1>();
                    #pragma clang loop unroll(full)
                    for(int j=0;j<N;j++)s[j].template fast<G::W>();
                    #pragma clang loop unroll(full)
                    for(int j=0;j<N;j++)s[j].template fast<-1>();
                    #pragma clang loop unroll(full)
                    for(int j=0;j<N;j++)s[j].template fast<-G::W>();
                }
                for(int j=0;j<N;j++)s[j].d=(s[j].parity&1u)<<1;
            }
            for(;i<k;++i)for(int j=0;j<N;j++)s[j].template step<false>();
        }else for(int i=0;i<k;i++){
            #pragma clang loop unroll(full)
            for(int j=0;j<N;j++)s[j].template step<true>();
        }
    }
    for(int j=0;j<N;j++)s[j].out(requested-left);
    return requested-left;
}
