// Exhaust a fresh vertical cut within the horizontal strip 0 <= y <= 5.
#include <algorithm>
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

int main(int argc,char**argv){
    if(argc!=2)return 1;
    string w=argv[1];
    if(w.empty()||w.size()>8||w.find_first_not_of("LR")!=string::npos)return 1;
    unordered_set<string> states;
    vector<const string*> todo;
    auto add=[&](string z){
        while(z.size()&&z.back()==0)z.pop_back();
        auto [it,fresh]=states.insert(z);
        if(fresh)todo.push_back(&*it);
        if(todo.size()>2000000)throw runtime_error("state guard");
    };
    add("");
    size_t exits=0;
    int depth=0,duration=0;
    for(size_t i=0;i<todo.size();i++){
        for(int a:{1,3,5}){
            int t=0,x=0,y=a,dx=1,dy=0;
            string z=*todo[i];
            while(x>=0&&y>=0&&y<=5){
                if(++t>4096||x>=256)throw runtime_error("excursion guard");
                depth=max(depth,x);
                int j=6*x+y;
                if(j>=int(z.size()))z.resize(j+1);
                int sign=w[z[j]]=='L'?1:-1;
                z[j]=(z[j]+1)%w.size();
                int nx=-sign*dy;dy=sign*dx;dx=nx;
                x+=dx;y+=dy;
            }
            if(x<0){add(z);++exits;}
            duration=max(duration,t);
        }
    }
    cout<<w<<','<<states.size()<<','<<exits<<','<<depth<<','<<duration<<'\n';
}
