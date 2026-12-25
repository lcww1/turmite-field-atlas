// Exhaustive literal check. Two independent 20,064-byte boards on stdin.
#include <array>
#include <iostream>
#include <map>
#include <stdexcept>
#include <cstring>
using namespace std;
constexpr int ix(int x,int y){return (y+76)*132+x+55;}
constexpr int keys[]={ix(48,1),ix(49,5),ix(49,49),ix(-31,49),ix(-33,48),ix(-43,47)};
struct Move {int dx,dy;};
constexpr Move delta[]={{0,1},{1,0},{0,-1},{-1,0}};
int main(){
 for(int sample=1;sample<=2;sample++){
  unsigned char board[20064],d[20064]; map<pair<int,int>,long> counts;
  if(!cin.read((char*)board,sizeof board))return 2;
  for(int id=0;id<1000000;id++){
   memcpy(d,board,sizeof d);
   int a=id,regular=1;
   for(int k=0;k<6;k++){
    int v=a%10;a/=10;d[keys[k]]=v;
    if(v==((k&1)?4:0))regular=0;
   }
   int x=44,y=0,h=2,n=0;
   do{
    if(x< -55||x>76||y< -76||y>75||n>=4096||(x==0&&y==0&&h==0))return 3;
    int j=ix(x,y),v=d[j];d[j]=(v+1)%10;
    h=(h+("RLLLLRRRRR"[v]=='L'?3:1))&3;
    x+=delta[h].dx;y+=delta[h].dy;n++;
   }while(x!=-45||y!=46||h!=3);
   ++counts[{n,regular}];
  }
  for(auto [k,v]:counts)cout<<sample<<','<<k.first<<','<<k.second<<','<<v<<'\n';
 }
 return 0;
}
