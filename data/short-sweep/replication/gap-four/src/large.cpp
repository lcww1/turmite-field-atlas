// c++ -O3 -std=c++17 walk.cpp -lzstd -lz -o walk
// walk WORD PREFIX FINAL_CLOCK HOT_TILES [additional observation clocks...]
// A private disk-backed plane. The output records witness times, not onsets.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <list>
#include <memory>
#include <sstream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>
#include <zlib.h>
#include <zstd.h>
using namespace std;
using I=long long;
using U=uint64_t;
using C=unsigned char;

void check(bool ok,const string& msg){if(!ok)throw runtime_error(msg);}
void atomic_write(const string& path,const string& data){
    string temp=path+".tmp";
    ofstream file(temp);file<<data;file.close();
    check(file.good()&&rename(temp.c_str(),path.c_str())==0,"output write");
}
constexpr U O=1ULL<<31;
U pos(int x,int y){return (U(y+I(O))<<32)|U(x+I(O));}
int east(U p){return int(I(uint32_t(p))-I(O));}
int north(U p){return int(I(p>>32)-I(O));}
constexpr U delta[4]={1ULL<<32,1ULL,U(0)-(1ULL<<32),~U(0)};

struct Plane{
    static constexpr int B=9,S=1<<B,N=S*S;
    static constexpr U mask=~(U(S-1)|(U(S-1)<<32));
    static int local(U p){return (p&(S-1))|((p>>(32-B))&(U(S-1)<<B));}
    struct Tile{
        unique_ptr<C[]> bytes;
        list<U>::iterator position;
        I offset=0;
        uint32_t count=0,crc=0;
        bool dirty=false;
    };
    unordered_map<U,Tile> all;
    list<U> lru;
    size_t hot;
    string path;
    FILE* spill;
    I written=0,loaded=0;
    vector<C> packed;
    explicit Plane(const string& prefix,size_t n):hot(n),path(prefix+".cold"),
             spill(fopen(path.c_str(),"w+b")),packed(ZSTD_compressBound(N)){
        check(spill&&hot>0&&hot<=7000,"cannot open spool or unsafe tile capacity");
    }
    ~Plane(){if(spill){fclose(spill);remove(path.c_str());}}
    void spill_one(Tile& e){
        auto bytes=e.bytes.get();
        size_t count=ZSTD_compress(packed.data(),packed.size(),bytes,N,1);
        check(!ZSTD_isError(count),"compress");
        check(written+I(count)<6LL*(1LL<<30),"spool bound");
        e.offset=written;e.count=uint32_t(count);e.crc=crc32(0,bytes,N);
        check(fseeko(spill,written,SEEK_SET)==0&&fwrite(packed.data(),1,count,spill)==count,"cold write");
        written+=count;e.dirty=false;
    }
    C* fetch(U page,bool create){
        auto it=all.find(page);
        if(it==all.end()){
            if(!create)return nullptr;
            check(all.size()<2000000,"metadata guard");
            it=all.try_emplace(page).first;
        }
        auto& e=it->second;
        if(e.bytes){
            if(e.position!=lru.begin())lru.splice(lru.begin(),lru,e.position);
        }else{
            if(lru.size()==hot){
                Tile& z=all.at(lru.back());
                if(z.dirty)spill_one(z);
                e.bytes=std::move(z.bytes);lru.pop_back();
            }else e.bytes.reset(new C[N]);
            if(e.count){
                check(fseeko(spill,e.offset,SEEK_SET)==0&&fread(packed.data(),1,e.count,spill)==e.count,"cold read");
                auto plain=ZSTD_decompress(e.bytes.get(),N,packed.data(),e.count);
                check(plain==N&&e.crc==crc32(0,e.bytes.get(),N),"cold checksum");
                loaded+=e.count;
            }else memset(e.bytes.get(),0,N);
            lru.push_front(page);e.position=lru.begin();
        }
        if(create)e.dirty=true;
        return e.bytes.get();
    }
    C read(U p){
        C* tile=fetch(p&mask,false);
        return tile?tile[local(p)]:0;
    }
};

