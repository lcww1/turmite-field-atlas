// Exact phase-specific failed continuations on a diagonal 272-turn route.
// Site code zero is virgin. Codes 1..m are arranged by decreasing agreement
// with the rule prefix, making a full column test a single byte comparison.
#pragma once
#include <vector>
#include <array>
#include <algorithm>
#include <string>
#include <map>
#include <tuple>
#include <stdexcept>
#ifdef __aarch64__
#include <arm_neon.h>
#endif
using namespace std;
using Byte=unsigned char;
struct Codec{
    int m;
    Byte bit[256]={},succ[256]={},value[256]={},code[256]={},limit[10]={};
    Codec(string word):m(int(word.size())){
        if(m>63||m<9||word.substr(0,9)!="LLRLRRLRL")throw runtime_error("target prefix");
        vector<pair<int,int>> order;
        for(int i=0;i<m;i++){
            int n=0;while(n<9&&word[(i+n)%m]==word[n])n++;
            order.push_back({-n,i});
        }
        sort(order.begin(),order.end());
        for(int i=0;i<m;i++){value[i+1]=order[i].second;code[order[i].second]=i+1;}
        for(int i=0;i<=m;i++){
            bit[i]=word[value[i]]=='R';
            succ[i]=code[(value[i]+1)%m];
        }
        for(int k=1;k<=9;k++)limit[k]=1+count_if(order.begin(),order.end(),[&](auto a){return -a.first>=k;});
    }
};
struct Strip{
    struct Partial{int x,y;uint64_t compatible;};
    vector<Partial> near;
    Byte threshold[2][32];
    int sx,sy,first,off;
    Strip(const Codec& c,const string& w,string order,int phase,int hd){
        struct P{int u,v,t;char z;};
        const int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
        int x=0,y=0,d=hd;
        vector<P> points;
        for(int j=0;j<272;j++){
            char z=order[(phase+j)%272];
            points.push_back({x,y,j,z});
            d=(d+(z=='R'?1:3))&3;
            x+=dx[d];y+=dy[d];
        }
        if(abs(x)!=2||abs(y)!=2||d!=hd)throw runtime_error("diagonal transport");
        sx=x/2;sy=y/2;
        int lo=500,hi=-500;
        first=-500;
        map<pair<int,int>,vector<P>> tracks;
        for(auto q:points){
            q.u*=sx;q.v*=sy;
            int delta=q.u-q.v;
            lo=min(lo,delta);hi=max(hi,delta);
            first=max(first,q.v);
            tracks[{delta,q.v&1}].push_back(q);
        }
        if(hi-lo>=32||tracks.size()!=44)throw runtime_error("track count");
        off=sx==1?lo:-hi;
        for(auto& row:threshold)fill(begin(row),end(row),Byte(255));
        for(auto& [key,visits]:tracks){
            int delta=key.first,j=key.second;
            sort(visits.begin(),visits.end(),[](auto a,auto b){return a.v!=b.v?a.v>b.v:a.t<b.t;});
            if(visits.size()>9)throw runtime_error("track length");
            for(int i=0;i<int(visits.size());i++)
                if(visits[i].z!=w[i])throw runtime_error("unforced fresh track");
            threshold[j][sx*delta-off]=c.limit[visits.size()];
            for(int v=visits.back().v;v<first;v+=2){
                uint64_t mask=0;
                for(int k=0;k<=c.m;k++){
                    int a=c.value[k];bool ok=true;
                    for(auto r:visits)if(r.v<=v){
                        if(r.z!=w[a]){ok=false;break;}
                        a=(a+1)%c.m;
                    }
                    if(ok)mask|=uint64_t(1)<<k;
                }
                if(!mask)throw runtime_error("impossible direct overlap");
                near.push_back({sx*(v+delta),sy*v,mask});
            }
        }
    }
    static int bulk(const Byte* row,const Byte* required){
#ifdef __aarch64__
        auto a=vcgeq_u8(vld1q_u8(row),vld1q_u8(required));
        auto b=vcgeq_u8(vld1q_u8(row+16),vld1q_u8(required+16));
        return -int(vaddvq_s8(vreinterpretq_s8_u8(vaddq_u8(a,b))));
#else
        int total=0;
        for(int i=0;i<32;i++)total+=row[i]>=required[i];
        return total;
#endif
    }
    template<class Grid>
    int count(const Grid& g,int x,int y,int ymin,int ymax)const{
        int bad=0;
        for(auto z:near)bad+=!(z.compatible&(uint64_t(1)<<g.peek(x+z.x,y+z.y)));
        constexpr int W=Grid::W;
        int finish=sy==1?ymax-y:y-ymin;
        int column=x+sx*first+off,row=y+sy*first;
        // Avoid per-site hash lookups by advancing an entire tile at a time.
        for(int k=first;k<=finish;){
            int i=column&(W-1),j=row&(W-1);
            int n=min(finish-k+1,sy==1?W-j:j+1);
            const auto* start=g.lookup(column,row);
            if(i<=W-32){
                n=min(n,sx==1?W-31-i:i+1);
                if(start){
                    const Byte* v=start+j*W+i;
                    for(int h=0;h<n;++h)
                        bad+=bulk(v+h*(sy*W+sx),threshold[(k+h)&1]);
                }
            }else{
                n=min(n,sx==1?W-i:i-(W-32));
                const auto* second=g.lookup(column+31,row);
                if(start||second){
                    Byte split[32];
                    for(int h=0;h<n;++h){
                        int p=i+sx*h,cut=W-p;
                        const int index=(j+sy*h)*W;
                        if(start)copy_n(start+index+p,cut,split);else fill_n(split,cut,Byte(0));
                        if(second)copy_n(second+index,32-cut,split+cut);else fill_n(split+cut,32-cut,Byte(0));
                        bad+=bulk(split,threshold[(k+h)&1]);
                    }
                }
            }
            k+=n;column+=sx*n;row+=sy*n;
        }
        return bad;
    }
};
