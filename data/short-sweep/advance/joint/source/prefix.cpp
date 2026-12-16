// Re-evaluate every prefix of the final partial piece. A given site has
// only one departure axis. A new read can change contributions on its own
// line only, including changes to light/heavy status and initial tolerance.
#define main older_main
#include "independent.cpp"
#undef main
#include <tuple>

constexpr Clock start=9340743729ULL,inner=9346821696ULL,closing=9346843321ULL;
struct Gains{int v=0,h=0,tail=0;};
Gains gain(Audit& a,int k,int tolerance){
    auto& l=a.lines[k]; int d=tolerance; Gains g;
    for(size_t i=0,e;i<l.hits.size();i=e){
        int j=l.hits[i].lap,o=0,p=0,q=0,h=0;
        for(e=i;e<l.hits.size()&&l.hits[e].lap==j;++e){
            auto t=l.hits[e];
            if(t.cell<0)++q;
            else{++p;if(t.opened<t.contact){++o;h+=a.last[t.cell].reads>32;}}
        }
        if(!d&&o>q){g.v+=o-q;g.h+=std::max(0,h-q);if(j==a.r)g.tail+=o-q;}
        d=std::max(0,d+q-p);
    }
    return g;
}

int main(){
    std::ifstream fp("work/turns.bin",std::ios::binary);
    std::vector<unsigned char> tape((std::istreambuf_iterator<char>(fp)),{});
    require(tape.size()==closing-start);
    int x=297,y=-542,h=tape[0]==0?1:3;
    // Use the independently recovered pose of the first interior departure.
    std::cin>>h;
    require(h>=0&&h<4);
    Audit a(x,y,h,start);
    int s=0,v=0,H0=0,terminal=0,gross=0,promotions=0;
    std::vector<Gains> values(2*W);
    std::ofstream out("output/terminal.csv");
    out<<"clock,V,H,sites32,last_gain,new_light,promotions,penalty,weak_slack,joint_slack\n";
    for(Clock t=start;t<closing;++t){
        int d=tape[t-start],cell=(H+a.y)*W+H+a.x,k=d%2?H+a.x:W+H+a.y;
        if(a.last[cell].reads==0){++s;if(t>=inner)++gross;}
        if(a.last[cell].reads==32){--s;if(t>=inner)++promotions;}
        a.read(d);
        if(t+1<inner)continue;
        static int penalty=0;
        auto update=[&](int line){
            auto old=values[line];
            auto priorTol=a.lines[line].sites/8;
            auto fresh=gain(a,line,priorTol);
            v+=fresh.v-old.v;H0+=fresh.h-old.h;terminal+=fresh.tail-old.tail;
            values[line]=fresh;
        };
        if(t+1==inner){
            require(a.x==0&&a.y==0&&a.h==0&&a.r==33432);
            for(int line:a.active)update(line);
            require(v==677 && H0==287 && s==207577 && terminal==0);
        }else{
            if(!a.last[cell].reads)std::abort();
            update(k);
            penalty=677+terminal-v;
            require(penalty>=0);
        }
        require(s==207577+gross-promotions);
        out<<a.time<<","<<v<<","<<H0<<","<<s<<","<<terminal<<","<<gross<<","<<promotions<<","<<penalty<<","
           <<11LL*s-5LL*v*v<<","<<132LL*s-35LL*(3LL*(v-H0)*(v-H0)+4LL*H0*H0)<<"\n";
    }
    require(v==681&&H0==287&&s==211935);
    Clock t;
    while(std::cin>>t){
        require(t>start&&t<closing);
        a.report(1434966);
        a.x=x;a.y=y;a.h=h;a.time=start;
        for(Clock j=start;j<t;++j)a.read(tape[j-start]);
    }
    a.report(1434966);
    return 0;
}
