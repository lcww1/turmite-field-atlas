// Reconstruct every contributing line at the failed full gap, with both the
// original deficit recursion and a fresh per-line computation of outward clips.
#define main earlier_main
#include "horizon.cpp"
#undef main
int main(){
    Run r;
    auto &w=r.w;
    std::string name;
    int x0,y0,width;
    std::cin>>name>>w.time>>w.area>>x0>>y0>>w.heading>>w.laps>>width;
    check(name=="LLRR"&&width==Walker::width&&std::cin.get()=='\n',"header");
    w.cell=Walker::origin+width*y0+x0;
    std::cin.read((char*)w.board.data(),w.board.size());
    check(std::cin&&std::cin.get()==EOF,"length");
    check(w.time==157152880611ULL&&!w.board[w.cell]&&w.area==7472365,"state");
    w.step();
    r.begin=w.time;
    auto base=w.laps;
    while(w.board[w.cell]&&w.time<=157373261512ULL)r.step(w.laps-base);
    check(w.time==157373261512ULL&&!w.board[w.cell],"closing");
    std::ofstream stream("output/events.csv");
    stream<<"axis,line,lap,prev,deficit,out,in,older,heavy_older,gain,U,V,H\n";
    std::ofstream lines("output/lines.csv");
    lines<<"axis,line,sites,radius,clips,peak,J1,boundary,below,U,V,H\n";
    int active=0;
    for(int k:r.keys){
        if(k==W+H-1)continue;
        char axis=k<W?'x':'y';int which=k%W-H;
        auto& l=r.lines[k];int tol=l.sites/8;
        int d=tol,f=0,peak=0,rank=0,clip=0,paired=0,below=0,U=0,V=0,heavy=0;
        for(size_t i=0,e;i<l.hits.size();i=e){
            int lap=l.hits[i].lap,t=l.hits[i].prev;
            int p=0,q=0,o=0,h=0,last=0,one=f;
            for(e=i;e<l.hits.size()&&l.hits[e].lap==lap;e++){
                auto z=l.hits[e];
                int sign=z.cell>0?1:-1;
                if(sign>0){
                    ++p;one+=(last>=0);
                    if(z.from<r.pieces[t].start){++o;h+=!r.light(z.cell);}
                }else ++q;
                last=sign;
                f+=sign;peak=std::max(peak,f);
                rank+=sign;
                if(rank>tol){++clip;rank=tol;}
                if(rank< -tol)rank=-tol;
            }
            paired=std::max(paired,one);
            int g=std::max(0,p-q-d);
            if(g){
                int v=d?0:std::max(0,o-q);
                int z=d?0:std::max(0,h-q);
                int u=d?0:g-v;
                if(d)below+=g;
                U+=u;V+=v;heavy+=z;
                stream<<axis<<","<<which<<","<<lap<<","<<t<<","<<d<<","<<p<<","<<q<<","<<o<<","<<h<<","<<g<<","<<u<<","<<v<<","<<z<<"\n";
            }
            d=std::max(0,d+q-p);
        }
        peak=std::max(0,peak-tol);
        paired=std::max(0,paired-tol);
        int boundary=below+U+V;
        check(boundary<=peak&&peak<=clip&&peak<=paired,"records");
        active+=clip>0;
        lines<<axis<<","<<which<<","<<l.sites<<","<<tol<<","<<clip<<","<<peak<<","<<paired<<","<<boundary<<","<<below<<","<<U<<","<<V<<","<<heavy<<"\n";
    }
    std::cerr<<"active "<<active<<" returns "<<w.laps-base<<" sites "<<r.touched.size()<<std::endl;
    r.measure(w.area);
    return 0;
}
