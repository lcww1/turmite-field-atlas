// Independent additive certificate. Build with c++ -O3 -std=c++17.
// Arguments WORD P EAST NORTH PATH POSE FULL. Feed the trace CSV on stdin.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using I=long long;
struct Event{int x,y,h,c;};
void check(bool ok,const char *msg){if(!ok)throw runtime_error(msg);}
int main(int argc,char **v)try{
    check(argc==8,"arguments");
    string rule=v[1];int m=rule.size(),p=stoi(v[2]),a=stoi(v[3]),b=stoi(v[4]);
    I path=stoll(v[5]),pose=stoll(v[6]),full=stoll(v[7]),start=path-1;
    check(path>0 && path<=pose && pose<=full && full-path<p && (a||b) && p>=1 && p<=65536,"range");
    constexpr int W=65536,C=W/2;
    constexpr int step[4]={W,1,-W,-1};
    vector<unsigned char> turn(m),next(m);
    for(int i=0;i<m;i++){turn[i]=rule[i]=='L'?3:1;next[i]=(i+1)%m;}
    auto *board=(unsigned char*)calloc(size_t(W)*W,1);
    check(board,"memory");
    int h=0;I z=I(C)*W+C;
    for(I t=0;t<start;){
        int k=int(min({512LL,start-t,I(z%W),I(W-1-z%W),I(z/W),I(W-1-z/W)}));
        check(k>0,"blank guard");
        t+=k;
        while(k--){
            const auto c=board[z];
            board[z]=next[c];h=(h+turn[c])%4;z+=step[h];
        }
    }
    vector<Event> trace;
    for(I t=start;t<full;t++){
        int x=z%W-C,y=z/W-C,c=board[z];
        check(abs(x)<C-1 && abs(y)<C-1,"prefix edge");
        trace.push_back({x,y,h,c});
        board[z]=next[c];h=(h+turn[c])%4;z+=step[h];
    }
    // Freeze B at full onset. Reconstruct one trace from B and local counts.
    auto *hits=(uint32_t*)calloc(size_t(W)*W,sizeof(uint32_t));
    check(hits,"count plane");
    string header;getline(cin,header);
    check(header=="phase,x,y,incoming_heading,read","header");
    int begin=trace.size(),heading=h; I first=z;
    for(int i=0;i<p;i++){
        int x=z%W-C,y=z/W-C;
        check(abs(x)<C-1 && abs(y)<C-1,"trace edge");
        int c=(board[z]+hits[z]++)%m;
        int j,u,r,d,s;
        check(scanf("%d,%d,%d,%d,%d",&j,&u,&r,&d,&s)==5 && j==i && u==x && r==y && d==h && s==c,"trace");
        trace.push_back({x,y,h,c});
        h=(h+turn[c])%4;z+=step[h];
    }
    check(h==heading && z%W-first%W==a && z/W-first/W==b,"pose transport");
    for(int q=1;q<p;++q)if(p%q==0){
        bool mismatch=false;
        for(int i=q;i<p;i++)if(trace[begin+i].h!=trace[begin+i%q].h){mismatch=true;break;}
        check(mismatch,"imprimitive");
    }
    // At phase i in copy k, prior complete copies have contributed exactly
    // sum_{d=1..k} hits[v_i + d D]. Within-copy hits are the same as at k=0.
    int far=0;I tests=0;
    for(int i=0;i<p;i++){
        Event e=trace[begin+i];
        I v0=I(e.y+C)*W+e.x+C;
        int total=0,k=0;
        while(true){
            ++k;e.x+=a;e.y+=b;
            bool outside=e.x< -C||e.x>=C||e.y< -C||e.y>=C;
            I cell=outside?0:I(e.y+C)*W+e.x+C;
            if(!outside)total=(total+hits[cell])%m;
            check(((outside?0:board[cell])+total)%m==board[v0],"future symbol");
            ++tests;
            if(outside)break;
        }
        far=max(far,k);
    }
    // Check both sides of each reported onset directly, with no undo loop.
    for(int i=0;i<begin;i++){
        auto e=trace[i],f=trace[i+p];
        bool position=f.x-e.x==a && f.y-e.y==b;
        bool orientation=position && f.h==e.h;
        bool entire=orientation && f.c==e.c;
        for(auto [t,eq]:{pair<I,bool>(path,position),{pose,orientation},{full,entire}}){
            if(i+start>=t)check(eq,"too early");
            if(i+start==t-1)check(!eq,"too late");
        }
    }
    cout<<rule<<','<<p<<','<<tests<<','<<far<<",pass\n";
    free(board);free(hits);return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
