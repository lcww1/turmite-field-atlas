#define main depth_main
#include "depth.cpp"
#undef main
#include "parallel.hpp"
#include <memory>
#include <map>
template<int N> void check(const vector<string>& words, I count, string prev, string tmp) {
    G* g[N]; vector<unique_ptr<G>> items;
    for(int j=0;j<N;j++){
        items.emplace_back(make_unique<G>(words[j]));
        g[j]=items.back().get();
        string hist; auto a=g[j];
        if(!prev.empty())snapshot(*a,words[j],prev+"/"+words[j]+".zstblocks",hist,true);
    }
    I t0=g[0]->t;
    for(I span:{1LL,2LL,30LL,256LL,1121LL,count-1410})require(advance_group<N>(g,span)==span,"guard");
    for(int j=0;j<N;j++){
        string w=words[j],hist;
        G ref(w);
        if(!prev.empty())snapshot(ref,w,prev+"/"+w+".zstblocks",hist,true);
        // Reference uses letter reads and modulo arithmetic, never the fast update tables.
        for(I i=0;i<count;i++){
            Cell &v=ref.at(ref.x,ref.y);
            if(!v)ref.n++;
            int z=(v>>1)%w.size();
            ref.d=(ref.d+(w[z]=='R'?1:-1)+4)%4;
            v=ref.encode[1+z];
            ref.x+=ref.d==1?1:ref.d==3?-1:0;
            ref.y+=ref.d==0?1:ref.d==2?-1:0;
            ref.l=min(ref.l,ref.x);ref.r=max(ref.r,ref.x);
            ref.u=max(ref.u,ref.y);ref.b=min(ref.b,ref.y);ref.t++;
        }
        auto cmp=[&](G& other){
            ostringstream a,b;ref.print(a);other.print(b);
            require(a.str()==b.str()&&ref.n==other.n,"counter mismatch");
            for(int y=ref.b;y<=ref.u;y++)require(!memcmp(&ref.at(ref.l,y),&other.at(other.l,y),ref.r-ref.l+1),"byte mismatch");
        };
        cmp(*g[j]);
        if(!tmp.empty()){
            string save=tmp+"/cross.tmp",h;
            snapshot(*g[j],w,save,hist,false);
            G copy(w);snapshot(copy,w,save,h,true);cmp(copy);
            require(h==hist&&remove(save.c_str())==0,"checkpoint");
        }
        cout<<w<<" "<<t0<<" "<<count<<" OK\n";
    }
}
int main(int argc,char**argv){
    if(argc==3){check<2>({"LLRLR","LRLRLL"},5000000,argv[1],argv[2]);return 0;}
    for(int m=1;m<=8;++m)for(int i=0;i<(1<<(m-1));++i){
        string w="L";
        for(int p=1;p<m;++p)w+=(i>>(p-1))&1?"R":"L";
        check<1>({w},47011,"","");
    }
    for(int m:{2562,1129281,5039217}){
        check<2>({"LRLLL","LRLLRLRR"},m,"","");
        check<3>({"LLRLR","LRLLL","LRLLRLRR"},m,"","");
        check<4>({"LLRLR","LRLLRLRR","LRRRLR","LLRLRLLR"},m,"","");
    }
    G boundary("LRLRLRLR"); G* single=&boundary;
    I stopped=advance_group<1>(&single,5039217); require(stopped<5039217&&max(abs(boundary.x),abs(boundary.y))>=G::H-1024,"guard check");
    cout<<"guard "<<boundary.t<<" moves OK\n";
    G classical("LR");classical.run(15000);
    cout<<"LR screen "<<screen(classical,2)<<"\n";
    require(screen(classical,2)=="104 2 -2","LR");
}
