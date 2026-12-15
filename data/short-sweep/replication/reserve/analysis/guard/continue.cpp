// Sensitivity check only. Read a sealed cell-guard checkpoint from the reserve test.
#define main old_main
#include "depth.cpp"
#undef main
int main(int argc, char** argv) {
    require(argc==3,"supplement input output");
    const string w="LRLRLRRL";G g(w);string hist;
    snapshot(g,w,argv[1],hist,true);
    constexpr I end=8000000000000LL;
    require(g.area()>=2000000000LL && g.area()<=2000000256LL &&
            g.t>7800000000000LL && g.t<end,"unexpected guard");
    require(std::count(hist.begin(),hist.end(),'\n')==98,"schedule");
    while(g.t<end){
        I edge=G::H-1-max(abs(g.x),abs(g.y));
        require(edge>1024 && g.area()<2050000000LL,"supplementary guard");
        require(screen(g,8).empty(),"translation needs separate inspection");
        I next=min(g.t+2000000000LL,end);
        while(g.t<next){
            I room=G::H-1024-max(abs(g.x),abs(g.y));
            require(room>0 && g.area()<2050000000LL,"budget");
            const I step=min({next-g.t,2050000000LL-g.area(),room});
            g.run(g.t+step);
        }
        g.print(cout);cout.flush();
    }
    require(g.area()<2050000000LL && screen(g,8).empty(),"final guard");
    ostringstream s;g.print(s);hist+=s.str();
    snapshot(g,w,argv[2],hist,false);
}
