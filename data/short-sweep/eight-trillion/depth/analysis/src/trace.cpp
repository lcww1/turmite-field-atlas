#define main depth_main
#include "depth.cpp"
#undef main
int main(int argc,char** v){
    require(argc==4,"trace WORD CHECKPOINT COUNT");
    string w=v[1],hist;
    G g(w);snapshot(g,w,v[2],hist,true);
    for(int i=0;i<=stoi(v[3]);i++){
        cout<<g.t<<" "<<g.x<<" "<<g.y<<" "<<g.d<<" "<<int((g.at(g.x,g.y)>>1)%w.size())<<"\n";
        g.run(g.t+1);
    }
}
