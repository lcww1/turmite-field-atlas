// A second calculation from the old home path only, after eligibility.
// Use the original sense of the bend (the read at the instant of the switch).
// Return the dimension and whether the original exit is lost.
struct Class42 {U total,ready,keep;};
std::map<std::tuple<int,int,int,int,int>,Class42> tests42;

template<int K> void colours(U t,int n,int m,int k,int expectedLinks,int p,bool away,bool keep){
    using Bits=std::bitset<K>;
    int l[K],r[K],nx=0,ny=0,nlinks=0;
    bool x[K];
    need(k<=K);
    for(int j=0;j<k;j++){l[j]=r[j]=-1;}
    bool bend=rightward[P[n-1]/4];
    for(int i=0;i<n;i++){
        int cell=P[i]/4;
        if(tog[cell]!=t)continue;
        int j=which[cell];need(j>=0&&j<k);
        if(l[j]<0){
            l[j]=i;
            x[j]=(rightward[cell]==bend);
            if(x[j])nx++;else ny++;
        }else{need(r[j]<0);r[j]=i;}
    }
    // Columns for the opposite bend, rows for the same bend as the middle.
    // The link column is appended last. No Q endpoint is used to form it.
    Bits basis[K],u;
    auto add=[&](Bits v){
        for(int a=k-1;a>=0;--a)if(v[a]){
            if(basis[a][a])v^=basis[a];
            else{basis[a]=v;return 1;}
        }
        return 0;
    };
    int rank=0;
    for(int j=0;j<k;j++){
        need(l[j]>=0);
        if(r[j]<0){need(x[j]);nlinks++;u.set(j);continue;}
        Bits col;
        for(int i=0;i<k;i++)if(i!=j){
            bool z=(l[j]<l[i]&&l[i]<r[j])!=(l[j]<r[i]&&r[i]<r[j]);
            if(z){
                need(x[j]!=x[i]);
                if(!x[j])col.set(i);
            }
        }
        if(!x[j])rank+=add(col);
    }
    int delta=add(u);
    int predicted=k-2*rank-delta;
    bool ready=(nx==ny && rank==nx);
    need(predicted==p && delta==away && ready==(!p&&!away) && expectedLinks==nlinks);
    // Independent structural check after the calculation on P.
    int last=n,num=0;
    for(int i=0;i<m;i++)if(tog[Q[i]/4]==t){
        int j=which[Q[i]/4];need(r[j]<0 && l[j]<last);
        last=l[j];num++;
    }
    need(num==nlinks);
    auto &d=tests42[{nx,ny,nlinks,rank,delta}];
    ++d.total;d.ready+=ready;d.keep+=ready&&keep;
}
void emit42(){
    for(const auto &[key,d]:tests42){
        auto [x,y,e,r,h]=key;
        printf("B %d %d %d %d %d %llu %llu %llu\n",x,y,e,r,h,d.total,d.ready,d.keep);
    }
}
