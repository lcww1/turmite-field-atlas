// Independent event verifier. Derive the target strip by enumerating
// consecutive copies of rotated turn strings. Read physical colours on
// a contiguous rectangle, not the tiled prefix-ordered representation.
#include <zlib.h>
#ifdef __aarch64__
#include <arm_neon.h>
#endif
struct WitnessStream {
    gzFile file;
    unsigned char buffer[65536];
    int position=0,size=0;
    Time move=0;
    int x=0,y=0;
    WitnessStream(const string& path){
        file=gzopen(path.c_str(),"rb");insist(bool(file),"event stream");
    }
    uint64_t integer(){
        uint64_t value=0;
        for(int bit=0;bit<=63;bit+=7){
            if(position==size){
                size=gzread(file,buffer,sizeof buffer);position=0;
                insist(size>0,"truncated event");
            }
            int a=buffer[position++];
            value|=uint64_t(a&127)<<bit;
            if(!(a&128))return value;
        }
        throw runtime_error("overlong integer");
    }
    static Time signed_value(uint64_t n){return n%2?-Time(n/2)-1:Time(n/2);}
    int read(Time t,Time len,int A,int B,int d,int c,int phase,int mirror){
        move+=integer();Time length=integer();
        x+=signed_value(integer());y+=signed_value(integer());
        int word=int(integer());int edits=int(integer());
        insist(move==t&&length==len&&x==A&&y==B,"event head");
        insist(word==512*phase+256*mirror+64*d+c,"event tag");
        insist(bool(edits)==!mirror,"finite signature");
        return mirror?-1:edits;
    }
    void finish(){
        insist(position==size&&gzread(file,buffer,1)==0&&gzeof(file),"extra events");
        insist(gzclose(file)==Z_OK,"gzip integrity");
    }
};
struct Template {
    struct Entry{int x,y;uint64_t bad;};
    vector<Entry> local;
    int rowstart,offset,dx,dy;
    Byte requirements[2][32]={};
    Template(const string& w,const string& target,int phase,int heading){
        // Collect visits to each site in physical order over the first
        // few translated copies. Two consecutive fully developed rows
        // then repeat modulo the drift. Verify repetition explicitly.
        vector<K> path;
        int x=0,y=0,d=heading;
        for(int i=0;i<272;i++){
            path.push_back({x,y});
            d=(d+(target[(phase+i)%272]=='R'?1:3))%4;
            x+=X[d];y+=Y[d];
        }
        insist(abs(x)==2&&abs(y)==2&&d==heading,"template pose");
        dx=x/2;dy=y/2;
        int top=-1000,bottom=1000;
        for(auto [a,b]:path){top=max(top,dy*b);bottom=min(bottom,dy*b);}
        rowstart=top+1;
        map<K,string> demands;
        for(int k=0;2*k+bottom<=rowstart+3;k++){
            for(int i=0;i<272;i++){
                auto [a,b]=path[i];a+=x*k;b+=y*k;
                if(dy*b<=rowstart+3)demands[{a,b}]+=target[(phase+i)%272];
            }
        }
        offset=1000;
        for(auto& [pos,turns]:demands){
            auto [a,b]=pos;
            if(dy*b>=rowstart){
                offset=min(offset,a-dx*dy*b);
                continue;
            }
            uint64_t bits=0;
            for(int old=0;old<int(w.size());old++){
                bool ok=true;
                for(int i=0;i<int(turns.size());i++)if(w[(old+i)%w.size()]!=turns[i]){ok=false;break;}
                if(!ok)bits|=uint64_t(1)<<old;
            }
            insist(bits!=(uint64_t(1)<<w.size())-1,"unattainable overlap");
            local.push_back({a,b,bits});
        }
        int seen=0;
        for(auto& [pos,turns]:demands){
            auto [a,b]=pos;
            if(dy*b<rowstart||dy*b>=rowstart+2)continue;
            int j=a-dx*dy*b-offset;
            insist(j>=0&&j<32&&demands.at({a+x,b+y})==turns,"row periodicity");
            insist(turns==w.substr(0,turns.size())&&turns.size()<=9,"blank track");
            requirements[dy*b-rowstart][j]=Byte(turns.size());++seen;
        }
        insist(seen==44,"strip class count");
    }
    template<class Board>
    int evaluate(const Board& b,int A,int B,const Byte* match)const{
        int count=0;
        for(auto z:local)count+=int(z.bad>>b.colour(A+z.x,B+z.y))&1;
        int from=rowstart,to=1000000000;
        auto clip=[&](int sign,int origin,int lo,int hi){
            if(sign>0){from=max(from,lo-origin);to=min(to,hi-origin);}
            else{from=max(from,origin-hi);to=min(to,origin-lo);}
        };
        clip(dx,A+offset,b.xmin,b.xmin+b.width-32);
        clip(dy,B,b.ymin,b.ymin+b.height-1);
        if(from>to)return count;
        const Byte* head=b.ptr.get()+b.address(A+dx*from+offset,B+dy*from);
        int step=dy*b.width+dx;
#ifdef __aarch64__
        uint8x16x3_t convert={vld1q_u8(match),vld1q_u8(match+16),vld1q_u8(match+32)};
#endif
        for(int j=from;j<=to;j++){
            const Byte* expected=requirements[(j-rowstart)&1];
            const Byte* actual=head+Time(j-from)*step;
#ifdef __aarch64__
            auto l=vqtbl3q_u8(convert,vld1q_u8(actual));
            auto r=vqtbl3q_u8(convert,vld1q_u8(actual+16));
            auto errors=vaddq_u8(vcltq_u8(l,vld1q_u8(expected)),vcltq_u8(r,vld1q_u8(expected+16)));
            count-=int(vaddvq_s8(vreinterpretq_s8_u8(errors)));
#else
            for(int i=0;i<32;i++)count+=match[actual[i]]<expected[i];
#endif
        }
        return count;
    }
};
struct Validate {
    WitnessStream stream;
    unique_ptr<Template> table[272][4];
    string target;
    Byte match[48]={};
    Time events=0,blocked=0;
    int bestEdits=-1;
    Validate(string raw,const string& w,string wanted):stream(raw+".log.gz"),target(wanted){
        for(int i=0;i<=int(w.size());i++){
            int k=0;while(k<9&&w[(i+k)%w.size()]==w[k])++k;match[i]=k;
        }
    }
    template<class Board>
    void event(const Board& b,Time z,int h,int c,const Failure& r,bool best){
        int x=int(z%b.width)+b.xmin,y=int(z/b.width)+b.ymin;
        int edits=stream.read(r.move,r.length,x,y,h,c,r.phase,r.mirror);
        ++events;
        if(r.mirror){++blocked;}
        else{
            auto& object=table[r.phase][h];
            if(!object)object=make_unique<Template>(b.rule,target,r.phase,h);
            int recalculated=object->evaluate(b,x,y,match);
            insist(edits==recalculated&&edits>0,"error count");
        }
        if(best)bestEdits=edits;
    }
};
