// A four-cell necessary test for the high G flow. Adjacent V G U B form a left loop.
// Free incoming edges outside the loop. Never insert a departure during a forced trip.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <map>
#include <string>
#include <unordered_set>
using namespace std;
using State=array<int,7>;
int m,cap;unordered_set<uint64_t> seen;
map<array<int,3>,pair<int,string>> best;
string word;
void visit(State s,int i,bool inside);
void push(State s){
    uint64_t k=0;
    for(int a:s){assert(a<256);k=k*256+a;}
    if(!seen.insert(k).second)return;
    auto [g,u,b,v,e,f,south]=s;
    if(g==2*m+4&&e==m+1&&south==m+1&&(f==m-1||f==m+1||f==m+3)){
        assert(v==2*m+4||v==2*m+6);
        auto& r=best[{f,u,v}];
        if(!r.first||b<r.first)r={b,word};
    }
    for(int i=0;i<4;i++){
        word.push_back("GUBV"[i]);visit(s,i,false);word.pop_back();
    }
}
void visit(State s,int i,bool inside){
    int r=s[i];
    if(i==2&&r==cap){
        // Once the forced prefix is exhausted at B, give B any turn.
        if(inside) push(s); // right ends the trip
        visit(s,3,true);    // an internal left or an external right
        return;
    }
    if(i==0&&r>=2*m+4)return;
    if((i==1||i==3)&&r>=2*m+6)return;
    bool right=r%(m+2)==m;
    if(i==0&&!inside&&(right||++s[4]>m+1))return;
    if(i==3&&!inside&&++s[6]>m+1)return;
    s[i]++;
    bool further=inside!=right;
    if(i==1&&!further&&++s[5]>m+3)return;
    if(further)visit(s,(i+1)&3,true);
    else push(s);
}
int main(int argc,char** argv){
    m=stoi(argv[1])-2;cap=6*(m+2)-3;assert(m>=3&&cap<256);
    push({});
    cerr<<m+2<<" "<<seen.size()<<endl;
    for(auto [k,z]:best)cout<<m+2<<","<<k[0]<<","<<k[1]<<","<<k[2]<<","<<z.first<<","<<z.second<<"\n";
}
