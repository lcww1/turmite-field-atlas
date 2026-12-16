#include <sstream>
#include <utility>
// Independent tape audit. Infer openings from turns and predict the
// sign at the next visit from lap parity. Record each contact on each line.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
constexpr int H=4096,W=H*2;
using Clock=std::uint64_t;
#define require(ok) do { if(!(ok)) throw std::runtime_error("record mismatch: " #ok); } while(false)

struct Match { int lap,cell,opened,contact,from,to; };
struct Line { int sites=0,recent=-1,prior=-1; std::vector<Match> hits; };
struct Site { int lap=-1,reads=0,prev=-1; unsigned char code=0,mask=0; };
struct Audit {
    std::vector<Site> last=std::vector<Site>(W*W);
    std::vector<Line> lines=std::vector<Line>(2*W);
    Clock time;
    std::vector<int> active,path,starts{0};
    int x,y,h,r=0,sites=0;
    Audit(int x0,int y0,int h0,Clock a):time(a),x(x0),y(y0),h(h0) {}
    void read(int d) {
        require(0<=d && d<4 && std::abs(x)<H && std::abs(y)<H);
        int turn=(d-h+4)%4,cell=(H+y)*W+H+x;
        require(turn%2==1);
        int k=d%2?H+x:W+H+y;
        auto& l=lines[k];
        auto& prev=last[cell];
        if(!prev.code) {if(!l.sites)active.push_back(k);++l.sites; ++sites;}
        ++prev.reads;
        if(l.recent!=r) {l.prior=l.recent; l.recent=r;}
        if(prev.code/4==turn && k!=W+H-1) {
            bool odd=(r-prev.lap)%2==1;
            int old=prev.code%4;
            require(odd==(old==d));
            if(odd) {
                bool plus=old%2 ? (old==1?x>0:x<=0) : (old==0?y>=0:y< -1);
                l.hits.push_back({r,plus?cell:-cell,prev.lap,l.prior,prev.prev,int(path.size())});
            }
        }
        prev.prev=int(path.size()); path.push_back(cell);
        prev.code=turn*4+d; prev.lap=r;
        x+=(d==1)-(d==3); y+=(d==0)-(d==2); h=d;
        ++time;
        if(x==0 && y==0 && h==0) {++r; starts.push_back(int(path.size()));}
    }
    void report(int area) {

        int V=0,heavy=0;
        std::vector<int> delta(path.size()+1);
        std::vector<unsigned> mask(starts.size());
        starts.push_back(int(path.size()));
        for(int line:active) {auto& l=lines[line];
            int score=0,high=l.sites/8;
            for(size_t i=0,e;i<l.hits.size();i=e) {
                const int j=l.hits[i].lap;
                int p=0,q=0,h=0;
                std::vector<Match> keep;
                for(e=i;e<l.hits.size() && l.hits[e].lap==j;++e) {
                    auto u=l.hits[e];
                    if(u.cell<0) {++q; continue;}
                    ++p;
                    if(u.opened<u.contact){
                        keep.push_back(u);
                        h+=last[u.cell].reads>32;
                    }
                }
                if(score==high && int(keep.size())>q) {
                    V+=int(keep.size())-q;heavy+=std::max(0,h-q);
                    mask[j]|=1;
                    for(auto u:keep){
                        require(u.opened<u.contact && u.contact<j && j-u.opened>=3);
                        mask[u.opened]|=1;mask[u.contact]|=1;
                        ++delta[u.from];--delta[u.to];
                    }
                }
                score+=p-q; high=std::max(high,score);
            }
            l.hits.clear();l.sites=0;l.recent=l.prior=-1;
        }
        // Count every light coordinate at most once. First turn on the
        // interval and piece bits. Flood afterwards to count the rim.
        int depth=0,I=0,whole=0,B=0,rimUnion=0,s32=0;
        for(int j=0;j<int(mask.size());++j)for(int i=starts[j];i<starts[j+1];i++){
            depth+=delta[i];
            auto& v=last[path[i]];
            if(v.reads<=32){
                if(!v.mask){++s32;v.mask=1;}
                if(depth&&!(v.mask&2)){++I;v.mask|=2;}
                if((depth||mask[j])&&!(v.mask&4)){++whole;v.mask|=4;}
            }
        }
        require(depth==0);
        std::vector<int> queue;
        if(last[H*W+H].reads>32) {
            queue.push_back(H*W+H);
            last[H*W+H].mask=16;
        }
        for(size_t b=0;b<queue.size();++b) {
            int c=queue[b];
            require(c>=W && c<W*(W-1) && c%W!=0 && c%W!=W-1);
            for(int d:{W,1,-W,-1}) {
                auto& u=last[c+d];
                if((u.mask&16)||!u.reads) continue;
                u.mask|=16;
                if(u.reads>32)queue.push_back(c+d);
                else{++B;rimUnion+=!(u.mask&4);}
            }
        }
        std::cout<<area<<','<<time-path.size()<<','<<time<<','<<V<<','<<heavy<<','<<s32<<','<<I<<','<<whole<<','<<B<<','<<whole+rimUnion<<'\n';
        for(int c:path)last[c]=Site{};
        active.clear();path.clear();r=sites=0;starts.clear();starts.push_back(0);
    }
};
}
int main(){
    std::vector<unsigned char> board(W*W);
    constexpr int jump[4]={-W,1,W,-1};
    int c=W*H+H,h=0,m=0;
    Clock j=0;
    Audit a(0,0,0,0);
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,WB\n";
    int n=0;
    while(j<180000000000ULL){
        require(c>=W && c<W*(W-1) && c%W!=0 && c%W!=W-1);
        auto& s=board[c];bool fresh=!s;
        if(fresh){++m;s=1;}
        h=(h+(s<3?3:1))%4;
        s=s%4+1;c+=jump[h];++j;
        if(j%10000000000ULL==0)std::cerr<<j<<" "<<m<<std::endl;
        if(!fresh||j<129999622124ULL)continue;
        a.x=c%W-H;a.y=H-c/W;a.h=h;a.time=j;
        while(board[c]&&j<180000000000ULL){
            require(c>=W && c<W*(W-1) && c%W!=0 && c%W!=W-1);
            auto& v=board[c];
            h=(h+(v<3?3:1))%4;
            a.read(h);
            v=v%4+1;c+=jump[h];++j;
        }
        if(!board[c]){a.report(m);if(!(++n%20000)){std::cout.flush();std::cerr<<j<<" "<<n<<std::endl;}}
    }
    require(bool(std::cout.flush()));
    std::cerr<<"closed "<<n<<std::endl;
}
