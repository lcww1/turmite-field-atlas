// One physical replay for the entire file of proposals. Each suffix is
// tested on a temporary overlay. The replay state never advances on a test.
#include <cassert>
#include <cstdint>
#include <map>
#include <iostream>
#include <fstream>
#include <algorithm>
#include <vector>
#include <string>
using namespace std;
using pt=pair<int,int>;
using I=long long;
static unsigned char board[65536][65536];
int old(int x,int y){
    if(x < -32768 || y < -32768 || x>=32768 || y>=32768)return 0;
    return board[y+32768][x+32768];
}
struct ant {
    int x=0,y=0,h=0;
    void step(char c){
        h=(h+(c=='L'?3:1))&3;
        if(h&1)x+=2-h;
        else y+=1-h;
    }
};
int check(ant a,string w,int p,int dx,int dy,int l,int r,int b,int t){
    int x=a.x,y=a.y,h=a.h;
    vector<int> heads;
    map<pt,int> more;
    auto read=[&](int x,int y){
        auto it=more.find({x,y});
        return it==more.end()?old(x,y):it->second;
    };
    for(int i=0;i<p;i++){
        int c=read(a.x,a.y)%21;
        more[{a.x,a.y}]=c+1;
        l=min(l,a.x);r=max(r,a.x);b=min(b,a.y);t=max(t,a.y);
        a.step(w[c]);
        heads.push_back(a.h);
    }
    int u=read(a.x,a.y),v=old(x,y);
    if(a.x!=x+dx || a.y!=y+dy || h!=a.h || u%21!=v%21 || !u!=!v)return 41;
    for(int d=1;d<p;d++)if(p%d==0&&equal(heads.begin()+d,heads.end(),heads.begin()))return 42;
    for(const auto &e:more){
        int i=e.first.first,j=e.first.second;
        for(;i>=l&&i<=r&&j>=b&&j<=t;i+=dx,j+=dy)
            if(old(i,j)!=read(i+dx,j+dy))return 43;
    }
    return 0;
}
int main(int argc,char**argv){
    assert(argc==3);
    string rule=argv[1],key;
    assert(rule.size()==21);
    ifstream probes(argv[2]);I clock,edit;int col,x,y,h;
    probes>>key>>clock>>col>>x>>y>>h;
    assert(key=="suffix"&&clock>0);
    edit=clock-1;
    ant a;I area=1,when=0;
    int lo=0,hi=0,bot=0,top=0;
    cout<<"event,t,x,y,h,area,p,dx,dy,code\n";
    auto emit=[&](string tag,int p=0,int dx=0,int dy=0,int code=0){
        cout<<tag<<","<<when<<","<<a.x<<","<<a.y<<","<<a.h<<","<<area<<","<<p<<","<<dx<<","<<dy<<","<<code<<"\n";
    };
    while(probes>>key>>clock){
        while(when<clock){
            auto &u=board[a.y+32768][a.x+32768];
            int c=u%21;
            if(when==edit){
                assert(c==col&&x==a.x&&y==a.y&&h==a.h);
                rule[c]=rule[c]=='R'?'L':'R';emit("switch");
            }
            u=c+1;
            a.step(rule[c]);when++;
            assert(abs(a.x)<=32766&&abs(a.y)<=32766);
            area+=!board[a.y+32768][a.x+32768];
            if(a.x<lo||a.x>hi||a.y<bot||a.y>top){
                lo=min(lo,a.x);hi=max(hi,a.x);bot=min(bot,a.y);top=max(top,a.y);
                if(when>edit&&max(abs(a.x),abs(a.y))<=4000)emit("edge");
            }
            if(when%100000000==0)emit("pose");
        }
        if(key=="candidate"){
            int p,dx,dy;probes>>p>>dx>>dy;
            assert((dx||dy)&&p>0);
            int result=check(a,rule,p,dx,dy,lo,hi,bot,top);
            emit("test",p,dx,dy,result);
        }else if(key=="end"){emit("end");return 0;}
        else assert(key=="guard");
    }
    return 1;
}
