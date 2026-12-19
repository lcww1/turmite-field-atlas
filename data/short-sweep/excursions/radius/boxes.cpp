// Reachable exit colourings. A missing colour is treated as blank.
#include <algorithm>
#include <cstdlib>
#include <deque>
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

struct Tile { int x,y,c; bool live; };
int main(int argc,char **argv){
    if (argc!=3) return 1;
    string word=argv[1];
    const int r=stoi(argv[2]);
    if (r<1 || r>12 || word.empty() || word.size()>8 || word.find_first_not_of("LR")!=string::npos)
        return 1;
    auto near=[&](int a,int b){ return max(abs(a),abs(b))<=r; };
    unordered_set<string> seen;
    deque<const string*> queue;
    auto add=[&](const string &key){
        auto [it,fresh]=seen.insert(key);
        if(fresh) queue.push_back(&*it);
        if(seen.size()>16000000){ cerr<<"state budget exhausted\n"; exit(2); }
    };
    add("");
    vector<Tile> tiles;
    string key;
    long long exits=0,alarms=0;
    int depth=0,latest=0;
    while(!queue.empty()){
        const string &s=*queue.front(); queue.pop_front();
        for(int b=1-2*r;b<2*r;b+=2){
            if(s.empty() && b!=1) continue;
            tiles.clear();
            for(int x=0;x<r;x++){
                for(int y=-r;y<=r;y++){
                    int i=x*(2*r+1)+r+y;
                    if(i<int(s.size()) && s[i] && near(x,y-b))
                        tiles.push_back({x,y-b,s[i],true});
                }
            }
            if(!s.empty() && tiles.empty()) continue;
            int x=0,y=0,dx=1,dy=0,t=0;
            for(;;){
                if(t>=4096){ cerr<<"excursion guard reached\n"; return 3; }
                depth=max(depth,x); latest=max(latest,t);
                auto it=find_if(tiles.begin(),tiles.end(),[&](Tile a){return a.x==x && a.y==y;});
                if(it!=tiles.end() && !it->live){ ++alarms; break; }
                int c=0;
                if(it!=tiles.end()){ c=it->c; tiles.erase(it); }
                if(c+1<int(word.size())) tiles.push_back({x,y,c+1,true});
                int k=word[c]=='L'?1:-1;
                int u=-k*dy,v=k*dx;
                dx=u; dy=v; x+=dx; y+=dy; ++t;
                for(auto &a:tiles)
                    if(!near(x-a.x,y-a.y)) a.live=false;
                if(x>=0) continue;
                ++exits;
                key.clear();
                for(auto a:tiles){
                    if(!a.live) continue;
                    int i=a.x*(2*r+1)+r+(a.y-y);
                    if(i>=int(key.size())) key.resize(i+1);
                    key[i]=char(a.c);
                }
                add(key);
                break;
            }
        }
    }
    cout<<word<<','<<r<<','<<seen.size()<<','<<exits<<','<<alarms<<','<<depth<<','<<latest<<'\n';
}
