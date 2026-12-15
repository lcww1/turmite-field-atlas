// Adapted from the paired growth study at Field Atlas 1506f68, code/long.cpp.
// Fixed at ten billion, labels 10 through 14 encoded in hex, and records the penultimate departure.
// Same event format as screen.cpp. At every even landing save visit counters,
// then audit all initial colours and intervening write counts on the next route.
#include <fstream>
#include <cstdlib>
#include <vector>
#include <cstdint>
#include <string>
#include <algorithm>
#include <stdexcept>
using namespace std;
using Tick=uint64_t;
constexpr int N=2048,O=N/2, volume=N*N;
constexpr Tick stop=10000000000ULL;
struct Cell {Tick count=0;unsigned char value=0;};
struct Study {
    string w;
    vector<Cell> cells,even;
    vector<unsigned> seen;
    ofstream events,checks,audit;
    int x0=O,x1=O,y0=O,y1=O,side=1,visited=1;
    int moves[4]={N,1,-N,-1}, prior=-1, recent[2]={};
    unsigned char next[256]{};
    Study(string word,string dir):w(word),cells(volume),even(volume),seen(volume),
       events(dir+"/"+w+".events"),checks(dir+"/"+w+".checks"),audit(dir+"/"+w+".ledger"){
        if(!audit||!events||!checks)throw runtime_error("output");
        for(int c=0;c<int(w.size());c++)next[c]=16|(c+1)%w.size()|(w[(c+1)%w.size()]=='L'?128:0);
        for(auto &v:cells)v.value=128;
        cells[O*N+O].value=144;
    }
    void measure(Tick t,int p,int h){
        if(p%N==0||p%N==N-1||p<N||p>=volume-N)throw runtime_error("allocation");
        visited++;int x=p%N,y=p/N;
        x0=min(x0,x);x1=max(x1,x);y0=min(y0,y);y1=max(y1,y);
        int s=max(x1-x0,y1-y0)+1;
        if(s==side)return;
        side=s;
        if(s>1024 && w=="LRRRLRRRRRRRRRR") throw runtime_error("unexpected");
        events<<s<<','<<t<<','<<x-O<<','<<y-O<<','<<h<<','<<x0-O<<','<<x1-O<<','<<y0-O<<','<<y1-O<<','<<visited<<',';
        if(s%2==0){
            prior=p;
            for(int y=y0;y<=y1;y++)
                copy_n(cells.begin()+N*y+x0,x1-x0+1,even.begin()+N*y+x0);
        }else if(s>=21){
            int unique=0,changed=0,touched=0;Tick writes=0;
            string trace;vector<pair<int,unsigned char>> undo;
            int west=x0,east=x1,south=y0,north=y1;
            bool closed=false;
            for(int i=0;i<int(min<Tick>(8*s+64,stop-t));i++){
                if(p%N==0||p%N==N-1||p<N||p>=volume-N)throw runtime_error("trial guard");
                auto &v=cells[p];unsigned char c=v.value&15;
                if(!closed&&seen[p]!=unsigned(s)){
                    unique++;seen[p]=s;
                    auto missed=v.count-even[p].count;
                    touched+=missed>0;writes+=missed;
                    changed+=c!=(even[p].value&15);
                    if((even[p].value%16+missed)%w.size()!=c)throw runtime_error("visits");
                }
                trace+="0123456789ABCDEF"[c];undo.emplace_back(p,v.value);
                v.value=next[c];h=(h+(w[c]=='R'?1:3))&3;p+=moves[h];
                west=min(west,p%N);east=max(east,p%N);south=min(south,p/N);north=max(north,p/N);
                if(!closed&&max(east-west,north-south)+1>s){
                    closed=true;
                    audit<<s<<','<<unique<<','<<changed<<','<<touched<<','<<writes<<','<<(seen[prior]==unsigned(s))<<','<<(seen[recent[t&1]]==unsigned(s))<<'\n';
                }
            }
            for(auto it=undo.rbegin();it!=undo.rend();++it)cells[it->first].value=it->second;
            events<<trace<<','<<recent[t&1]%N-O<<','<<recent[t&1]/N-O;
        }
        events<<"\n";
        if(s==1024 && w=="LRRRLRRRRRRRRRR"){
           events.close();audit.close();checks.close();
           if(!audit||!checks||!events)throw runtime_error("write");
           std::exit(0);
        }
    }
    void run(){
        int p=O*N+O,f=0;Tick t=0;
        for(Tick end:{1000000ULL,10000000ULL,100000000ULL,1000000000ULL,stop}){
            for(;t<end;t+=4){
                #define STEP(k,d) {auto &v=cells[p];unsigned u=v.value; \
                    if(__builtin_expect((u&16)==0,0))measure(t+k,p,((t+k)&3)^(2*(f>>7))); \
                    recent[k%2]=p;v.count++;v.value=next[u&15];f^=u;p+=(d)*(1-2*(f>>7));}
                STEP(0,1)
                STEP(1,-N)
                STEP(2,-1)
                STEP(3,N)
                #undef STEP
            }
            int h=2*(f>>7);
            if(!(cells[p].value&16)){measure(t,p,h);cells[p].value|=16;}
            checks<<t<<','<<side<<','<<p%N-O<<','<<p/N-O<<','<<h<<','<<visited<<','<<x1-x0+1<<','<<y1-y0+1<<'\n';
            checks.flush();audit.flush();events.flush();
        }
        if(!audit||!events||!checks)throw runtime_error("write");
    }
};
int main(int argc,char**argv){if(argc!=3||string(argv[1]).size()>15||argv[1][0]!='L')return 1;Study(argv[1],argv[2]).run();}
