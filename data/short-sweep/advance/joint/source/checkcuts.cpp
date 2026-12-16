// Direct replay with reversed vertical index. The input need only list subintervals.
// Recompute each line match from physical turns, independent of the phase estimator.
#define main older_main
#include "independent.cpp"
#undef main
#include <map>
#include <set>
constexpr Clock open0=9340743729ULL, close0=9346843321ULL;
int main(){
    std::vector<unsigned char> board(W*W);
    std::vector<Clock> last(W*W);
    constexpr int jump[4]={-W,1,W,-1};
    int c=W*H+H,h=0,m=0;
    Clock j=0;
    auto move=[&](){
        require(c>=W && c<W*(W-1) && c%W!=0 && c%W!=W-1);
        auto &s=board[c];
        if(!s){++m;s=1;}
        last[c]=j+1;
        h=(h+(s<3?3:1))%4;
        s=s%4+1;c+=jump[h];++j;
    };
    const std::set<Clock> anchors={open0-1,9340759380ULL,9346821696ULL,close0-2168,close0};
    std::map<Clock,std::pair<int,int>> frames;
    std::ofstream seeds("output/frames.txt"),touch("output/prior.csv");
    std::set<int> footprint;
    std::map<int,int> counts;
    require(seeds&&touch);
    while(j<open0-34)move();
    std::vector<unsigned char> directions;
    int x0=-1,y0=-1,d0=-1;
    Clock lower=open0;
    Clock first=0,final=0;
    int laps=0;
    touch<<"t,prior_plus_one,x,y\n";
    for(;j<=close0+32;){
        int x=c%W-H,y=H-c/W;
        if(anchors.count(j+32))frames[j+32]={x,y};
        for(auto [mid,center]:frames){
            if(j!=mid-32 && j!=mid+32) continue;
            seeds<<"state "<<mid<<" "<<j<<" "<<x<<" "<<y<<" "<<h<<"\n";
            for(int a=center.first-64;a<=center.first+64;a++)
                for(int b=center.second-64;b<=center.second+64;b++){
                    int value=board[(H-b)*W+H+a];
                    if(value>1)seeds<<a<<" "<<b<<" "<<value-1<<"\n";
                }
        }
        if(j==open0-1)require(!board[c]&&m==1434965);
        if(j==open0){x0=x;y0=y;d0=h;}
        if(j>=open0&&j<close0){
            require(board[c]&&m==1434966);
            if(!x&&!y&&!h){if(!first)first=j;final=j; ++laps;}
            if(last[c]<lower){
                lower=last[c];touch<<j<<","<<lower<<","<<x<<","<<y<<"\n";
            }
            move();
            directions.push_back(h);
        }else{
            if(j==close0)require(!board[c]&&m==1434966);
            move();
        }
    }
    require(directions.size()==close0-open0);
    require(first==9340759380ULL&&final==9346821696ULL);
    std::cerr<<"first "<<first<<" final "<<final<<" returns "<<laps<<" directions "<<directions.size()<<std::endl;
    std::ofstream tape("work/turns.bin",std::ios::binary);
    tape.write(reinterpret_cast<const char*>(directions.data()),directions.size());
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,WB\n";
    Audit a(0,0,0,0);
    Clock u,v;
    while(std::cin>>u>>v){
        require(open0<=u&&u<v&&v<=close0);
        a.x=x0;a.y=y0;a.h=d0;a.time=u;
        for(Clock i=0;i<u-open0;++i){
            int d=directions[i];
            a.x+=(d==1)-(d==3);a.y+=(d==0)-(d==2);a.h=d;
        }
        for(Clock i=u-open0;i<v-open0;++i)a.read(directions[i]);
        require(a.time==v);
        a.report(1434966);
        std::cout.flush();
    }
    return 0;
}
