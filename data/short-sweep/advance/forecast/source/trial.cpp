#define main prior_main
#include "depth.cpp"
#undef main
#include "parallel.hpp"
#include <memory>
const I T=100000000;
struct Trial {
    string w,root,hist;
    G g;
    bool base,done=false;
    vector<I> areas;
    ostringstream log;
    Trial(string word,string folder):w(word),root(folder),g(w),base(folder=="baseline"){
        require(w.size()==17&&w.find_first_not_of("LR")==string::npos,"trial word");
        if(!base){
            snapshot(g,w,"work/baseline/"+w+".100000000.snap",hist,true);
            require(g.t==T,"join clock");
            istringstream lines(hist);string line;
            while(getline(lines,line)){I t,n;istringstream s(line);s>>t>>n;areas.push_back(n);}
            require(areas.size()==19&&g.area()==areas.back(),"history");
        }
    }
    bool limit(){return max(abs(g.x),abs(g.y))>=31744||g.n>=2000000000;}
    void observe(int k,bool forced=false){
        string path="work/"+root+"/"+w+"."+to_string(g.t)+".snap";
        I a=g.area();areas.push_back(a);ostringstream s;g.print(s);hist+=s.str();
        bool guard=forced||limit()||a>=50000000;
        bool grade=!forced&&k>=0&&k%8==0;
        string p=(grade||guard||k<=-17)?screen(g,17):"";
        string state="sample";double c=-1;
        if(!p.empty())state="highway";
        else if(guard)state="censor";
        else if(grade){
            double beta=log2(double(a)/areas[areas.size()-9]);
            double fill=double(a)/(I(g.r-g.l+1)*(g.u-g.b+1));
            if(beta<0.58||beta>0.76||fill<0.45)state="other";
            else if(fill>=0.9&&(c=shape(g))<2)state="boundary";
            else state="compact";
        }
        if((base&&(state=="boundary"||state=="compact"))||
        (!base&&(state=="boundary"||guard||!p.empty())))snapshot(g,w,path,hist,false);
        log<<w<<" "<<k<<" "<<state<<" "<<setprecision(16)<<c<<" "<<(p.empty()?"0 0 0":p)<<" "<<s.str();
        if(guard||!p.empty()||k==(base?0:32)){
            done=true;
            commit("work/"+root+"/"+w+".log",log.str());
        }
    }
};
int main(int argc,char**argv)try{
    require(argc>=3&&argc<=6,"trial GROUP RULE ...");
    string folder=argv[1];bool base=folder=="baseline";
    require(base||folder=="train"||folder=="test","folder");
    vector<unique_ptr<Trial>>all;
    for(int i=2;i<argc;i++)all.emplace_back(new Trial(argv[i],folder));
    for(int k=base?-18:1;k<=(base?0:32);k++){
        I goal=k==-18?1000000:k==-17?10000000:llround(T*exp2(k/8.0));
        for(;;){
            all.erase(remove_if(all.begin(),all.end(),[](auto& a){return a->done;}),all.end());
            if(all.empty())return 0;
            G*ptr[4];int n=0;
            for(auto &a:all){ptr[n++]=&a->g;require(ptr[0]->t==a->g.t,"unaligned clocks");}
            I q=goal-ptr[0]->t,r=n==4?advance_group<4>(ptr,q):n==3?advance_group<3>(ptr,q):n==2?advance_group<2>(ptr,q):advance_group<1>(ptr,q);
            if(r==q){for(auto&a:all)a->observe(k);break;}
            int stopped=0;
            for(auto&a:all)if(a->limit()){a->observe(k,true);stopped++;}
            require(stopped>0,"guard");
        }
    }
    return 0;
}catch(exception&e){cerr<<e.what()<<endl;return 1;}

