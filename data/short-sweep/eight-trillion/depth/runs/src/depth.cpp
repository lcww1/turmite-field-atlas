// clang++ -O3 -mcpu=native -std=c++17 -I/opt/homebrew/include src/depth.cpp -L/opt/homebrew/lib -lzstd -lz -o build/depth
#include "grid.hpp"
#include <zstd.h>
#include <zlib.h>
#include <unistd.h>
#include <filesystem>
#include <sstream>
#include <cmath>
#include <iomanip>
#include <unordered_map>
using namespace std;
using G=Grid<16>;
void require(bool a,string msg){if(!a)throw runtime_error(msg);}
void commit(string path,string s){
    string tmp=path+".tmp";
    ofstream f(tmp); f<<s; f.close();require(f.good() && !rename(tmp.c_str(),path.c_str()),"publish "+path);
}
// A checkpoint binds the word, state and complete sample history to the cropped
// departure plane. Virgin cells are zero. After a departure, value k>=1
// represents colour k mod |word|. The final head counts as visited even if zero.
void snapshot(G& g,string word,string path,string& history,bool load){
    string tmp=path+".tmp";
    FILE *f=fopen((load?path:tmp).c_str(),load?"rb":"wb");
    require(f,"opening checkpoint");
    uint32_t crc=0;
    auto io=[&](void* p,size_t n){
        require((load?fread(p,1,n,f):fwrite(p,1,n,f))==n,"checkpoint transfer");
        crc=crc32(crc,(Bytef*)p,n);
    };
    string id="SW12-1 "+word+"\n",expected=id;
    io(id.data(),id.size());require(id==expected,"checkpoint rule");
    io((State*)&g,sizeof(State));
    require(g.l>=-G::H && g.r<G::H && g.l<=g.x && g.x<=g.r && g.b>=-G::H && g.u<G::H && g.b<=g.y && g.y<=g.u && g.d>=0 && g.d<4 && g.t>=0 && g.t<=8000000000000LL,"header limits");
    size_t len=history.size();io(&len,sizeof len);require(len<100000,"history size");history.resize(len);io(history.data(),len);
    int width=g.r-g.l+1;
    // Centre wider grids on the middle of a 16 KiB page to avoid a fourth
    // page per row. The offset changes no logical index or stored coordinate.
    if(load)g.mem=g.storage+(width>31500?8192:0);
    vector<Cell> raw(width*64),buf(ZSTD_compressBound(raw.size()));
    for(int j=g.b;j<=g.u;j+=64){
        int m=min(g.u-j+1,64);size_t k=0;
        if(!load){
            for(int i=0;i<m;i++){
                Cell* src=&g.at(g.l,j+i);
                for(int k=0;k<width;k++)raw[width*i+k]=src[k]>>1;
            }
            k=ZSTD_compress(buf.data(),buf.size(),raw.data(),width*m,1);
        }
        io(&k,sizeof k);require(k && k<=buf.size(),"data size");io(buf.data(),k);
        if(load){
            require(ZSTD_decompress(raw.data(),raw.size(),buf.data(),k)==size_t(width*m),"decompression");
            for(int i=0;i<m;i++){
                Cell* dst=&g.at(g.l,j+i);
                for(int k=0;k<width;k++)dst[k]=g.encode[raw[width*i+k]];
            }
        }
    }
    if(load){
        uint32_t check;
        require(fread(&check,sizeof check,1,f)==1 && check==crc && getc(f)==EOF,"CRC");
        require(fclose(f)==0,"read close");
    }else{
        require(fwrite(&crc,sizeof crc,1,f)==1 && !fflush(f) && !fsync(fileno(f)) && !fclose(f),"checkpoint flush");
        require(!rename(tmp.c_str(),path.c_str()),"checkpoint rename");
    }
}
// Shadow the finite prefix without changing g. If a candidate is found,
// check translated closure on all future rays from the one-period support.
string screen(G& g,int m){
    using K=uint64_t;
    auto key=[](int x,int y){return (K(uint32_t(x))<<32)|uint32_t(y);};
    auto old=[&](int x,int y){return (x<g.l||x>g.r||y<g.b||y>g.u)?0:(g.at(x,y)>>1)%m;};
    constexpr int N=3*65536;
    vector<int> X(N),Y(N),D(N),pi(N);
    unordered_map<K,int> after;
    int x=g.x,y=g.y,d=g.d;
    auto step=[&](){
        auto it=after.try_emplace(key(x,y),old(x,y)).first;
        int a=it->second;it->second=(a+1)%m;
        d=(d+g.rawturn[a])&3;x+=G::dx[d];y+=G::dy[d];
    };
    for(int i=0;i<N;i++){
        X[i]=x;Y[i]=y;D[i]=d;step();
        if(i){
            int k=pi[i-1];while(k && D[i]!=D[k])k=pi[k-1];
            pi[i]=k+(D[i]==D[k]);
        }
    }
    int p=N-pi.back();if(p>65536)return "";
    int a=X[p]-g.x,b=Y[p]-g.y;if((!a&&!b)||D[p]!=g.d)return "";
    x=g.x;y=g.y;d=g.d;after.clear();
    for(int i=0;i<p;i++)step();
    int l=g.l,r=g.r,lo=g.b,hi=g.u;
    for(int i=0;i<p;i++){l=min(l,X[i]);r=max(r,X[i]);lo=min(lo,Y[i]);hi=max(hi,Y[i]);}
    for(int i=0;i<p;i++){
        for(x=X[i],y=Y[i];x>=l&&x<=r&&y>=lo&&y<=hi;x+=a,y+=b){
            auto it=after.find(key(x+a,y+b));
            if(old(x,y)!=(it==after.end()?old(x+a,y+b):it->second))return "";
        }
    }
    return to_string(p)+" "+to_string(a)+" "+to_string(b);
}
double shape(G& g){
    double numerator=0,denominator=0;
    I n=0;
    for(int j=g.b;j<=g.u;j++){
        double y=2*j-g.u-g.b,yy=y*y;
        for(int i=g.l;i<=g.r;i++)if(g.at(i,j)||(i==g.x&&j==g.y)){
            double x=2*i-g.l-g.r,xx=x*x;++n;
            numerator+=xx*xx+yy*yy;denominator+=2*xx*yy;
        }
    }
    require(n==g.area(),"area recount");return denominator?numerator/denominator:0;
}
int main(int argc,char**argv)try{
    require(argc==5,"depth WORD ANCHORS PREFIX STOP");
    string word=argv[1],base=argv[3],snap=base+".zstblocks",history;
    require(!word.empty() && word.size()<=8 && word.find_first_not_of("LR")==string::npos,"rule");
    I stop=stoll(argv[4]);
    G g(word);
    if(filesystem::exists(snap))snapshot(g,word,snap,history,true);
    auto report=[&](string status, string detail=""){
        ostringstream s;s<<status<<" ";g.print(s);s<<detail<<"\n";
        commit(base+".progress",s.str());
    };
    auto save=[&](){snapshot(g,word,snap,history,false);commit(base+".samples",history);};
    auto finish=[&](string status,string detail){
        save();ostringstream s;s<<status<<" ";g.print(s);s<<detail<<"\n";
        commit(base+".done",s.str());report(status,detail);
    };
    ifstream in(argv[2]);require(in.good(),"anchors");
    I t,n,screen_at=100000000000LL,checkpoint_at=g.t+50000000000LL,progress_at=g.t;
    int w,h,x,y; string line;
    istringstream previous(history);
    while(in>>t>>n>>w>>h>>x>>y){
        if(t>stop)break;
        if(t<=g.t){
            require(bool(getline(previous,line)) && stoll(line)==t,"checkpoint schedule");
            continue;
        }
        while(g.t<t){
            if(g.t>=progress_at){report("running");progress_at=g.t+1000000000LL;}
            I edge=G::H-1-max(abs(g.x),abs(g.y));
            bool near=edge<=1024;
            if(g.t>=screen_at||near){
                string cert=screen(g,word.size());
                if(!cert.empty()){finish("verified_highway",cert);return 0;}
                if(near){finish("grid_guard","");return 0;}
                screen_at=g.t+2000000000LL;
            }
            // Even a straight path cannot hit the guard during this batch.
            g.run(min(t,g.t+edge-1));
            if(g.area()>=2000000000LL){finish("cell_guard","");return 0;}
            if(g.t>=checkpoint_at && g.t<t){save();checkpoint_at=g.t+50000000000LL;}
        }
        if(n && (n!=g.area()||w!=g.r-g.l+1||h!=g.u-g.b+1||x!=g.x||y!=g.y)){
            g.print(cerr);throw runtime_error("prior mismatch "+to_string(t));
        }
        ostringstream s;g.print(s);history+=s.str();
        commit(base+".samples",history);report("running");
        if(t>=100000000000LL && t!=stop){save();checkpoint_at=t+50000000000LL;}
    }
    require(g.t==stop,"premature EOF");
    ostringstream detail;detail<<setprecision(12)<<shape(g);
    finish("complete",detail.str());
    return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
