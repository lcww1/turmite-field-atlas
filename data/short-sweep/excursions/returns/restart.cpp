// Cross-check by restarting the last excursion on every proposed overlay.
// Each board starts from zero and uses a generation stamp, never rollback.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <limits>
#include <stdexcept>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;
void ensure(bool ok){if(!ok)throw runtime_error("guard");}
struct Plane{
  // packed position 256*x + (128+y)
  uint32_t version=0;
  uint32_t seen[65536]={};
  unsigned char value[65536]={};
  vector<int> used;
  void clear(){ensure(++version!=0);used.clear();}
  bool has(int p)const{return seen[p]==version;}
  void set(int p,int c){used.push_back(p);seen[p]=version;value[p]=c;}
  string key(){
    int low=128;
    for(int p:used)low=min(low,p&254);
    sort(used.begin(),used.end());
    string k;k.reserve(used.size()*3);
    for(int p:used){k+=char(p>>8);k+=char((p&255)-low);k+=char(value[p]);}
    return k;
  }
};
struct Group{
  unordered_set<string> count;
  vector<const string*> layout;
  vector<vector<uint32_t>> pins;
  void index(){
    pins.resize(512);
    for(auto &key:count){
      ensure(layout.size()<16777216);
      uint32_t idx=layout.size();layout.push_back(&key);
      for(size_t i=0;i<key.size(); i+=3){
        unsigned x=uint8_t(key[i]),h=uint8_t(key[i+1]);
        pins[2*x+(h&1)].push_back((idx<<8)|h);
      }
    }
  }
};
struct Overlay{const string* s;int adjust;};
struct Search{
  string rule;
  int bound,cost,reach,age,extent;
  vector<Plane> boards;
  vector<Group> groups;
  vector<Overlay> stack;
  uint64_t tests,complete;
  Search(string word,int k):rule(word),bound(k),boards(k+1),groups(k+1){}
  static int pos(const string& s,size_t k,int offset){
    int row=uint8_t(s[k+1])+offset;
    ensure(row>=0 && row<256);
    return uint8_t(s[k])*256+row;
  }
  void go(int paid,int skip){
    ++tests;
    Plane& a=boards[paid];a.clear();
    for(auto b:stack)
      for(size_t j=0;j<b.s->size();j+=3)
        a.set(pos(*b.s,j,b.adjust),(*b.s)[j+2]);
    int x=0,y=0,u=1,v=0,t=0,top=0,deep=0;
    while(x>=0){
      ensure(x<256 && -128<=y && y<128 && t<1000000);
      int p=256*x+128+y;
      deep=max(x,deep);top=max(top,max(y,-y));
      if(!a.has(p)){
        if(t>=skip){
          for(int j=1;j+paid<=cost;j++){
            Group& g=groups[j];
            for(uint32_t anchor:g.pins[2*x+(p&1)]){
              auto& s=*g.layout[anchor>>8];
              int offset=128+y-(anchor&255);
              bool free=true;
              for(size_t k=0;k<s.size();k+=3)
                if(a.has(pos(s,k,offset))){free=false;break;}
              if(!free)continue;
              stack.push_back({&s,offset});
              go(paid+j,t+1);stack.pop_back();
            }
          }
        }
        a.set(p,0);
      }
      int sign=rule[a.value[p]]=='L'?1:-1;
      a.value[p]=(a.value[p]+1)%rule.size();
      int next=-sign*v;v=sign*u;u=next;
      x+=u;y+=v;++t;
    }
    if(paid==cost){
      ++complete;
      reach=max(reach,deep);age=max(age,t);extent=max(extent,top);
      if(cost<bound)groups[cost].count.insert(a.key());
    }
  }
  void run(){
    for(cost=1;cost<=bound;cost++){
      reach=age=extent=0;complete=tests=0;
      go(1,0);
      auto& g=groups[cost];g.index();
      uint64_t mass=0;for(auto v:g.layout)mass+=v->size()/3;
      cout<<rule<<","<<cost<<","<<tests<<","<<complete<<",";
      if(cost<bound)cout<<g.layout.size()<<","<<mass;else cout<<",";
      cout<<","<<age<<","<<reach<<","<<extent<<endl;
    }
  }
};
int main(int argc,char**argv){
  ensure(argc==3);
  string w=argv[1];
  ensure(!w.empty()&&w.size()<=5&&w.find_first_not_of("LR")==string::npos);
  int depth=stoi(argv[2]);ensure(depth>0&&depth<=32); Search s(w,depth); s.run();
}