struct Engine{
    static constexpr int K=65536,window=3*K;
    Plane tape;
    string word,base;
    int m,d=0,west=0,right=0,bottom=0,top=0;
    U p=pos(0,0);
    I t=0,distinct=0;
    C rot[256]={},inc[256]={};
    vector<int> pi;
    vector<C> h;
    Engine(string w,string dir,size_t cap):tape(dir,cap),word(w),base(dir),m(w.size()),pi(window),h(window){
        check(m>=1&&m<=15&&word.find_first_not_of("LR")==string::npos,"rule");
        for(int k=0;k<=m;k++){rot[k]=w[k%m]=='R'?1:3;inc[k]=1+k%m;}
    }
    int current=1;
    string digits;
    ofstream log;
    void out(){
        if(current>1)log<<digits<<'\n';
        digits.clear();
    }
    void arrive(I t,U z,int d,I a,int west,int east_,int south,int north_){
        out();
        current=1+max(east_-west,north_-south);
        log<<current<<','<<t<<','<<east(z)<<','<<north(z)<<','<<d<<','<<west<<','<<east_<<','<<south<<','<<north_<<','<<a+1<<',';
    }
    template<bool record> void advance(I count){
        U s=p;
        int heading=d,l=west,r=right,b=bottom,u=top;
        I n=distinct,done=0;
        while(done<count){
            U page=s&Plane::mask;
            C* tile=tape.fetch(page,true);
            int index=Plane::local(s);
            constexpr int stride[4]={Plane::S,1,-Plane::S,-1};
            do{
                C z=tile[index];
                if(__builtin_expect(digits.size()<12,0))digits.push_back("0123456789ABCDEF"[z%m]);
                if constexpr(record)h[done]=C(heading);
                heading=(heading+rot[z])&3;
                tile[index]=inc[z];
                n+=z==0;
                s+=delta[heading];
                index+=stride[heading];
                l=min(l,east(s));r=max(r,east(s));b=min(b,north(s));u=max(u,north(s));
                ++done;
                if(__builtin_expect(1+max(r-l,u-b)>current,0))arrive(t+done,s,heading,n,l,r,b,u);
            }while((s&Plane::mask)==page&&done<count);
            check(max({-l,r,-b,u})<100000000,"coordinate guard");
        }
        p=s;d=heading;west=l;right=r;bottom=b;top=u;t+=count;distinct=n;
    }
    void run(I until){
        I cnt=until-t;
        if(cnt<window){advance<false>(cnt);return;}
        advance<false>(cnt-window);
        advance<true>(window);
    }
    string certify(){
        for(int i=1;i<window;++i){
            int j=pi[i-1];while(j&&h[i]!=h[j])j=pi[j-1];
            pi[i]=j+(h[i]==h[j]);
        }
        int period=window-pi.back();
        if(period>K||d!=h[window-period])return "";
        unordered_map<U,C> written;
        ostringstream csv;
        csv<<"phase,x,y,incoming_heading,read\n";
        U v=p;int dir=d;
        int l=west,r=right,b=bottom,u=top;
        for(int i=0;i<period;i++){
            if(dir!=h[window-period+i])return "";
            l=min(l,east(v));r=max(r,east(v));b=min(b,north(v));u=max(u,north(v));
            auto entry=written.try_emplace(v,0);
            auto& c=entry.first->second;if(entry.second)c=tape.read(v)%m;
            csv<<i<<","<<east(v)<<","<<north(v)<<","<<dir<<","<<int(c)<<"\n";
            dir=(dir+rot[c])&3;c=(c+1)%m;
            v+=delta[dir];
        }
        int dx=east(v)-east(p),dy=north(v)-north(p);
        if(d!=dir||(!dx&&!dy))return "";
        I checks=0;
        // The post-period value translated forward must agree on all future reads.
        // Outside the enclosing hull both reads are blank forever along the ray.
        for(auto& kv:written){
            U z=kv.first;
            for(;;){
                int x=east(z),y=north(z);
                if(x<l||x>r||y<b||y>u)break;
                U next=pos(x+dx,y+dy);auto a=written.find(next);
                C after=a==written.end()?tape.read(next)%m:a->second;
                if(tape.read(z)%m!=after)return "";
                z=next;++checks;
            }
        }
        atomic_write(base+".period.csv",csv.str());
        return to_string(period)+" "+to_string(dx)+" "+to_string(dy)+" "+to_string(checks);
    }
    string row(){
        ostringstream s;
        s<<t<<" "<<(distinct+!tape.read(p))<<" "<<right-west+1<<" "<<top-bottom+1
         <<" "<<east(p)<<" "<<north(p)<<" "<<d<<" "<<west<<" "<<right<<" "<<bottom<<" "<<top
         <<" "<<tape.all.size()<<" "<<tape.written<<" "<<tape.loaded;
        return s.str();
    }
};
int main(int argc,char** argv)try{
    check(argc>=5,"arguments");
    string prefix=argv[2];
    I final=stoll(argv[3]);
    check(final>=1000000&&final<=100000000000LL,"clock");
    Engine a(argv[1],prefix,stoul(argv[4]));
    a.log.open(prefix+".sides");check(bool(a.log),"side log");
    vector<I> times={final};
    for(int j=5;j<argc;j++)if(stoll(argv[j])<=final)times.push_back(stoll(argv[j]));
    for(I t=1000000;t<=final;t*=10)times.push_back(t);
    sort(times.begin(),times.end());
    times.erase(unique(times.begin(),times.end()),times.end());
    string rows;
    auto finish=[&](string status,string witness){
        a.out();a.log.close();check(bool(a.log),"write side log");
        auto line=a.row()+"\n";
        rows+=line;
        atomic_write(prefix+".samples",rows);
        atomic_write(prefix+".done",status+" "+line+witness+"\n");
    };
    I last=0;
    for(I obs:times){
        while(a.t<obs){
            I stride=a.t<10000000?1000000:(a.t<100000000?10000000:100000000);
            I stop=min(obs,a.t+stride);
            auto span=stop-a.t;
            a.run(stop);
            string result=span>=Engine::window?a.certify():"";
            if(!result.empty()){finish("highway",result);return 0;}
            if(stop==final){finish("complete","");return 0;}
            if(stop-last>=1000000000||stop==obs){
                last=stop;atomic_write(prefix+".progress",a.row()+"\n");
            }
        }
        rows+=a.row()+"\n";
        atomic_write(prefix+".samples",rows);
    }
    throw runtime_error("missing stop");
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
