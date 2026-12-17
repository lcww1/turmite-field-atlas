// Replay from blank without skipping any steps. Require supplied entry clocks.
// Precompute both fixed read streams. Accumulate the middle projection directly.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>
#include <stdexcept>
#include <iostream>
#include <algorithm>
#include <array>
using namespace std;
using I=long long;
using U=unsigned char;
void check(bool p,const char*s){if(!p)throw runtime_error(s);}
struct Pattern{
 vector<U> begin,climb,top,bottom;
 int expect[44][103];
 vector<pair<int,int>> need;
 void read(bool mask=true){
  for(auto v:{&begin,&climb,&top,&bottom}){
   string text;cin>>text;
   for(size_t i=0;i<text.size();i+=2)v->push_back(stoi(text.substr(i,2),nullptr,16));
  }
  if(!mask)return;
  int n;cin>>n;check(n>1000&&n<2000,"mask");
  for(int i=0;i<n;i++){
   int u,v,c;cin>>u>>v>>c;
   check(-43<=u&&u<=-4&&v<=10&&v>=-92,"mask extent");
   expect[-u][v+92]=c;need.emplace_back(-u,v+92);
  }
 }
};
int main(int argc,char**argv){
 check(argc==2,"supply entries csv");
 FILE *fp=fopen(argv[1],"r");check(fp,"open");
 char unused[200];check(fgets(unused,200,fp),"header");
 Pattern pat[2]{}; for(auto &p:pat)p.read();
 Pattern gates[6]{}; for(auto &p:gates)p.read(false);
 string w="LLRLRRLLLRLLLLLLLLL";
 unsigned next[21]={},turn[21]={};
 for(int i=0;i<=19;i++){next[i]=i%19+1;turn[i]=w[i%19]=='L'?3:1;}
 constexpr I W=131072LL,H=W/2;
 U*g=(U*)calloc(W*65536,1);
 check(g,"alloc");
 int x=0,y=0,d=2;
 I area=0,t=0;
 vector<U> front,observed;
 int creep=0;
 puts("x,front_bad,tail_bad,rightmost_delta,contact_mismatches,new_sites,triple_ok,triple_offset,interior_length,max_label,F_minus,N_minus,lead_bad,bottom_bad,entry_failed,exit_failed,side_margin,top_margin,base_margin,discoveries,inside");
 for(int i=0;;i++){
  int X,Y,D; I T,A;
  int z=fscanf(fp,"%d,%lld,%d,%lld,%d",&X,&T,&Y,&A,&D);
  if(z==EOF)break;
  check(z==5&&X==i+1&&T>t&&T-t<100000000,"clock");
  int p=i%2,run=int(T-t);
  auto &m=pat[p];
  int left=i<140?0:8*i-40+70*p;
  int right=i<140?run:run-157-9*p;
  check(left<right,"length");
  auto add=[&](auto &v){front.insert(front.end(),v.begin(),v.end());};
  front.clear();
  if(i>=140){
   add(m.begin);for(int k=(i-140)/2;k>0;--k)add(m.climb);add(m.top);
   check(int(front.size())==left&&int(m.bottom.size())==run-right,"pieces");
  }
  auto &g6=gates[(i+4)%6];
  int ahead=i<140?0:left-int(m.top.size())+int(g6.top.size());
  int back=i<140?run:run-181;check(ahead>=left&&ahead<back&&back<=right,"cuts");
  check(i<140||(g6.begin==m.begin&&g6.climb==m.climb&&g6.bottom.size()==181),"gates");
  int upper=1000000,lower=1000000,edge=1000000,discover=0;
  bool entry=false,exit6=false;
  int cnt[44][103]={};
  int bound=-100000, virgin=0, at=-1, high=0;
  int fmin=1000000,nmin=1000000;
  bool triple=true;
  observed.resize(run);
  for(int k=0;k<run;k++){
   check(-1000<x&&x<=i&&abs(y)<=64000,"coordinate or earlier arrival");
   U&cell=g[(x+1024)*W+H+y];unsigned old=cell;
   observed[k]=old;
   if(k>=left&&k<right){
    if(k==ahead)entry=(x==i-6&&y==i-92&&d==2);
    if(k==back)exit6=(x==i-10&&y==16-i&&d==2);
    if(k>=ahead&&k<back) {
     upper=min(upper,i-92-y);lower=min(lower,y+i-17);edge=min(edge,i-4-x);
     discover+=old==0;
    }
    int u=x-i,v=y>0?y-i:y+i;
    bound=max(bound,u);high=max(high,int(old));
    fmin=min(fmin,x-y);nmin=min(nmin,x+y);
    if(u<=-4&&u>=-43&&v>=-92&&v<=10)cnt[-u][v+92]++;
    if(old==0){
     if(virgin==0){at=k;triple=u==-18&&y-i==-87&&d==1;}
     else if(virgin==1)triple=triple&&k==at+1&&u==-18&&y-i==-86&&d==0;
     else if(virgin==2)triple=triple&&k==at+2&&u==-19&&y-i==-86&&d==3;
     else triple=false;
     virgin++;
    }
   }
   area+=!old;
   cell=next[old];d=(d+turn[old])&3;
   x+=(d==1)-(d==3);y+=(d==0)-(d==2);
  }
  check(x==X&&y==Y&&d==D&&area+1==A,"entry mismatch");
  t=T;
  if(i>=140){
   int bad=0,first=0,last=0;
   for(int j=0;j<left;j++)first+=observed[j]!=front[j];
   for(int j=right;j<run;j++)last+=observed[j]!=m.bottom[j-right];
   for(auto [u,v]:m.need)bad+=cnt[u][v]!=m.expect[u][v];
   triple=triple&&virgin==3;
   int joint=left-int(m.top.size());
   int L=0,R=0;
   for(int j=0;j<joint;j++)L+=observed[j]!=front[j];
   for(int j=joint;j<ahead;j++)L+=observed[j]!=g6.top[j-joint];
   for(int j=back;j<run;j++)R+=observed[j]!=g6.bottom[j-back];
   printf("%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d\n",i,first,last,bound,bad,virgin,int(triple),at-left,right-left,high,fmin,nmin,L,R,!entry,!exit6,edge,upper,lower,discover,back-ahead);
   creep++;
  }
  if(i%5000==0)fflush(stdout);
 }
 fprintf(stderr,"%d intervals from column 140, t=%lld area=%lld\n",creep,t,area+1);
 fclose(fp);free(g);
}

