// Fresh half-plane, horizontal arrivals at even heights.
// Exhaust all connected supports by adjoining earlier components on first contact.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>
#include <unordered_set>
#include <map>
#include <stdexcept>
#include <sstream>
using namespace std;
struct Cell {int x,y,c;};
struct Region {vector<Cell> cells; vector<int> entries;};
struct Placement {const Region* region;int y;};
using Places=map<pair<int,int>,vector<Placement>>;
struct Exhaust {
  static constexpr int W=2048,H=2048; // Guard only. Fail closed on contact.
  vector<int8_t> grid=vector<int8_t>(W*H,-1);
  bool bounded(int x,int y){return x>=0&&x<W&&y>=-H/2&&y<H/2;}
  int8_t& at(int x,int y){
    if(!bounded(x,y))throw runtime_error("spatial guard reached");
    return grid[x*H+y+H/2];
  }
  struct Site {int x,y;};
  vector<Site> footprint;
  vector<int> sequence;
  vector<vector<Region>> stages;
  vector<Places> library;
  unordered_set<string> keys;
  bool final;
  int longest,far,farthest,depth,limit;
  vector<int> farseq,longseq,highseq;
  uint64_t trials,win;
  string w;
  void show(const vector<int>& s){
    for(auto a:s)cerr<<a<<" ";
    cerr<<"0\n";
  }
  void mark(int x,int y,int c){
    footprint.push_back({x,y});
    at(x,y)=c;
  }
  void pop(size_t n){
    while(footprint.size()>n){
      auto [x,y]=footprint.back();footprint.pop_back();
      at(x,y)=-1;
    }
  }
  void save(int steps,int maxx,int maxy){
    ++win;
    if(steps>longest){longest=steps;longseq=sequence;}
    if(maxx>far){far=maxx;farseq=sequence;}
    if(maxy>farthest){farthest=maxy;highseq=sequence;}
    if(final)return;
    // Normalise by even translations and coalesce equal supports + colours.
    vector<Cell> c;
    c.reserve(footprint.size());
    int a=0;
    for(auto [x,y]:footprint){a=min(a,y);c.push_back({x,y,at(x,y)});}
    a&=~1;
    sort(c.begin(),c.end(),[](Cell p,Cell q){return p.x==q.x?p.y<q.y:p.x<q.x;});
    string key;key.reserve(c.size()*4);
    for(auto& v:c){
      v.y-=a;
      int n=v.c+8*v.x+(8*W)*v.y;
      key.push_back(n&255);key.push_back((n>>8)&255);key.push_back((n>>16)&255);key.push_back((n>>24)&255);
    }
    if(keys.insert(key).second){
      vector<int>s=sequence;s.push_back(0);for(auto& v:s)v-=a;
      stages.back().push_back({std::move(c),std::move(s)});
    }
  }
  void walk(int x,int y,int d,int t,int maxx,int maxy,int left){
    ++trials;
    size_t base=footprint.size();
    // Only changes to pre-existing sites need undoing.
    vector<Cell> undo;
    while(x>=0){
      if(t>=limit){
        cerr<<"step guard after "<<t<<" entries ";show(sequence);
        throw runtime_error("unknown continuation");
      }
      maxx=max(x,maxx);maxy=max(abs(y),maxy);
      auto &c=at(x,y);
      if(c<0){
        if(left){
          for(int j=left;j>=1;--j){
            auto it=library[j].find({x,y&1});
            if(it==library[j].end())continue;
            for(auto [p,b]:it->second){
              int shift=y-b;
              bool fit=true;
              for(auto v:p->cells)if(at(v.x,v.y+shift)>=0){fit=false;break;}
              if(!fit)continue;
              size_t m=footprint.size();
              for(auto v:p->cells)mark(v.x,v.y+shift,v.c);
              for(int h:p->entries)sequence.push_back(h+shift);
              walk(x,y,d,t,maxx,maxy,left-j);
              pop(m);
              sequence.resize(sequence.size()-j);
            }
          }
        }
        mark(x,y,0);
      }
      undo.push_back({x,y,c});
      d=(d+(w[c]=='L'?3:1))&3;
      c=(c+1)%w.size();
      static constexpr int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
      x+=dx[d];y+=dy[d];++t;
    }
    if(!left)save(t,maxx,maxy);
    while(!undo.empty()){auto c=undo.back();undo.pop_back();at(c.x,c.y)=c.c;}
    pop(base);
  }
  void solve(string rule,int count,int cap){
    w=rule;limit=cap;stages.reserve(count+1);stages.emplace_back();library.emplace_back();
    for(depth=1;depth<=count;depth++){
      final=(depth==count);
      longest=far=farthest=-1;trials=win=0;keys.clear();
      stages.emplace_back();library.emplace_back();
      walk(0,0,1,0,0,0,depth-1);
      size_t cells=0;
      for(auto &r:stages.back())for(auto v:r.cells){
        library.back()[{v.x,v.y&1}].push_back({&r,v.y});cells++;
      }
      cout<<w<<","<<depth<<","<<trials<<","<<win<<","<<(final?"":to_string(stages.back().size()))<<","<<(final?"":to_string(cells))<<","<<longest<<","<<far<<","<<farthest;
      for(auto a:{longseq,farseq,highseq}){
        cout<<",";
        for(auto v:a)cout<<v<<" ";
        cout<<0;
      }
      cout<<endl;
    }
  }
};
int main(int argc,char**argv){
  if(argc!=4||string(argv[1]).size()>5||string(argv[1]).empty()||string(argv[1]).find_first_not_of("LR")!=string::npos)return 2;
  try{Exhaust q;q.solve(argv[1],stoi(argv[2]),stoi(argv[3]));}
  catch(exception&e){cerr<<e.what()<<endl;return 1;}
}
