#define main depth_main
#include "depth.cpp"
#undef main
#include "parallel.hpp"
#include <chrono>
#include <memory>
#include <set>
constexpr I TR=2000000000000LL;
struct Walk{
    string w,base,snap,hist;
    G g;
    I limit,at,nextcheck,save_at;
    vector<I> clocks;
    int index=0;
    bool done=false;
    Walk(string word,string inputs,string live,string old,I goal):w(word),base(live+"/"+word),snap(base+".zstblocks"),g(w),limit(goal){
        require(!w.empty()&&w.size()<=8&&w.find_first_not_of("LR")==string::npos,"rule");
        bool fresh=!filesystem::exists(snap);
        snapshot(g,w,fresh?old+"/"+w+".zstblocks":snap,hist,true);
        require(g.t>=TR&&(!fresh||g.t==TR)&&g.t<=goal,"restart clock");
        ifstream in(inputs+"/"+w);istringstream h(hist);
        string rec,match,last,joined;int prev=0;
        while(getline(in,rec)){
            I t=stoll(rec);if(t>4*TR)break;
            if(t<=g.t){
                require(bool(getline(h,match))&&stoll(match)==t&&(t>TR||match==rec),"history");
                last=match;
                if(t<=TR)++prev;
                joined+=match+"\n";
            }else clocks.push_back(t);
        }
        require(prev==83&&joined==hist,"historical schedule");
        ostringstream verify;g.print(verify);
        if(stoll(last)==g.t)require(last+"\n"==verify.str(),"last sample");
        if(fresh){
            ifstream control(string("runs/join.txt"));
            string row,tag;bool ok=false;
            while(getline(control,row)){
                istringstream ss(row);ss>>tag;if(tag!=w)continue;
                I n;int x,y,d;ss>>n>>x>>y>>d;
                require(n==g.area(),"input area");
                g.run(g.t+250000);
                string rest;getline(ss,rest);ostringstream state;g.print(state);
                require(rest==" "+state.str().substr(0,state.str().size()-1),"overlap post-state");ok=true;break;
            }
            require(ok,"missing join");
        }
        at=g.t;nextcheck=g.t;save_at=limit;
        require(limit<=4*TR && g.t<=limit && (clocks.empty()?g.t==4*TR:clocks.back()==4*TR),"end clock");
    }
    bool due(){return index<int(clocks.size())&&g.t==clocks[index];}
    void report(string state,string note=""){
        ostringstream os;os<<state<<" ";g.print(os);os<<note<<"\n";commit(base+".progress",os.str());
        if(done)commit(base+".done",os.str());
    }
    void flush(){
        snapshot(g,w,snap,hist,false);commit(base+".samples",hist);
        save_at=limit;
    }
    void close(string state,string message){
        done=true;flush();report(state,message);
    }
    I update(){
        if(due()){
            ostringstream os;g.print(os);hist+=os.str();++index;
            commit(base+".samples",hist);
        }
        bool near=max(abs(g.x),abs(g.y))>=G::H-1024;
        if(g.t>=nextcheck||near||g.t==limit||g.area()>=2000000000LL){
            string cert=screen(g,int(w.size()));
            if(!cert.empty()){close("verified_highway",cert);return 0;}
            if(near){close("grid_guard","");return 0;}
            if(g.area()>=2000000000LL){close("cell_guard","");return 0;}
            nextcheck=g.t+2000000000LL;
        }
        if(g.t==limit){
            if(limit!=2*TR && limit!=4*TR){close("stage","");return 0;}
            ostringstream os;os<<setprecision(12)<<shape(g);
            close(limit==2*TR?"halfway":"complete",os.str());return 0;
        }
        if(g.t>=save_at)flush();
        if(g.t>=at){report("running");at=g.t+2000000000LL;}
        I wait=min({clocks.at(index),at,save_at,nextcheck})-g.t;
        require(wait>0,"progress");return wait;
    }
};
int main(int argc,char**argv)try{
    require(argc>=6&&argc<=9,"batch ANCHORS LIVE INPUT_SNAPSHOTS STOP WORD ... (up to 4)");
    vector<unique_ptr<Walk>> group;
    set<string> seen;
    for(int i=5;i<argc;i++){
        require(seen.insert(argv[i]).second,"duplicate");
        group.emplace_back(make_unique<Walk>(argv[i],argv[1],argv[2],argv[3],stoll(argv[4])));
    }
    while(true){
        I n=2000000000LL;
        G* active[4];int count=0;
        for(auto& a:group)if(a&&!a->done){
            I k=a->update();if(a->done){a.reset();continue;}
            n=min(n,k);active[count++]=&a->g;
        }
        if(!count)break;
        I got=count==4?advance_group<4>(active,n):count==3?advance_group<3>(active,n):
            count==2?advance_group<2>(active,n):advance_group<1>(active,n);
        require(got>0,"unhandled guard");
    }
    return 0;
}catch(exception& e){cerr<<e.what()<<"\n";return 1;}
