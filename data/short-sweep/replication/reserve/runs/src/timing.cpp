#define main depth_main
#include "depth.cpp"
#undef main
#include "parallel.hpp"
#include <chrono>
#include <memory>
template<int N> void test(int argc,char** argv){
    G* g[N];string history[N];vector<unique_ptr<G>> own;
    for(int i=0;i<N;i++){
      string w=argv[i+2];own.emplace_back(make_unique<G>(w));g[i]=own.back().get();
      if(argc==N+2)snapshot(*g[i],w,string(argv[1])+"/"+w+".zstblocks",history[i],true);
    }
    I cnt=100000000;
    auto start=chrono::steady_clock::now();
    I k=advance_group<N>(g,cnt);
    cout<<N<<" "<<k<<" "<<(k*N/1e6)/chrono::duration<double>(chrono::steady_clock::now()-start).count()<<"M/s"<<endl;
    for(auto a:g)a->print(cout);
}
int main(int argc,char**argv){test<1>(argc,argv);test<2>(argc,argv);test<3>(argc,argv);test<4>(argc,argv);}
