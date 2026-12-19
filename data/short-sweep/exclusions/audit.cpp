// LRLRRR from blank. Each entry holds the total number of departures.
// Demand-allocated 128 by 128 tiles, absolute east and north coordinates.
#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <map>
#include <string>
#include <utility>
#include <vector>

using namespace std;
using I = int64_t;
constexpr I B=128;
using Tile = vector<uint64_t>;
map<pair<I,I>,Tile> tiles;
I floorTile(I p) { return (p<0 ? p-(B-1) : p)/B; }

int main() {
  I x=0,y=0,u=0,v=1,t=0;
  const string rule="LRLRRR";
  for (auto stop : {100000LL,12676231656LL,12676237591LL,12676478447LL}) {
    while(t<stop) {
      I a=floorTile(x),b=floorTile(y);
      auto& cells=tiles.try_emplace({a,b},B*B,0).first->second;
      while(t<stop && x>=B*a && x<B*(a+1) && y>=B*b && y<B*(b+1)) {
        auto& n=cells[(y-b*B)*B+(x-a*B)];
        I sign=rule[(n++)%rule.size()]=='L'?1:-1;
        I old=u;
        u=-sign*v; v=sign*old;
        x+=u; y+=v; ++t;
      }
    }
    uint64_t total=0,paint=0;
    map<pair<I,I>,int> actual;
    for (auto const& [tile,counts] : tiles) {
      auto [a,b]=tile;
      for (I j=0;j<B*B;j++) {
        auto n=counts[j];
        total+=n;
        if(n%6==0)continue;
        ++paint;
        I i=a*B+j%B, k=b*B+j/B;
        if(i>=x-47)actual[{i,k}]=n%6;
      }
    }
    if(total!=uint64_t(t))return 1;
    cout<<t<<" head ("<<x<<","<<y<<") vector ("<<u<<","<<v<<") departures "<<total<<" nonzero "<<paint<<endl;
    if(t==100000 && (x!=0||y!=4||u!=0||v!=-1||paint!=2838))return 2;
    if(t==12676231656LL && (x!=1530||y!=914||u!=0||v!=-1))return 3;
    if(t<12676237591LL)continue;
    bool late=t==12676478447LL;
    if(x!=(late?1870:1552)||y!=(late?1057:951)||u!=1||v!=0)return 4;
    ifstream file(late?"q2-n107.txt":"q1-n1.txt");
    int dx,dy,h,r;
    if(!(file>>dx>>dy>>h>>r)||dx!=0||dy!=(late?20:21)||h!=3||r!=(late?290:79))return 5;
    string s;
    size_t expected=0;
    for(int j=0;j<r;j++){
      if(!(file>>s)||s.size()!=51)return 6;
      for(int col=0;col<51;col++){
        auto p=make_pair(x+3-col,y+dy-j);
        auto hit=actual.find(p);
        int c=hit==actual.end()?0:hit->second;
        if(c!=s[col]-'0')return 7;
        if(c){actual.erase(hit);++expected;}
      }
    }
    if(file>>s)return 8;
    cout<<"window "<<expected<<" matched nonzero cells, exterior "<<actual.size()<<" extra"<<endl;
    if(actual.size()!=(late?0:281226)||expected!=(late?11667:1696))return 9;
  }
  cout<<"PASS\n";
}
