// Read-only verifier for one-head TMK1. Write first-access data only to a fresh directory.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <limits>
#include <set>
#include <stdexcept>
#include <string>
using namespace std;
using U=uint64_t;
using B=uint8_t;
void require(bool b){if(!b)throw runtime_error("checkpoint invariant failed");}
struct Reader {
    ifstream in;
    U fnv=14695981039346656037ULL;
    Reader(string path):in(path,ios::binary){require(bool(in));}
    void read(B* p,size_t n){
        in.read((char*)p,n);require(bool(in));
        for(size_t i=0;i<n;++i)fnv=(fnv^p[i])*1099511628211ULL;
    }
    template<class T> T get(){
        array<B,sizeof(T)> bytes;
        read(bytes.data(),bytes.size());
        U r=0;
        for(size_t i=0;i<bytes.size();i++)r|=U(bytes[i])<<(8*i);
        return T(r);
    }
};
struct Head {int x,y,d;};
Head head(Reader& r){
    require(r.get<uint32_t>()==0);
    Head h{r.get<int32_t>(),r.get<int32_t>(),r.get<B>()};
    require(h.d<=3&&r.get<B>()==1); return h;
}
struct World{
    U t,area;
    Head h;
    int l,b,r,u;
};
U slot(int x,int y){
    require(x>=-32768&&x<32768&&y>=-32768&&y<32768);
    return U(y+32768)*65536+x+32768;
}
string literal(string w){
    string s="{\"stateCount\":1,\"symbolCount\":"+to_string(w.size())+",\"table\":[";
    for(size_t k=0;k<w.size();k++){
        if(k)s+=",";
        s+="{\"action\":{\"turn\":{\"_0\":"+to_string(w[k]=='L'?3:1)+
          "}},\"nextState\":1,\"writeSymbol\":"+to_string((k+1)%w.size())+"}";
    }
    return s+"]}";
}
// A byte is 0 for unvisited and 1+colour for visited. Bit 3 flags a new local departure.
World load(string path,string w,B* grid,bool compare){
    Reader f(path);
    require(f.get<uint32_t>()==0x544d4b01);
    string expected=literal(w);
    require(f.get<uint32_t>()==expected.size());
    string json(expected.size(),'\0');
    f.read((B*)json.data(),json.size());require(json==expected);
    World a;
    a.t=f.get<U>();require(a.t<(U(1)<<62)&&f.get<U>()>0&&f.get<uint32_t>()==1);
    a.h=head(f);require(f.get<B>()==1);
    Head start=head(f);require(!start.x&&!start.y&&!start.d);
    a.area=f.get<U>();require(f.get<U>()==0&&f.get<U>()==0&&f.get<uint32_t>()==1);
    require(f.get<uint32_t>()==w.size());
    array<U,4> census{},seen{};
    for(size_t j=0;j<w.size();j++)census[j]=f.get<U>();
    require(f.get<B>()==1);
    a.l=f.get<int32_t>();a.b=f.get<int32_t>();a.r=f.get<int32_t>();a.u=f.get<int32_t>();
    int l=0,b=0,r=0,u=0;
    U count=0;
    set<pair<int,int>> used;
    uint32_t tiles=f.get<uint32_t>();
    for(uint32_t k=0;k<tiles;k++){
        int tx=f.get<int32_t>(),ty=f.get<int32_t>();
        require(tx>=-512&&tx<512&&ty>=-512&&ty<512&&used.emplace(tx,ty).second);
        B data[4096+512];f.read(data,sizeof(data));
        for(int i=0;i<4096;i++){
            int x=tx*64+i%64,y=ty*64+i/64;
            B c=data[i],track=(data[4096+i/8]>>(i%8))&1;
            require(c<w.size()&&(!c||track));
            if(c)++seen[c];
            if(track){l=min(l,x);r=max(r,x);b=min(b,y);u=max(u,y);++count;}
            B z=track?1+c:0;
            if(compare)require(grid[slot(x,y)]==z);
            else grid[slot(x,y)]=z;
        }
    }
    U sum=f.fnv;
    require(sum==f.get<U>()&&f.in.peek()==EOF);
    require(census==seen&&count==a.area&&l==a.l&&r==a.r&&b==a.b&&u==a.u);
    require(grid[slot(0,0)]&&grid[slot(a.h.x,a.h.y)]);
    require((a.t&1)==((a.h.x+a.h.y)&1)&&(a.t&1)==(a.h.d&1));
    cout<<"loaded "<<w<<" "<<a.t<<" "<<a.h.x<<" "<<a.h.y<<" "<<a.h.d<<" "<<a.area<<" "
        <<l<<" "<<b<<" "<<r<<" "<<u<<" "<<seen[1]<<" "<<seen[2]<<" "<<seen[3]<<" "<<tiles<<endl;
    return a;
}
int main(int argc,char**argv){
    if(argc!=5)return 2; // root, directory, length of extension, output file
    string w=argv[1],dir=argv[2];U n=stoull(argv[3]);
    require(w=="LRL"||w=="LRR"||w=="LRLL"||w=="LRRR");
    B* grid=(B*)calloc(U(1)<<32,1);require(grid);
    // @N regenerates the same seed stream from an actual blank start at the cost of N moves.
    bool fresh=dir.at(0)=='@';
    World a{},b{};
    if(fresh){
        b.t=stoull(dir.substr(1));require(b.t<(U(1)<<62));
        a.area=1;grid[slot(0,0)]=1;
        if(!b.t)b.area=1;
    }else{
        a=load(dir+"/checkpoint.prev",w,grid,false);
        b=load(dir+"/checkpoint.bin",w,grid,false);
    }
    require(b.t>=a.t);
    int turn[16]={},next[16]={};
    for(int i=0;i<16;i++){
        int c=(i&7)?(i&7)-1:0;
        if(c<int(w.size())){turn[i]=w[c]=='L'?3:1;next[i]=1+(c+1)%w.size();}
    }
    int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
    if(a.t!=b.t){
        if(!fresh){
            free(grid);grid=(B*)calloc(U(1)<<32,1);require(grid);
            load(dir+"/checkpoint.prev",w,grid,false);
        }
        int x=a.h.x,y=a.h.y,d=a.h.d;U area=a.area;
        for(U t=a.t;t<b.t;t++){
            B& z=grid[slot(x,y)];area+=!z;d=(d+turn[z])&3;z=next[z];
            x+=dx[d];y+=dy[d];
        }
        if(!grid[slot(x,y)]){grid[slot(x,y)]=1;++area;}
        if(fresh){b.h={x,y,d};b.area=area;}
        else{
            require(area==b.area&&x==b.h.x&&y==b.h.y&&d==b.h.d);
            load(dir+"/checkpoint.bin",w,grid,true);
            cout<<"bridge "<<b.t-a.t<<" complete grid, support and pose agree"<<endl;
        }
    }else if(!fresh){
        free(grid);grid=(B*)calloc(U(1)<<32,1);require(grid);
        load(dir+"/checkpoint.prev",w,grid,false);
        load(dir+"/checkpoint.bin",w,grid,true);
        require(a.h.x==b.h.x&&a.h.y==b.h.y&&a.h.d==b.h.d&&a.area==b.area);
        cout<<"duplicate clock, no distinct predecessor"<<endl;
    }
    cout<<"seed,"<<w<<','<<b.t<<','<<b.h.x<<','<<b.h.y<<','<<b.h.d<<','<<b.area<<endl;
    ofstream out(argv[4],ios::binary);require(bool(out));
    U area=b.area,unique=0;int x=b.h.x,y=b.h.y,d=b.h.d;B byte=0;
    for(U t=0;t<n;t++){
        B& place=grid[slot(x,y)];B z=place;
        if(z<8){
            if(!(unique&1))byte=z;else out.put(char(byte|(z<<4)));
            ++unique;area+=!z;
        }
        d=(d+turn[z])&3;place=8+next[z];x+=dx[d];y+=dy[d];
        if(((t+1)&((U(1)<<30)-1))==0||t+1==n)
            cout<<"extend "<<w<<" "<<b.t+t+1<<" "<<x<<" "<<y<<" "<<d<<" "
                <<area+!grid[slot(x,y)]<<" "<<unique<<endl;
    }
    if(unique&1)out.put(char(byte|240));
    out.put(char(grid[slot(x,y)]&7));out.close();require(bool(out));
    free(grid);
}
