// Independent scalar replay. This file needs only the C++17 standard library.
// Codes 0 virgin, 1..m visited, value 1+colour. No rotation or phase fitting.
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <map>
#include <string>
#include <vector>
#ifdef NDEBUG
#error Assertions required
#endif
using namespace std;
using I=long long;
struct Visit{int x,y,h,c,fresh;};
using XY=pair<int,int>;
static uint8_t field[65536][65536];
int main(int argc,char**argv){
    assert(argc==8);
    string w=argv[1];I end=stoll(argv[2]);int P=stoi(argv[3]),a=stoi(argv[4]),b=stoi(argv[5]),m=w.size();
    assert((a||b)&&P>0&&P<=2097152&&m<=21&&w.find_first_not_of("LR")==string::npos);
    I edit=stoll(argv[6]);int idx=stoi(argv[7]);assert(edit>=0&&edit<end&&idx>=0&&idx<m);
    auto edited=w;edited[idx]=(w[idx]=='R'?'L':'R');
    int x=0,y=0,h=0,l=0,r=0,bot=0,top=0;
    I area=0;
    vector<Visit>old(P);vector<int> outgoing;
    array<I,4>onset={};
    string turns;vector<int> reads,novelty;
    map<XY,int> changed;
    vector<XY> support;
    for(I t=0;t<=end+P;t++){
        int code;
        if(t<=end){
            assert(x>=-32768&&x<32768&&y>=-32768&&y<32768);
            code=field[y+32768][x+32768];
        }else{
            auto it=changed.find({x,y});
            code=it==changed.end()?((x>=l&&x<=r&&y>=bot&&y<=top)?field[y+32768][x+32768]:0):it->second;
        }
        int c=code?code-1:0;
        if(t==edit){assert(c==idx);w=edited;}
        Visit v={x,y,h,c,!code};Visit &z=old[t%P];
        if(t>=P){
            bool path=x!=z.x+a||y!=z.y+b,pose=path||h!=z.h,full=pose||c!=z.c;
            if(path)onset[0]=t-P+1;
            if(pose)onset[1]=t-P+1;
            if(full)onset[2]=t-P+1;
            if(full||v.fresh!=z.fresh)onset[3]=t-P+1;
        }
        z=v;
        if(t<end){
            field[y+32768][x+32768]=1+(c+1)%m;
            l=min(l,x);r=max(r,x);bot=min(bot,y);top=max(top,y);
            area+=!code;
        }else{
            if(t==end){
                l=min(l,x);r=max(r,x);bot=min(bot,y);top=max(top,y);
                area+=!code;
                cout<<w<<" "<<t<<" "<<P<<" "<<a<<" "<<b<<" "<<area<<" "<<x<<" "<<y<<" "<<h<<" "<<l<<" "<<r<<" "<<bot<<" "<<top<<"\n";
            } else novelty.push_back(!code);
            if(t==end+P)break;
            support.emplace_back(x,y);
            changed[{x,y}]=1+(c+1)%m;
            reads.push_back(c);
            turns+=w[c];
        }
        h=(h+(w[c]=='R'?1:3))%4;
        switch(h){case 0:y++;break;case 1:x++;break;case 2:y--;break;case 3:x--;break;}
        if(t>=end)outgoing.push_back(h);
    }
    if(!(x==support[0].first+a&&y==support[0].second+b&&onset[3]<=end))return 41;
    // Every proper period of the infinite step sequence would give a proper
    // divisor period of the circular block via gcd.
    for(int k=1;k<P;k++)if(P%k==0){
        int i=k;while(i<P&&outgoing[i]==outgoing[i%k])i++;
        if(i>=P)return 42;
    }
    auto pre=[&](int i,int j)->int{return (i>=l&&i<=r&&j>=bot&&j<=top)?field[j+32768][i+32768]:0;};
    int L=l,R=r,B=bot,U=top;
    for(auto pt:support){
        L=min(L,pt.first);R=max(R,pt.first);B=min(B,pt.second);U=max(U,pt.second);
    }
    // Equality of old and shifted new colours AND ever-departed flags.
    // Starting with the head on a fresh cell is allowed.
    I checks=0;
    for(auto pt:support){
        int i=pt.first,j=pt.second;
        for(;i>=L&&i<=R&&j>=B&&j<=U;i+=a,j+=b){
            auto it=changed.find({i+a,j+b});
            int post=it!=changed.end()?it->second:pre(i+a,j+b);
            if(pre(i,j)!=post)return 43;checks++;
        }
    }
    for(I u:onset)cout<<u<<" ";
    cout<<checks<<"\n"<<turns<<"\n";
    for(auto v:reads)cout<<char(v<10?'0'+v:'a'+v-10);
    cout<<"\n";for(auto v:novelty)cout<<v;
    cout<<"\n";
}
