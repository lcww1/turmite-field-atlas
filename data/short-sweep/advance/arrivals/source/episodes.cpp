// Over-approximate a finite window by arbitrary excursions starting at any
// incoming edge and ending at the first exit. A negative is issued ONLY when
// the resulting state graph has closed with no exit at the proposed site.
#include <algorithm>
#include <array>
#include <cassert>
#include <iostream>
#include <fstream>
#include <sstream>
#include <vector>
#include <unordered_set>
#include <map>
#include <string>
using namespace std;
using U=unsigned long long;
constexpr int K=2048;
constexpr int jump[]={K,1,-K,-1};
int id(int x,int y){return K*(y+1024)+1024+x;}
int odd(int z){return (z%K+z/K)%2;}
int main(int argc,char**argv){
    int N=stoi(argv[1]);
    assert(N==18||N==23);
    string w=N==18?"LLRLRRLLLLLLLLLLLR":"LRLLLLLLLLLLLLLLLLLLLRL";
    assert(w.size()==N);
    string name=N==18?"work/slow.start":"work/initial";
    vector<int> g(K*K,-1),tag(K*K,-1);
    ifstream in(name);
    int n,x,y,h;
    U s,t,v;
    if(N==18)in>>t>>n>>x>>y>>h;else in>>s>>t>>x>>y>>h>>n;
    int start=id(x,y);
    for(int j=0;j<n;j++){in>>x>>y>>v;assert(in&&g[id(x,y)]<0);g[id(x,y)]=v%N;}
    ifstream test("output/further.csv");
    string text;getline(test,text);
    cout<<"length,x,y,retained_by_pin,depth,patch,states,status\n";
    while(getline(test,text)){
        for(auto& c:text)if(c==',')c=' ';
        int a,r,keep;U time;string side;
        istringstream row(text);
        row>>a>>time>>r>>x>>y>>side>>keep;
        assert(row);
        if(a!=N||r!=9)continue;
        int goal=id(x,y);
        assert(g[goal]==-1);
        vector<int> cells;
        vector<int> frontier{goal};
        int state_count=0;
        for(int depth=1;depth<=6;depth++){
            vector<int> next;
            for(int v:frontier)for(int d:{odd(v),odd(v)+2}){
                int z=v-jump[d];
                if(g[z]>=0&&tag[z]<0){
                    tag[z]=int(cells.size());cells.push_back(z);next.push_back(z);
                }
            }
            frontier=next;
            if(cells.size()>13)break;
            vector<pair<int,int>> gates;
            for(int p:cells){
                for(int d:{odd(p),odd(p)+2}){
                    int z=p-jump[d];
                    if((g[z]>=0&&tag[z]<0)||(p==start&&h==d))gates.emplace_back(p,d);
                }
            }
            // Base N at most 23^13, within uint64.
            U base[14]={1},initial=0;
            for(int k=0;k<int(cells.size());k++){
                initial+=g[cells[k]]*base[k];base[k+1]=N*base[k];
            }
            vector<U> queue{initial};
            unordered_set<U> visited{initial};
            string label="excluded";
            for(int j=0;j<int(queue.size())&&label=="excluded";j++){
                for(auto [p,d]:gates){
                    U c=queue[j];
                    int limit=0;
                    do{
                        U digit=base[tag[p]];
                        int q=int((c/digit)%N);
                        if(q+1==N)c-=digit*(N-1);else c+=digit;
                        d=(d+(w[q]=='R'?1:3))%4;
                        p+=jump[d];
                        if(++limit>512){label="open";break;}
                    }while(tag[p]>=0);
                    if(p==goal){label="possible";break;}
                    if(g[p]>=0&&visited.insert(c).second)queue.push_back(c);
                    if(queue.size()>25000){label="open";break;}
                }
            }
            state_count=int(queue.size());
            cout<<N<<','<<x<<','<<y<<','<<keep<<','<<depth<<','<<cells.size()<<','<<state_count<<','<<label<<'\n';
            if(label=="excluded"||next.empty())break;
        }
        for(int p:cells)tag[p]=-1;
    }
}
