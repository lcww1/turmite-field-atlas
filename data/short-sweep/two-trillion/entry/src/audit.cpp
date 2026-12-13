// Independent forward verifier. Uses one contiguous byte per site, a rolling
// exact (up to 128 bits) turn window and an additive future-copy calculation.
// c++ -O3 -std=c++20 audit.cpp -o audit
// audit WORD TARGET_TURNS RAW_PREFIX DEST_PREFIX
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <tuple>
#include <utility>
#include <vector>
using namespace std;
using Time=long long;
using Byte=unsigned char;
using Window=__uint128_t;
using K=pair<int,int>;
constexpr int X[4]={0,1,0,-1},Y[4]={1,0,-1,0};

void insist(bool ok,const char* error){if(!ok)throw runtime_error(error);}
struct Evidence {
    Time t,area,length,move,last,path,pose,full;
    string stop;
    int x,y,h,l,r,b,u,tiles,threshold,fx,fy,fh,fc,expected,phase,mirror,p,a,d;
};
struct Event{int x,y,h,c;};
vector<Evidence> load(const string& name){
    ifstream in(name+".csv");
    string line;getline(in,line);
    vector<Evidence> rows;
    while(getline(in,line)){
        replace(line.begin(),line.end(),',',' ');
        istringstream inp(line);
        Evidence q;
        inp>>q.t>>q.stop>>q.area>>q.x>>q.y>>q.h>>q.l>>q.r>>q.b>>q.u>>q.tiles
           >>q.threshold>>q.length>>q.move>>q.last>>q.fx>>q.fy>>q.fh>>q.fc
           >>q.expected>>q.phase>>q.mirror>>q.p>>q.a>>q.d>>q.path>>q.pose>>q.full;
        insist(!inp.fail()&&(rows.empty()||rows.back().t<q.t),"data row");
        rows.push_back(q);
    }
    insist(!rows.empty(),"empty trial");
    return rows;
}
vector<Event> trace(const string& name,int p){
    ifstream in(name+".trace");
    vector<Event> v;string line;getline(in,line);
    while(getline(in,line)){
        replace(line.begin(),line.end(),',',' ');
        istringstream inp(line);int j;Event e;
        inp>>j>>e.x>>e.y>>e.h>>e.c;
        insist(!inp.fail()&&j==int(v.size()),"trace row");v.push_back(e);
    }
    insist(int(v.size())==p,"period size");
    return v;
}
struct Failure {
    Time length=0,move=0;
    int phase=-1,mirror=-1;
};
// Each suffix of length L=threshold labels a unique phase and chirality
// among the two target strings. The hash indexes a list and never replaces
// the exact window comparison.
struct Tracker{
    struct Token{Window bits;int phase,mirror,next;};
    int buckets[8192]={};
    vector<Token> table{{}};
    Window mask,suffix=0;
    int p,L;
    static int bucket(Window bits){
        uint64_t flat=uint64_t(bits)^uint64_t(bits>>64);
        return int((flat*0x9e3779b97f4a7c15ULL)>>51);
    }
    vector<int> turn;
    Failure open,best,last,last_direct;
    Time before;
    Tracker(const string& target,int len,Time path):p(target.size()),L(len),before(path){
        insist(L>1&&L<=127,"window size");
        mask=(Window(1)<<L)-1;
        for(char c:target)turn.push_back(c=='R');
        set<Window> windows,shorter;
        for(int j=0;j<p;j++)for(int sign:{0,1}){
            Window s=0;
            for(int i=p-L;i<p;i++)s=(s<<1)|(turn[(j+i)%p]^sign);
            windows.insert(s);shorter.insert(s>>1);
            int k=bucket(s);table.push_back({s,j,sign,buckets[k]});buckets[k]=int(table.size())-1;
        }
        insist(windows.size()==size_t(2*p)&&shorter.size()<windows.size(),"phase uniqueness");
    }
    inline void feed(int z,Time move){
        suffix=((suffix<<1)|z)&mask;
        if(open.length){
            if(z==(turn[open.phase]^open.mirror)){
                if(++open.phase==p)open.phase=0;
                ++open.length;return;
            }
            open.move=move;
            if(open.length>best.length)best=open;
            if(move<=before){last=open;if(!open.mirror)last_direct=open;}
            open.length=0;
        }
        int i=buckets[bucket(suffix)];
        while(i){
            auto& a=table[i];
            if(a.bits==suffix&&move>=L){open={L,0,a.phase,a.mirror};break;}
            i=a.next;
        }
    }
};
// The supplied total envelope determines allocation only. No wrap is
// possible even if an input extent is too small.
struct Plane{
    int width,height,xmin,ymin;
    Time size;
    unique_ptr<Byte,decltype(&free)> ptr{nullptr,free};
    Byte turn[256]={},next[256]={};
    string rule;
    int m;
    Time t=0,count=0,z;
    int h=0;
    Time delta[4];
    Plane(const Evidence& end,string w):rule(w),m(w.size()){
        insist(m>=1&&m<36,"word length");
        xmin=end.l-1;ymin=end.b-1;
        width=end.r-xmin+2;height=end.u-ymin+2;
        size=Time(width)*height;
        insist(width>=3&&height>=3&&size<=16LL*1024*1024*1024,"audit extent");
        ptr.reset(static_cast<Byte*>(calloc(size,1)));insist(bool(ptr),"allocation");
        z=address(0,0);
        delta[0]=width;delta[1]=1;delta[2]=-width;delta[3]=-1;
        for(int i=0;i<256;i++){
            int q=(i&127)%m;
            turn[i]=w[q]=='R';next[i]=q+1;
        }
    }
    int x()const{return int(z%width)+xmin;}
    int y()const{return int(z/width)+ymin;}
    bool inside(int a,int b)const{
        return a>=xmin&&b>=ymin&&a-xmin<width&&b-ymin<height;
    }
    Time address(int a,int b)const{
        insist(inside(a,b),"extent");return Time(b-ymin)*width+a-xmin;
    }
    int colour(int a,int b)const{
        return inside(a,b)?(ptr.get()[address(a,b)]&127)%m:0;
    }
    Event read()const{
        return {x(),y(),h,(ptr.get()[z]&127)%m};
    }
    Time area()const{return count+(ptr.get()[z]==0);}
    template<bool follow>
    void advance(Time finish,Tracker* tracker=nullptr,vector<Byte>* sample=nullptr){
        insist(finish>=t,"advance clock");
        Byte* grid=ptr.get();
        Time Z=z,T=t,C=count;
        int H=h;
        while(T<finish){
            int i=int(Z%width),j=int(Z/width);
            int batch=int(min({finish-T,Time(i),Time(j),Time(width-1-i),Time(height-1-j),Time(1024)}));
            insist(batch>0,"no wrap");
            while(batch--){
                Byte c=grid[Z];
                int right=turn[c];
                C+=!c;grid[Z]=next[c];
                if constexpr(follow)tracker->feed(right,T+1);
                if(sample)sample->push_back(Byte(H));
                H=(H+(right?1:3))%4;
                Z+=delta[H];++T;
            }
        }
        z=Z;t=T;count=C;h=H;
    }
    void check_box(const Evidence& q)const{
        int l=0,r=0,b=0,u=0;Time total=0;
        for(int j=0;j<height;j++){
            const Byte* row=ptr.get()+Time(j)*width;
            int left=width,right=-1;
            for(int i=0;i<width;++i)if(row[i]){
                ++total;left=min(left,i);right=max(right,i);
            }
            if(right>=0){
                l=min(l,left+xmin);r=max(r,right+xmin);
                b=min(b,j+ymin);u=max(u,j+ymin);
            }
        }
        insist(total==count&&min(l,x())==q.l&&max(r,x())==q.r&&min(b,y())==q.b&&max(u,y())==q.u,"box recount");
    }
};
Time future(const Plane& b,const vector<Event>& cycle,int ax,int ay){
    int p=int(cycle.size());insist(p>0&&(ax||ay),"translation");
    map<K,int> visits;
    Event e=b.read();
    for(auto s:cycle){
        int v=(b.colour(e.x,e.y)+visits[{e.x,e.y}]++)%b.m;
        insist(s.x==e.x&&s.y==e.y&&s.h==e.h&&s.c==v,"trace replay");
        e.h=(e.h+(b.rule[v]=='L'?3:1))%4;
        e.x+=X[e.h];e.y+=Y[e.h];
    }
    insist(e.x==b.x()+ax&&e.y==b.y()+ay&&e.h==b.h,"end pose");
    for(int j=1;j<p;j++)if(p%j==0){
        bool different=false;
        for(int k=j;k<p;k++)if(cycle[k].h!=cycle[k%j].h){different=true;break;}
        insist(different,"primitive headings");
    }
    // Compare the symbol at every phase of every future copy by cumulative
    // addition of previous visits. Outside the union of prefix and support,
    // the old colour vanishes and the cumulative sum never changes.
    int l=b.xmin,r=l+b.width-1,bot=b.ymin,top=bot+b.height-1;
    for(auto s:cycle){
        l=min(l,s.x);r=max(r,s.x);bot=min(bot,s.y);top=max(top,s.y);
    }
    Time tests=0;
    for(auto s:cycle){
        int c=b.colour(s.x,s.y),sum=0;
        while(true){
            s.x+=ax;s.y+=ay;
            auto i=visits.find({s.x,s.y});
            if(i!=visits.end())sum=(sum+i->second)%b.m;
            insist((b.colour(s.x,s.y)+sum)%b.m==c,"future read");
            tests++;
            if(s.x<l||s.x>r||s.y<bot||s.y>top)break;
        }
    }
    return tests;
}
// Evaluate an exact target continuation from the current pose, at the
// specified starting phase and chirality. The spellings all permit the
// target, so every individual site has at least one admissible colour.
struct Approach {
    string kind;
    Time clock,run;
    int phase,mirror;
    int x,y,h;
    int dx,dy;
    int nonzero=0,bad=0,bad_bulk=0,bad_zero=0,read=-1,edit=-1;
    Time next_failure=0;
    string colours;
};
Approach project(const Plane& b,const string& target,string kind,Time run,int phase,int mirror,bool retain){
    struct At{int h,j;char turn;int x,y;};
    int p=target.size();
    vector<At> trace;int x=0,y=0,d=b.h;
    for(int j=0;j<p;j++){
        char c=((target[(phase+j)%p]=='R')^mirror)?'R':'L';
        trace.push_back({0,j,c,x,y});
        d=(d+(c=='R'?1:3))%4;x+=X[d];y+=Y[d];
    }
    insist(d==b.h&&abs(x)==2&&abs(y)==2,"projected diagonal");
    Approach q{kind,b.t,run,phase,mirror,b.x(),b.y(),b.h,x,y,0,0,0,0,-1,-1,0,""};
    map<K,vector<At>> groups;
    for(At a:trace){
        a.h=(x>0?a.x:-a.x)>>1;
        groups[{a.x-x*a.h,a.y-y*a.h}].push_back(a);
    }
    if(mirror){
        // The ant can imitate the reflected turns for a finite time in
        // previously coloured territory. Eventually a fresh site would
        // have to turn R on its first visit. No finite edit can supply it.
        insist(kind!="entrance"&&b.rule[0]=='L',"mirrored launch");
        for(auto& [key,list]:groups){
            At a=list.front();
            for(auto v:list)if(v.h>a.h||(v.h==a.h&&v.j<a.j))a=v;
            insist(a.turn=='R',"mirror first contact");
        }
        q.nonzero=q.bad=q.bad_bulk=q.bad_zero=q.edit=-1;
        q.read=b.read().c;q.next_failure=-1;
        insist(b.rule[q.read]!=trace[0].turn,"mirrored mismatch");
        if(retain)q.colours="blocked";
        return q;
    }
    for(auto& [key,list]:groups){
        sort(list.begin(),list.end(),[](const At& l,const At& r){return l.h!=r.h?l.h>r.h:l.j<r.j;});
        int low=list.back().h,high=list.front().h;
        string stored;
        for(int level=low;;level++){
            int A=key.first+level*x,B=key.second+level*y;
            int c=b.colour(A+q.x,B+q.y);
            bool bulk=level>=high;
            if(c)++q.nonzero;
            if(retain)stored.push_back("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"[c]);
            // At this cell the time of phase j is (level-h)*p+j.
            auto failure=[&](int start)->Time{
                int v=start;
                for(auto a:list)if(a.h<=level){
                    if(b.rule[v]!=a.turn)return Time(level-a.h)*p+a.j+1;
                    if(++v==b.m)v=0;
                }
                return 0;
            };
            auto wrong=failure(c);
            if(wrong){
                ++q.bad;q.bad_bulk+=bulk;q.bad_zero+=c==0;
                int chosen=0;while(chosen<b.m&&failure(chosen))++chosen;
                insist(chosen<b.m,"compatible target");
                if(A==0&&B==0){
                    insist(wrong==1,"current turn");q.read=c;q.edit=chosen;
                }else if(!q.next_failure||wrong<q.next_failure)q.next_failure=wrong;
            }
            if(bulk&&(x>0?A+q.x>=b.xmin+b.width:A+q.x<b.xmin)){
                insist(c==0&&wrong==0,"fresh strip");
                break;
            }
        }
        if(retain){
            while(!stored.empty()&&stored.back()=='0')stored.pop_back();
            q.colours+=stored+'.';
        }
    }
    if(kind=="entrance")insist(q.bad==0,"entry should persist");
    else insist(q.bad>0&&q.read==b.read().c&&q.edit>=0&&((q.bad==1)==(q.next_failure==0)),"failed entry");
    return q;
}
void write(ostream& out,const Approach& q){
    out<<q.kind<<','<<q.clock<<','<<q.run<<','<<q.phase<<','<<q.mirror<<','
       <<q.x<<','<<q.y<<','<<q.h<<','<<q.dx<<','<<q.dy<<','<<q.nonzero<<','
       <<q.bad<<','<<q.bad_bulk<<','<<q.bad_zero<<','<<q.read<<','<<q.edit<<','
       <<q.next_failure<<','<<q.colours<<'\n';
}
// Extra sensitivity screen on the last 786432 incoming headings at the
// assigned horizon. A candidate warrants a separate all-future check.
int wider(const vector<Byte>& text){
    int n=text.size();insist(n==3*262144,"screen length");
    vector<int> z(n);
    int l=0,r=0;
    for(int i=1;i<=262144;i++){
        if(i<=r)z[i]=min(r-i+1,z[i-l]);
        while(i+z[i]<n&&text[z[i]]==text[i+z[i]])z[i]++;
        if(i+z[i]-1>r){l=i;r=i+z[i]-1;}
        if(i+z[i]==n)return i;
    }
    return 0;
}
int main(int argc,char** argv)try{
    insist(argc==5,"arguments");
    string word=argv[1],target=argv[2],raw=argv[3],dest=argv[4];
    vector<Evidence> rows=load(raw);
    Evidence q=rows.back();
    const bool hit=q.stop=="highway";
    auto events=hit?trace(raw,q.p):vector<Event>();
    set<Time> pauses{0,q.t};
    map<Time,Evidence> checkrow,mark,failure;
    vector<Approach> projections;
    for(auto r:rows){
        pauses.insert(r.t);checkrow[r.t]=r;
        if(r.move){
            insist(r.move<=r.t&&r.move>r.length&&r.last>=0&&r.last<r.move,"failure chronology");
            pauses.insert(r.move-1);failure[r.move-1]=r;
            if(r.last){
                pauses.insert(r.last-1);pauses.insert(r.last);mark[r.last-1]=r;
            }
        }
    }
    int p=target.size(),orientation=-1,phase=-1;
    if(hit){
        insist(q.a||q.d,"zero drift");
        insist(0<q.path&&q.path<=q.pose&&q.pose<=q.full&&q.full<=q.t,"clocks");
        pauses.insert(q.path-1);pauses.insert(q.pose);pauses.insert(q.full);
        string actual;
        for(auto e:events)actual+=word.at(e.c);
        if(p==q.p)for(int sign:{0,1}){
            string v=target+target;
            if(sign)for(auto& c:v)c=c=='R'?'L':'R';
            auto a=v.find(actual);
            if(a==string::npos)continue;
            orientation=sign;phase=(int(a)+p-int((q.full-q.pose)%p))%p;
        }
    }
    const bool matched=orientation>=0;
    // The primary milestones may share a retained best. Project each
    // distinct one only once. Full witnesses are stored for target hits.
    const Time lookback=3*262144;
    set<Time> ends;
    for(auto r:rows)if((r.t==1000000000LL||r.t==10000000000LL)&&r.stop!="highway"){
        ends.insert(r.t);pauses.insert(r.t-lookback);
    }
    Tracker seq(target,q.threshold,q.path);
    vector<Event> prefix;
    Plane b(q,word);
    Time tests=0;
    int wide=0,wideperiod=0;
    vector<Byte> recent;
    for(Time t:pauses){
        auto horizon=ends.lower_bound(t);
        bool record=horizon!=ends.end()&&t>*horizon-lookback;
        // Cache the states between path-1 and full, then compare with
        // the events one period later by forward replay only.
        while(hit&&b.t>=q.path-1&&b.t<q.full&&b.t<t){
            prefix.push_back(b.read());
            b.advance<true>(b.t+1,&seq,record?&recent:nullptr);
        }
        b.advance<true>(t,&seq,record?&recent:nullptr);
        if(ends.count(t)){
            int period=wider(recent);++wide;
            if(period>0)wideperiod=period;
            recent.clear();
        }
        if(checkrow.count(t)){
            auto e=checkrow.at(t);
            insist(e.x==b.x()&&e.y==b.y()&&e.h==b.h&&e.area==b.area(),"physical endpoint");
            auto a=seq.best;
            insist(a.length==e.length&&a.move==e.move&&a.phase==e.phase&&a.mirror==e.mirror,"longest failed match");
        }
        if(mark.count(t-1)){
            auto e=mark.at(t-1);
            Byte& cell=b.ptr.get()[b.address(e.fx,e.fy)];
            insist(cell&&cell%word.size()==size_t(e.fc),"write colour");
            cell|=128;
        }
        if(failure.count(t)){
            auto e=failure.at(t);
            auto s=b.read();
            insist(s.x==e.fx&&s.y==e.fy&&s.h==e.fh&&s.c==e.fc,"failed read");
            insist(((target[e.phase]=='R')^e.mirror)==e.expected&&(word[s.c]=='R')!=e.expected,"wrong turn");
            Byte cell=b.ptr.get()[b.z];
            insist(e.last?((cell&128)!=0):cell==0,"previous write");
            if(e.t==1000000000LL||e.move==q.move)
                projections.push_back(project(b,target,"longest",e.length,e.phase,e.mirror,matched));
        }
        if(mark.count(t)){
            auto e=mark.at(t);
            insist(b.x()==e.fx&&b.y()==e.fy,"write site");
        }
        if(matched&&t==q.pose){
            projections.push_back(project(b,target,"entrance",0,phase,orientation,true));
        }
        if(hit&&t==q.full){
            tests=future(b,events,q.a,q.d);
            insist(Time(prefix.size())==q.full-q.path+1,"check interval");
            int cutoff=prefix.size();prefix.insert(prefix.end(),events.begin(),events.end());
            for(int i=0;i<cutoff;i++){
                auto s=prefix[i],v=prefix[i+q.p];
                bool position=v.x==s.x+q.a&&v.y==s.y+q.d;
                bool pose=position&&s.h==v.h;
                bool full=pose&&s.c==v.c;
                for(auto [clock,same]:{pair<Time,bool>(q.path,position),{q.pose,pose},{q.full,full}}){
                    if(q.path-1+i>=clock-1)insist(same==(q.path-1+i>=clock),"onset boundary");
                }
            }
        }
    }
    b.check_box(q);
    b.ptr.reset();
    if(matched&&seq.last.length){
        // Last forced failed continuation strictly before entry. This is
        // separate from the longest failure, which may straddle onset.
        auto a=seq.last;
        Plane copy(q,word);
        if(a.mirror&&seq.last_direct.length){
            auto v=seq.last_direct;
            copy.advance<false>(v.move-1);
            projections.push_back(project(copy,target,"last_direct",v.length,v.phase,0,true));
        }
        copy.advance<false>(a.move-1);
        projections.push_back(project(copy,target,"last_before_path",a.length,a.phase,a.mirror,true));
    }
    ofstream out(dest+".approaches");
    out<<"kind,clock,run,phase,mirror,x,y,heading,east,north,nonzero,edits,bulk_edits,zero_edits,read,first_edit,next_failure,colours\n";
    for(auto& a:projections)write(out,a);
    out.close();insist(out.good(),"approaches output");
    cout<<word<<','<<q.t<<','<<rows.size()<<','<<failure.size()<<','<<wide<<','<<wideperiod<<','
        <<q.p<<','<<tests<<','<<int(matched)<<','<<seq.last.move<<",pass\n";
    return 0;
}catch(const exception& e){cerr<<e.what()<<'\n';return 1;}
