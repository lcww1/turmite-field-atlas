// Counterfactual intervention, with an independent physical blank prefix.
// Adapted from two-trillion/entry/src/edit.cpp. Extra optional arguments
// add further sites (east north old new) to the initial intervention.
#include <set>
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using Clock=long long;
using Cell=uint8_t;
constexpr int B=15,N=1<<B,C=N/2;
constexpr int D[4]={N,1,-N,-1};
int east(int z){return (z&(N-1))-C;}
int north(int z){return (z>>B)-C;}
int address(int x,int y){return (y+C)*N+x+C;}
void ensure(bool v,const char*msg){if(!v)throw runtime_error(msg);}
int main(int argc,char**argv)try{
    ensure(argc>=13&&(argc-13)%4==0,"arguments");
    string w=argv[1],route=argv[2];
    Clock until=stoll(argv[3]);
    int x=stoi(argv[4]),y=stoi(argv[5]),h=stoi(argv[6]),read=stoi(argv[7]),edit=stoi(argv[8]);
    int length=stoi(argv[9]),phase=stoi(argv[10]),guard=stoi(argv[11]);
    Clock predicted=stoll(argv[12]);
    int m=w.size(),p=route.size();
    ensure(0<=edit&&edit<m&&read!=edit&&length>0&&until>=length&&guard>=0&&guard<6000,"range");
    unique_ptr<Cell,decltype(&free)> mem(static_cast<Cell*>(calloc(size_t(N)*N,1)),free);
    ensure(bool(mem),"allocation");
    auto* board=mem.get();
    int turn[256]={};Cell next[256]={};
    for(int i=0;i<m;++i){turn[i]=w[i]=='L'?3:1;next[i]=(i+1)%m;}
    int z=address(0,0),dir=0;
    // Protect the physical prefix against edge wrap without relying on any
    // predicted states. A batch cannot leave the stated initial box.
    Clock t=0;
    int offset=(phase+p-(length%p))%p;
    while(t<until-length){
        int margin=guard+1-max(abs(east(z)),abs(north(z)));
        int k=int(min({Clock(margin),until-length-t,Clock(512)}));
        ensure(k>0,"blank guard");t+=k;
        for(int i=0;i<k;i++){
            const Cell a=board[z];
            board[z]=next[a];dir=(dir+turn[a])&3;z+=D[dir];
        }
    }
    for(int j=0;j<length;j++){
        ensure(max(abs(east(z)),abs(north(z)))<=guard,"approach guard");
        Cell a=board[z];
        ensure(w[a]==route[(offset+j)%p],"approach turn");
        dir=(dir+turn[a])&3;board[z]=next[a];z+=D[dir];
    }
    ensure(east(z)==x&&north(z)==y&&dir==h&&board[z]==read,"approach pose");
    ensure(w[read]!=route[phase]&&w[edit]==route[phase],"change turn");

    // Record the original future read strip in the compact witness format.
    // The phase support and drift here are relative to the mismatching head.
    vector<int> footprint;
    int pos=z,heading=dir;
    for(int j=0;j<p;j++){
        footprint.push_back(pos);
        heading=(heading+(route[(phase+j)%p]=='L'?3:1))&3;
        pos+=D[heading];
    }
    int dx=east(pos)-x,dy=north(pos)-y;
    ensure(heading==dir&&abs(dx)==2&&abs(dy)==2,"route transport");
    map<pair<int,int>,int> first;
    for(int v:footprint){
        int u=east(v)-x,b=north(v)-y;
        int k=((dx>0?u:-u)>>1);
        auto [it,created]=first.emplace(make_pair(u-k*dx,b-k*dy),k);
        if(!created)it->second=min(k,it->second);
    }
    string colours;
    for(auto [base,k]:first){
        string s;
        for(;;k++){
            int X=x+base.first+dx*k,Y=y+base.second+dy*k;
            if((dx>0?X:-X)>guard)break;
            int c=max(abs(X),abs(Y))<=guard?board[address(X,Y)]:0;
            s.push_back("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"[c]);
        }
        while(!s.empty()&&s.back()=='0')s.pop_back();
        colours+=s+'.';
    }
    // Make the listed changes. Test a period at a time, first by direct
    // simulation, then by comparing initial and translated final fields.
    board[z]=edit;
    set<int> changed{z};
    for(int arg=13;arg<argc;arg+=4){
        int u=stoi(argv[arg]),v=stoi(argv[arg+1]);
        int old=stoi(argv[arg+2]),replacement=stoi(argv[arg+3]);
        ensure(max(abs(u),abs(v))<=guard&&0<=replacement&&replacement<m,"extra edit range");
        int site=address(u,v);
        ensure(changed.insert(site).second&&board[site]==old&&old!=replacement,"extra edit");
        board[site]=replacement;
    }
    int a=dx+dy*N;
    int left=-guard,right=guard,low=-guard,up=guard;
    for(int k=0;k<2*guard+p+4;k++){
        map<int,Cell> before;
        const int origin=z;
        ensure(dir==h,"copy heading");
        for(int j=0;j<p;j++){
            ensure(max(abs(east(z)),abs(north(z)))<C-8,"edited guard");
            ensure(z==footprint[j]+a*k,"position");
            Cell symbol=board[z];
            if(w[symbol]!=route[(phase+j)%p]){
                Clock at=Clock(k)*p+j+1;
                ensure(predicted==at,"first remaining difference");
                cout<<"break,"<<at<<','<<east(z)<<','<<north(z)<<','<<int(symbol)<<",0,0,"<<colours<<'\n';
                return 0;
            }
            before.emplace(z,symbol);
            left=min(left,east(z));right=max(right,east(z));
            low=min(low,north(z));up=max(up,north(z));
            board[z]=next[symbol];dir=(dir+turn[symbol])&3;z+=D[dir];
        }
        ensure(z==origin+a&&dir==h,"copy drift");
        bool aligned=true;
        Clock tests=0;
        for(const auto& saved:before){
            int v=saved.first;
            if(!aligned)break;
            while(east(v)>=left&&east(v)<=right&&north(v)>=low&&north(v)<=up){
                auto q=before.find(v);
                Cell old=q==before.end()?board[v]:q->second;
                ++tests;
                if(old!=board[v+a]){aligned=false;break;}
                v+=a;
            }
        }
        if(aligned){
            ensure(predicted==0,"unexpected closure");
            cout<<"permanent,0,,,,"<<k<<','<<tests<<','<<colours<<'\n';
            return 0;
        }
    }
    throw runtime_error("no certificate and no divergence");
}catch(const exception& e){cerr<<e.what()<<'\n';return 1;}
