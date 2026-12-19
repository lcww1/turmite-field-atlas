// Second enumeration. Motion by turning Cartesian vectors. Pack the board in
// base 19, bottom row first. Count words by recursion on the productive graph.
#include <array>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <vector>
#include <unordered_map>
#include <algorithm>
using namespace std;
using Grid=array<int,8>;
const Grid pattern[4]={{10,8,5,4,10,6,5,4},{10,8,5,4,11,6,5,4},
                       {12,8,5,4,10,8,5,4},{12,8,5,4,13,10,4,4}};
struct Node{
    Grid board;int phase;
    vector<int> to,from;
    int terminals[4]{},directCalls=0,duration=0;
    int sums[4]{},colour=0;
    bool productive=false;
    int lengths[4]{};
};
uint64_t indexOf(Grid b,int stage){
    uint64_t i=stage;
    for(int v:b)i=i*19+v;
    return i;
}
struct Contact{int x,y,dx,dy;};
void paths(int i,vector<Node>& nodes){
    auto &a=nodes[i];
    assert(a.colour!=1);
    if(a.colour==2)return;
    a.colour=1;
    copy(a.terminals,a.terminals+4,a.sums);
    for(int j=0;j<int(a.to.size());++j){
        int k=a.to[j];
        if(!nodes[k].productive)continue;
        paths(k,nodes);
        const auto &b=nodes[k];
        for(int m=0;m<4;m++)a.sums[m]+=b.sums[m];
        a.directCalls=max(a.directCalls,1+b.directCalls);
        a.duration=max(a.duration,a.lengths[j]+b.duration);
    }
    a.colour=2;
}
void solve(int p){
    vector<Node> nodes;
    unordered_map<uint64_t,int> seen;
    auto insert=[&](Grid b,int stage){
        auto e=seen.emplace(indexOf(b,stage),int(nodes.size()));
        if(e.second)nodes.push_back(Node{b,stage});
        return e.first->second;
    };
    bool odd=p>=2;
    insert(pattern[p],0);
    for(int i=0;i<int(nodes.size());++i){
        int stage=nodes[i].phase;
        vector<Contact> starts;
        if(stage==1)starts.push_back({odd?1:2,0,0,1});
        else{
            // x=0 represents x-7. y=0 represents row -3.
            for(int x=0;x<4;x++)if((x+1+int(odd))%2==0)starts.push_back({x,1,0,-1});
            starts.push_back({0,odd?0:1,1,0});
        }
        for(auto a:starts){
            auto b=nodes[i].board;
            int t=0;
            while(a.x>=0&&a.x<4&&a.y>=0&&a.y<2){
                int &z=b[a.x+4*a.y];
                bool right=z==2||z==4||z==5||z==9;
                if(++z==19)z=0;
                swap(a.dx,a.dy);
                if(right)a.dy=-a.dy;else a.dx=-a.dx;
                a.x+=a.dx;a.y+=a.dy;
                assert(++t<1000);
            }
            if(a.x==4)continue;
            int target=stage?2:0;
            if(a.y==-1){
                if(stage==0){
                    if(a.x!=(odd?2:1))continue;
                    target=1;
                }else{
                    if(a.x!=(odd?2:3))continue;
                    Grid next{b[1],b[2],b[3],4,b[5],b[6],b[7],4};
                    for(int q=0;q<4;q++)if((q>=2)!=odd&&next==pattern[q]){
                        nodes[i].terminals[q]++;
                        nodes[i].productive=true;
                        nodes[i].directCalls=1;
                        nodes[i].duration=max(nodes[i].duration,t);
                    }
                    continue;
                }
            }
            int k=insert(b,target);
            nodes[i].lengths[nodes[i].to.size()]=t;
            nodes[i].to.push_back(k);
            nodes[k].from.push_back(i);
        }
    }
    vector<int> work;
    for(int i=0;i<int(nodes.size());i++)if(nodes[i].productive)work.push_back(i);
    for(int i=0;i<int(work.size());i++){
        for(int k:nodes[work[i]].from)if(!nodes[k].productive){
            nodes[k].productive=true;work.push_back(k);
        }
    }
    paths(0,nodes);
    for(auto& v:nodes)if(v.productive)assert(v.colour==2);
    printf("phase %d reachable %zu productive %zu calls %d moves %d destinations",
           p,nodes.size(),work.size(),nodes[0].directCalls,nodes[0].duration);
    for (auto n:nodes[0].sums)printf(" %d",n);
    puts("");
}
int main(){for(int i=0;i<4;i++)solve(i);}
