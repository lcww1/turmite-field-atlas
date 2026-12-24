// Exhaustive lower bound for the second shift in the y=3 experiment.
// A set of *initial* digits at each cell is a superset of the possibilities
// inside any larger window. Keep each surviving product of sets separately.
// No maximum length or width is imposed on a detour outside the rectangle.
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <set>
using namespace std;
using Bits = uint64_t;
using Box = array<unsigned short,21>; // x=-3..3 and y=0..2
constexpr int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
constexpr int site(int x,int y){return 7*y+3+x;}
struct Search {
 int west,east,style,last;
 Box digits{},visits{};
 set<Box> out;
 Bits nodes=0;
 Search(int w,int e,int s,int t):west(w),east(e),style(s),last(t){}
 void record(){
   Box initial{};
   for(int j=0;j<21;j++){
     int n=visits[j]%10;
     initial[j]=((digits[j]>>n)|(digits[j]<<(10-n)))&1023;
   }
   out.insert(initial);
 }
 // k counts completed trips. Each required entry is unique on its trip.
 // On later trips the very first top entry must be at x=3. We need not
 // follow it to its landing when checking a necessary condition.
 void visit(int k,int x,int y,int h,Bits seen,bool entered){
   ++nodes;
   if(y==3){
     if(entered)return;
     if(k>=12){
       if(x==3)record();
       return;
     }
     if(x!=(k<6?-1:1))return;
     int landing=(k<6?-2:-4);
     if(k==5 && style==0)landing-=2;
     if(k==11 && style!=2)landing-=2;
     visit(k,landing,2,2,seen,true);
     return;
   }
   if(x<west||x>east||y<0){
     // In the narrowest box an east exit could reach the shifted inlet.
     // Also allow the trip to continue without touching the strip.
     if(k>=12&&x>east&&east<3)record();
     if((entered||k>=12)&&k+1<last)visit(k+1,0,0,0,0,false);
     if(y<0)return;
     int edge=x<west?west:east;
     for(int v=0;v<=2;v++)if((edge+v+4)%2==1)
       visit(k,edge,v,x<west?1:3,seen,entered);
     return;
   }
   int j=site(x,y);
   Bits mask=1ULL<<(2*j+h/2);
   if(seen&mask)return;
   auto old=digits[j];
   bool second=seen&(3ULL<<(2*j));
   for(int turn:{3,1}){
     unsigned m=old & (turn==3?30:993);
     // A second read has even digit because the first had odd digit.
     // This is the necessary condition proved in PairMoves.doubled.
     if(second)m &= 341;
     if(!m)continue;
     digits[j]=((m<<1)&1023)|(m>>9);
     ++visits[j];
     int dir=(h+turn)%4;
     visit(k,x+dx[dir],y+dy[dir],dir,seen|mask,entered);
     --visits[j];
   }
   digits[j]=old;
 }
 void run(const set<Box>& starts){
   for(const auto& start:starts){
     digits=start;
     visit(0,0,0,0,0,false);
   }
   cout<<west<<','<<east<<','<<style<<','<<last<<','<<starts.size()<<','<<nodes<<','<<out.size()<<endl;
 }
};

int main(){
 Box all{};all.fill(1023);
 cout<<"west,east,style,last_trip,input_boxes,nodes,surviving_boxes\n";
 // Style 2 is standard. Style 1 also lands at -6 after passage 12.
 // Both are west of the box then. Style 0 also lands at -4 on passage 6.
 // First run a narrow window. All landings are west of it.
 // Generate a separate mask set for each depth.
 for(int kind:{2,0}){
   int through = kind==0 ? 22 : 20;
   Search a(-1,2,kind,through);a.run({all});
   Search b(-2,3,kind,through);b.run(a.out);
   Search c(-3,3,kind,through);c.run(b.out);
   if(!c.out.empty())return 1;
 }
 return 0;
}
