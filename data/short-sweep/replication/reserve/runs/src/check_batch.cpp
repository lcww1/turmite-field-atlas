#define main depth_main
#include "depth.cpp"
#undef main
#include "parallel.hpp"
#include <chrono>
#include <memory>
template<int N>void test(const vector<string>& words,I count){
    G* g[N];vector<unique_ptr<G>> owned;
    for(int j=0;j<N;j++){owned.emplace_back(make_unique<G>(words[j]));g[j]=owned.back().get();}
    auto start=chrono::steady_clock::now();
    I actual=advance_group<N>(g,count);
    cout<<N<<" "<<actual<<" "<<(actual*N/1e6)/chrono::duration<double>(chrono::steady_clock::now()-start).count()<<" M/s"<<endl;
    for(int j=0;j<N;j++){
        G ref(words[j]);ref.run(actual);
        ostringstream s,t;g[j]->print(s);ref.print(t);
        require(s.str()==t.str()&&ref.n==g[j]->n,"support");
        for(int y=ref.b;y<=ref.u;y++)require(memcmp(&ref.at(ref.l,y),&g[j]->at(ref.l,y),ref.r-ref.l+1)==0,"colours");
    }
}
int main(){
    vector<string> words={"LLRLR","LRLLR","LRLRR","LRLLLLR"};
    test<1>(words,513);test<2>(words,1234567);test<3>(words,7000001);test<4>(words,200000000);
    test<4>({"LR","LLRLR","LRLRL","LRRRLRR"},8000000);
    cout<<"All comparisons passed\n";
}
