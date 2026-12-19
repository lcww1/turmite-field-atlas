// Departures are timed before turning. The incoming edge pose has not yet turned.
#include <string>
#include <iostream>
#include <fstream>
#include <algorithm>
#include <cstdint>
#include <cassert>
using namespace std;
using I=int64_t;
int main(int argc,char**argv){
    assert(argc==4);
    string w=argv[1];
    int incoming=stoi(argv[2]);
    constexpr int R=30000,S=2*R+1,W=1024;
    uint8_t* cells=(uint8_t*)calloc(size_t(S)*S,1);assert(cells);
    I ar=1,from=0;
    int x=0,y=0,h=0,left=0,right=0,top=0,bottom=0,ph=-1,dist=0;
    int dx[]={0,1,0,-1},dy[]={1,0,-1,0};uint8_t past[W]={};
    string dir=argv[3];
    ofstream seen(dir+"/edges.csv");
    ofstream train(dir+"/train.bin",ios::binary),test(dir+"/test.bin",ios::binary);
    seen<<"t,area,x,y,h,prior,distance,begin,capture\n";
    for(I t=0;t<8000000000LL;t++){
        auto& v=cells[size_t(x+R)*S+y+R];
        int a=v%21;
        past[t%W]=v;
        v=a+1;
        h=(h+(w[a]=='R'?1:3))&3;x+=dx[h];y+=dy[h];
        assert(abs(x)<R&&abs(y)<R);
        ar+=!cells[size_t(x+R)*S+y+R];
        if(x<left||x>right||y<bottom||y>top){
            left=min(x,left);right=max(x,right);top=max(y,top);bottom=min(y,bottom);
            int group=(ph==incoming&&t+1>4000000000LL)?(t+1>7000000000LL?2:1):0;
            if(group){
                ofstream &out=(group==1?train:test);
                int len=min<I>(W,t+1-from);
                for(int j=len;j>0;--j)out.put(past[(t+1-j)%W]);
                assert(out.good());
            }
            seen<<t+1<<','<<ar<<','<<x<<','<<y<<','<<h<<','<<ph<<','<<dist<<','<<from<<','<<group<<'\n';
            ph=h;dist=abs(h%2?x:y);from=t+1;
        }
        if((t+1)%1000000000==0) cerr<<t+1<<" "<<ar<<" "<<x<<" "<<y<<" "<<h<<"\n";
    }
    free(cells);
}
