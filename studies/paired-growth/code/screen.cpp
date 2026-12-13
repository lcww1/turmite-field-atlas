// C++17, physical blank runs. Each first-hit record includes the landing itself.
// Byte bits 0..3 colour, 4 new, 5 guard, 7 left. Time counts completed moves.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using Clock = uint64_t;
constexpr int N=4096, centre=N/2, unseen=16, guard=32, leftBit=128;
constexpr Clock stop=10000000000ULL;
struct Walk {
    vector<uint8_t> board;
    uint8_t next[256]{};
    string rule;
    int west=centre, east=centre, south=centre, north=centre, side=1;
    uint64_t sites=1;
    ofstream events,checks;
    int heading(Clock t,int sign) const { return (int(t&3)+2*(sign>>7))&3; }
    Walk(string word,string dir): board(N*N),rule(word),events(dir+"/"+word+".events"),checks(dir+"/"+word+".checks"){
        if(!events||!checks||rule.size()>10||rule.empty())throw runtime_error("arguments");
        auto encode=[&](int c){return c|(rule[c]=='L'?leftBit:0);};
        fill(board.begin(),board.end(),unseen|encode(0));
        for(int k=0;k<N;k++)board[k]=board[N*N-k-1]=board[k*N]=board[(k+1)*N-1]=guard;
        board[centre*N+centre]=encode(0);
        for(int c=0;c<256;c++)next[c]=encode(((c&15)+1)%rule.size());
    }
    __attribute__((noinline)) void fresh(Clock t,int p,int sign){
        if(board[p]&guard)throw runtime_error("guard "+rule);
        ++sites; int x=p%N,y=p/N;
        west=min(west,x);east=max(east,x);south=min(south,y);north=max(north,y);
        int newSide=max(east-west,north-south)+1;
        if(newSide==side)return;
        side=newSide;
        events<<side<<','<<t<<','<<x-centre<<','<<y-centre<<','<<heading(t,sign)<<','
              <<west-centre<<','<<east-centre<<','<<south-centre<<','<<north-centre<<','<<sites<<',';
        if(side>=21 && side%2==1){
            // Sample the initial field on the exact positions used by a bounded trial.
            // Record the pre-read sequence. Restore all touched bytes before resuming.
            const int move[4]={N,1,-N,-1};
            vector<pair<int,uint8_t>> old;int h=heading(t,sign);
            int count=int(min<Clock>(8*side+64,stop-t));
            string trial;trial.reserve(count);old.reserve(count);
            for(int i=0;i<count;i++){
                auto v=board[p];
                if(v&guard)throw runtime_error("trial guard");
                trial+=char('0'+(v&15));old.emplace_back(p,v);
                board[p]=next[v];h=(h+(rule[v&15]=='R'?1:3))&3;p+=move[h];
            }
            for(auto it=old.rbegin();it!=old.rend();++it)board[it->first]=it->second;
            events<<trial;
        }
        events<<"\n";
    }
    void run(){
        int pos=centre*N+centre,f=0;
        Clock t=0;
        for(Clock horizon:{1048576ULL,10000000ULL,100000000ULL,1000000000ULL,stop}){
            for(;t<horizon;t+=4){
                #define STEP(k,d) {unsigned v=board[pos]; \
                if(__builtin_expect((v&48)!=0,0))fresh(t+k,pos,f); \
                f^=v;board[pos]=next[v];pos+=(d)*(1-2*(f>>7));}
                STEP(0,1)
                STEP(1,-N)
                STEP(2,-1)
                STEP(3,N)
                #undef STEP
            }
            if(board[pos]&48){fresh(t,pos,f);board[pos]&=~unseen;}
            checks<<t<<','<<side<<','<<pos%N-centre<<','<<pos/N-centre<<','<<heading(t,f)<<','<<sites<<','<<east-west+1<<','<<north-south+1<<'\n';
            checks.flush();events.flush();
        }
        if(!checks||!events)throw runtime_error("output");
    }
};
int main(int argc,char**argv){if(argc!=3)return 2;Walk(argv[1],argv[2]).run();}
