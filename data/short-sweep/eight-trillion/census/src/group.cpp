// Build beside walk.cpp. Three independent planes are interleaved on one core.
// Compact starts can use a dense plane until a safety margin or period candidate,
// at which point they are transferred byte-for-byte to the tiled implementation.
#define main scalar
#include "walk.cpp"
#undef main
#include <fcntl.h>
#include <sys/file.h>
#include <unistd.h>
namespace parallel {
constexpr int B=14, S=1<<B, H=S>>1;
constexpr int jump[4]={S,1,-S,-1};
int X(int q){return (q&(S-1))-H;}
int Y(int q){return (q>>B)-H;}
int index(int x,int y){return (y+H)*S+x+H;}
struct Lane {
    Engine e;
    unique_ptr<C,decltype(&free)> raw;
    string rows;
    bool done=false;
    int offset=index(0,0);
    Lane(string w,string file):e(w,file,1800),raw((C*)calloc(S,S),free){
        check(bool(raw),"dense allocation");
    }
    bool edge(){return abs(X(offset))>=H-512||abs(Y(offset))>=H-512;}
    void transfer(){
        check(raw!=nullptr,"duplicate transfer");
        I mapped=0;
        for(int y=((e.bottom+H)/Plane::S)*Plane::S-H;y<=e.top;y+=Plane::S){
            for(int x=((e.west+H)/Plane::S)*Plane::S-H;x<=e.right;x+=Plane::S){
                C* ptr=e.tape.fetch(pos(x,y)&Plane::mask,true);
                for(int j=0;j<Plane::S;j++){
                    C* source=raw.get()+index(x,y+j);
                    memcpy(ptr+j*Plane::S,source,Plane::S);
                    for(int i=0;i<Plane::S;i++)mapped+=source[i]!=0;
                }
            }
        }
        check(mapped==e.distinct&&e.tape.read(e.p)==raw.get()[offset],"dense transfer");
        raw.reset();
    }
    bool candidate(){
        for(int i=1;i<Engine::window;++i){
            int j=e.pi[i-1];
            while(j&&e.h[i]!=e.h[j])j=e.pi[j-1];
            e.pi[i]=j+(e.h[i]==e.h[j]);
        }
        int k=Engine::window-e.pi.back();
        return k<=Engine::K&&e.d==e.h[Engine::window-k];
    }
    string row(){
        if(!raw)return e.row();
        ostringstream s;
        s<<e.t<<" "<<(e.distinct+!raw.get()[offset])<<" "<<e.right-e.west+1<<" "<<e.top-e.bottom+1
          <<" "<<east(e.p)<<" "<<north(e.p)<<" "<<e.d<<" "<<e.west<<" "<<e.right
          <<" "<<e.bottom<<" "<<e.top<<" 0 0 0";
        return s.str();
    }
    void stop(I final){
        string witness;
        if(raw&&candidate())transfer();
        if(!raw)witness=e.certify();
        if(!witness.empty()||e.t==final){
            string line=row()+"\n";
            rows+=line;
            atomic_write(e.base+".samples",rows);
            atomic_write(e.base+".done",string(witness.empty()?"complete ":"highway ")+line+witness+"\n");
            done=true;return;
        }
        bool sample=false;
        for(I k=1000000;k<final;k*=10)if(e.t==k)sample=true;
        if(sample){rows+=row()+"\n";atomic_write(e.base+".samples",rows);}
        if(sample||e.t%1000000000LL==0)atomic_write(e.base+".progress",row()+"\n");
    }
};
struct Fast {
    Lane *lane;
    int q,d; I n;
    C* grid;C* turn;C* inc;
    void setup(Lane* a){
        lane=a;q=a->offset;d=a->e.d;n=a->e.distinct;grid=a->raw.get();turn=a->e.rot;inc=a->e.inc;
    }
    bool edge(){return abs(X(q))>=H-512||abs(Y(q))>=H-512;}
    void mark(){
        auto& e=lane->e;e.west=min(e.west,X(q));e.right=max(e.right,X(q));
        e.bottom=min(e.bottom,Y(q));e.top=max(e.top,Y(q));
    }
    template<bool record> inline void step(int j){
        if constexpr(record)lane->e.h[j]=d;
        C z=grid[q];d=(d+turn[z])&3;grid[q]=inc[z];
        if(__builtin_expect(z==0,0)){++n;mark();}
        q+=jump[d];
    }
    void out(I t){
        mark();auto& e=lane->e;
        lane->offset=q;e.t+=t;e.distinct=n;e.d=d;e.p=pos(X(q),Y(q));
    }
};
template<int N,bool record> void advance(Lane** lanes,I count,int hist){
    Fast a[N];for(int i=0;i<N;i++)a[i].setup(lanes[i]);
    I done=0;
    while(done<count){
        bool halt=false;
        for(int i=0;i<N;i++)halt|=a[i].edge();
        if(halt)break;
        int k=int(min<I>(count-done,512));
        for(int j=0;j<k;j++){
            #pragma clang loop unroll(full)
            for(int i=0;i<N;i++)a[i].template step<record>(hist+int(done)+j);
        }
        done+=k;
    }
    for(int i=0;i<N;i++)a[i].out(done);
}
template<bool record> void segment(vector<unique_ptr<Lane>>& v,I goal,I origin){
    while(true){
        Lane* group[3];int n=0;
        for(auto& q:v)if(!q->done&&q->raw&&q->e.t<goal){
            if(q->edge())q->transfer();
            else group[n++]=q.get();
        }
        if(!n)break;
        I t=group[0]->e.t;
        for(int i=1;i<n;i++)check(group[i]->e.t==t,"divergent group clock");
        if(n==3)advance<3,record>(group,goal-t,t-origin);
        else if(n==2)advance<2,record>(group,goal-t,t-origin);
        else advance<1,record>(group,goal-t,t-origin);
    }
    for(auto& q:v)if(!q->done&&!q->raw&&q->e.t<goal){
        // A mid-window transfer is handled by continuing within the same sample.
        auto& e=q->e;
        if constexpr(record){
            int lead=e.t-origin;
            vector<C> saved(e.h.begin(),e.h.begin()+lead);
            e.advance<true>(goal-e.t);
            if(lead){
                memmove(e.h.data()+lead,e.h.data(),goal-origin-lead);
                copy(saved.begin(),saved.end(),e.h.begin());
            }
        }else e.advance<false>(goal-e.t);
    }
}
void run(vector<string> words,filesystem::path live,I final){
    vector<unique_ptr<Lane>> lanes;
    for(auto& w:words){
        auto prefix=(live/w).string();
        if(!filesystem::exists(prefix+".done"))lanes.push_back(make_unique<Lane>(w,prefix));
    }
    for(I t=0;t<final;){
        I stride=t<10000000?1000000:(t<100000000?10000000:100000000);
        I stop=min(final,t+stride);check(stop-t>=Engine::window,"short screen interval");
        segment<false>(lanes,stop-Engine::window,t);
        segment<true>(lanes,stop,stop-Engine::window);
        bool active=false;
        for(auto& q:lanes)if(!q->done){
            check(q->e.t==stop,"clock advancement");
            q->stop(final);active|=!q->done;
        }
        if(!active)break;
        t=stop;
    }
}
}
int main(int argc,char**argv)try{
    check(argc>=5,"group arguments");
    string w=argv[1],base=argv[2];
    auto live=filesystem::path(base).parent_path();
    const char* spec=getenv("GROUPS_FILE");
    ifstream in(spec?spec:"results/data/groups.txt");
    check(in.good(),"cannot read interleaving plan");
    vector<string> a(3);
    while(in>>a[0]>>a[1]>>a[2]){
        if(find(a.begin(),a.end(),w)==a.end())continue;
        auto fd=open((live/(a[0]+".lock")).c_str(),O_CREAT|O_RDWR,0600);
        check(fd>=0&&flock(fd,LOCK_EX)==0,"group lock");
        if(!filesystem::exists(base+".done")){
            check(argc==6&&stoll(argv[5])==100000000,"unexpected group observation");
            parallel::run(a,live,stoll(argv[3]));
        }
        close(fd);return 0;
    }
    return scalar(argc,argv);
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
