// Exact maximum L-infinity excursion depth in each disjoint time window.
// Each time labels the departure, including the read preceding the turn.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using U=uint64_t;
void insist(bool ok){if(!ok)throw runtime_error("invalid input or guard reached");}
struct Stream {
    ifstream f;
    bool second=false;
    int byte=0,m;
    Stream(string file,int count): f(file,ios::binary),m(count){}
    int take(){
        if(!second) {byte=f.get();insist(byte>=0);}
        int z=second?byte>>4:byte&15;
        second=!second;
        insist(z<=m); return z;
    }
    void end(int tag){
        insist(!second||(byte>>4)==15);
        int v=f.get();insist(v>=0&&v<=m&&(!tag||tag==v)&&f.peek()==EOF);
    }
};
struct Board {
    vector<U*> tiles=vector<U*>(1<<20,nullptr);
    U &operator()(int x,int y) {
        insist(x>=-32768&&x<32768&&y>=-32768&&y<32768);
        x+=32768; y+=32768;
        auto &p=tiles[(x>>6)*1024+(y>>6)];
        if(!p)p=new U[4096]();
        return p[(x%64)*64+y%64];
    }
    ~Board(){for(auto t:tiles)delete[] t;}
};
struct Axis {
    // A query can be at most 65536 levels past the current coordinate.
    vector<U> clock=vector<U>(196608,0);
    vector<int> other=vector<int>(196608,0);
    void put(int i,int j,U k){clock[98304+i]=k;other[98304+i]=j;}
};
struct Witness {
    int radius=0,x=0,y=0,u=0,v=0,c=0;
    U a=0,h=0,b=0;
    void update(int i,int j,U start,U t,int ink,const Axis &lines,bool vertical){
        int z=98304+(vertical?j:i);
        for(int s:{1,-1}){
            int r=radius+1;
            if(lines.clock[z+s*r]<=start)continue;
            while(lines.clock[z+s*(r+1)]>start)++r;
            int key=z+s*r;
            int p=key-98304,q=lines.other[key];
            *this={r,i,j,vertical?q:p,vertical?p:q,ink,start,lines.clock[key],t};
        }
    }
};
int main(int argc,char **argv){
    // rule exponent [stream initial_clock x y heading]
    insist(argc==3||argc==8);
    bool seeded=argc==8;
    string w=argv[1]; int bits=stoi(argv[2]),m=w.size();
    insist(14<=bits&&bits<=34&&m>=1&&m<=8&&w.find_first_not_of("LR")==string::npos);
    U n=(U(1)<<bits)+(bits==34?128:0);
    U t0=seeded?stoull(argv[4]):0;
    int x=seeded?stoi(argv[5]):0,y=seeded?stoi(argv[6]):0,d=seeded?stoi(argv[7]):0;
    insist(d>=0&&d<4&&t0<(U(1)<<55));
    Board B;
    Stream raw(seeded?argv[3]:"",m);
    int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
    int turn[9]={},next[9]={};
    for(int j=0;j<m;j++){turn[j]=w[j]=='R'?1:3;next[j]=(j+1)%m+1;}
    Axis X,Y;
    U start=0,end=1<<14;
    Witness g;
    for(U t=0;t<n;t++){
        auto &z=B(x,y);
        U last=z>>4;
        int tag=z&15;
        if(!last&&seeded)tag=raw.take();
        int c=max(0,tag-1);
        if(last>start&&c&&t-last+1>=U(2*g.radius+2)){
            g.update(x,y,last-1,t,c,X,false);
            g.update(x,y,last-1,t,c,Y,true);
        }
        X.put(x,y,t);Y.put(y,x,t);
        z=((t+1)<<4)|next[c];d=(d+turn[c])&3;x+=dx[d];y+=dy[d];
        if(t+1==end){
            insist(g.radius>0);
            cout<<w<<','<<(seeded?"checkpoint":"blank")<<','<<t0+start<<','<<t0+end<<','
                <<g.radius<<','<<t0+g.a<<','<<t0+g.h<<','<<t0+g.b<<','<<g.b-g.a<<','
                <<g.x<<','<<g.y<<','<<g.u<<','<<g.v<<','<<g.c<<','<<x<<','<<y<<','<<d<<endl;
            start=end;end=end*2>=(U(1)<<bits)?n:end*2;g={};
        }
    }
    if(seeded&&bits==34)raw.end(B(x,y)&15);
}
