// Independent literal check of prepared-field discovery times and support.
#define main older_main
#include "independent.cpp"
#undef main
int main(){
    std::string rule;
    int x,y,h,l,r,b,u;
    Clock from;
    std::cin>>rule>>from>>x>>y>>h>>l>>r>>b>>u;
    require(std::cin.get()=='\n'&&rule=="LLRR"&&l==b&&r==u&&r==-l&&r==1536);
    std::vector<unsigned char> grid(W*W);
    for(int j=b;j<=u;j++)for(int i=l;i<=r;i++){
        int rotor=std::cin.get();require(rotor>=0&&rotor<4);
        grid[(H-j)*W+H+i]=rotor;
    }
    require(std::cin.get()==EOF);
    int c=(H-y)*W+H+x;
    Clock time=0;
    const int offset[4]={-W,1,W,-1};
    int a=0;
    auto advance=[&](){
        require(c>=W&&c<W*(W-1)&&c%W>0&&c%W<W-1);
        auto& v=grid[c];int rotor=v&3;
        h=(h+(rotor<2?3:1))%4;v=4+((rotor+1)&3);
        c+=offset[h];++time;
    };
    while(time+from<9340743728ULL){
        if(grid[c]<4)++a;
        advance();
    }
    require(grid[c]<4);++a;
    advance();
    Audit visit(c%W-H,H-c/W,h,time);
    while(grid[c]>=4){
        advance();
        visit.read(h);
        require(visit.x==c%W-H&&visit.y==H-c/W&&visit.time==time);
    }
    std::cout<<"area,opening,closing,V,H,sites32,I,W,B,WB\n";
    visit.report(a);
    return 0;
}
