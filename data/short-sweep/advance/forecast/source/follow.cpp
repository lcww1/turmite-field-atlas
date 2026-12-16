// Continue each eligible phase by replaying from blank, including the 75M
// sample needed to compute both slopes at 300M. Recheck the full original join.
#define main earlier_main
#include "depth.cpp"
#undef main
#include "parallel.hpp"
#include <memory>
#include <map>
#include <set>
const I T=100000000;

vector<I> schedule(){
    set<I> ticks={1000000,10000000,16*T};
    for(int k=-16;k<=0;k++)ticks.insert(llround(T*exp2(k/8.0)));
    for(int j=1;j<=15;j++){
        for(int k:{0,1,2,3,4,8,16})
            ticks.insert(llround(j*T*exp2(-k/8.0)));
    }
    return vector<I>(ticks.begin(),ticks.end());
}

struct Trial{
    string w,root;
    G g;
    bool done=false;
    map<I,I> areas;
    ostringstream log;
    Trial(string word,string stage):w(word),root("work/"+stage+"/"+word),g(word){
        require(w.size()==17 && w.find_first_not_of("LR")==string::npos,"literal");
    }
    bool limit(){return max(abs(g.x),abs(g.y))>=31744||g.n>=2000000000;}
    void join(){
        G v(w);
        string history;
        snapshot(v,w,"work/baseline/"+w+"."+to_string(T)+".snap",history,true);
        ostringstream s,t;
        g.print(s);v.print(t);
        require(s.str()==t.str()&&g.t==T&&v.n==g.n,"baseline state");
        for(int y=g.b;y<=g.u;y++)
            require(equal(&g.at(g.l,y),&g.at(g.r,y)+1,&v.at(g.l,y)),"baseline colour grid");
    }
    void observe(bool forced){
        I t=g.t,a=g.area();
        if(t==T)join();
        bool guard=forced||limit()||a>=50000000;
        require(!guard||t>T,"baseline guard");
        bool grade=(t==2*T||t==4*T||t==8*T||t==16*T);
        string proof=(guard||(t>T&&t%T==0))?screen(g,17):"";
        string state="sample";
        double moment=-1;
        if(!proof.empty())state="highway";
        else if(guard)state="censor";
        else if(grade){
            double beta=log2(double(a)/areas.at(t/2));
            double fill=double(a)/(I(g.r-g.l+1)*(g.u-g.b+1));
            if(beta<.58||beta>.76||fill<.45)state="other";
            else if(fill>=.90&&(moment=shape(g))<2){
                state="boundary";
                string empty;
                snapshot(g,w,root+"."+to_string(t)+".snap",empty,false);
            }else state="compact";
        }
        require(areas.empty()||t>areas.rbegin()->first,"time order");
        areas[t]=a;
        if(guard&&proof.empty()){
            string empty;
            snapshot(g,w,root+"."+to_string(t)+".snap",empty,false);
        }
        log<<state<<" "<<setprecision(16)<<moment<<" "<<(proof.empty()?"0 0 0":proof)<<" ";
        g.print(log);
        if(guard||!proof.empty()||t==16*T){
            done=true;
            commit(root+".log",log.str());
        }
    }
};

int main(int argc,char**argv)try{
    require(argc>=3&&argc<=6,"follow STAGE WORD ...");
    string stage=argv[1];
    require(stage=="train"||stage=="test"||stage=="pilot","stage");
    vector<unique_ptr<Trial>> all;
    for(int j=2;j<argc;j++) all.emplace_back(new Trial(argv[j],stage));
    for(I goal:schedule()){
        for(;;){
            all.erase(remove_if(all.begin(),all.end(),[](auto& x){return x->done;}),all.end());
            if(all.empty())return 0;
            G* p[4];int n=0;
            for(auto &x:all){
                p[n++]=&x->g;
                require(p[0]->t==x->g.t,"common tick");
            }
            I need=goal-p[0]->t;
            I got=n==4?advance_group<4>(p,need):n==3?advance_group<3>(p,need):n==2?advance_group<2>(p,need):advance_group<1>(p,need);
            if(got==need){for(auto&x:all)x->observe(false);break;}
            int stopped=0;
            for(auto &x:all)if(x->limit()){x->observe(true);++stopped;}
            require(stopped,"guard");
        }
    }
    return 0;
}catch(exception&e){cerr<<e.what()<<endl;return 1;}
