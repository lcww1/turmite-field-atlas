#include <cstdlib>
// R-first physical walker, no torus. Snapshots use the Ryzen count/last layout.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <stdexcept>
using namespace std;
using U=uint64_t;
struct Site {U count=0,last=0;};
static_assert(sizeof(Site)==16);
constexpr int S=514,C=257,H=C*S+C;
Site grid[S*S];
uint8_t val[S*S],stepcode[16];
void check(bool b){if(!b)throw runtime_error("invariant");}
int main(int argc,char**argv){
 check(argc==9);
 string w=argv[1], prefix=argv[2];U stop=stoull(argv[3]);
 check(w=="RLLLLRRRRR");
 auto encode=[&](unsigned c){return c|16|(w[c]=='L'?128:0);};
 for(int c=0;c<(int)w.size();c++)stepcode[c]=encode((c+1)%w.size());
 int p=H,side=1,lo=0,hi=0,bot=0,top=0,visited=1,f=0;
 U t=0,homes=0,first=0,last=0;
 val[p]=16;
 ofstream snap(prefix+".bin",ios::binary),out(prefix+".csv");
 check(snap.good()&&out.good());
 {
  int x,y,h;U off,len;
  ifstream header(argv[4]); ifstream src(argv[5],ios::binary);
  check(bool(header>>t>>side>>x>>y>>h>>lo>>hi>>bot>>top>>visited>>off>>len));
  check(h%2==0&&t%4==0&&lo>=-256&&hi<=255&&bot>=-256&&top<=255);
  check(len==16ULL*(hi-lo+1)*(top-bot+1));
  p=H+y*S+x;f=h?128:0;val[H]=0;src.seekg(off);
  for(int v=bot;v<=top;v++)for(int u=lo;u<=hi;u++){
   int j=H+v*S+u;
   src.read((char*)&grid[j],16);check(src.good());
   if(grid[j].count||p==j)val[j]=encode(grid[j].count%w.size());
  }
 }
 out<<"kind,t,side,x,y,h,west,east,south,north,visited,off,len,homes,first,last\n";
 auto save=[&](U clock,int heading,char kind){
  U sum=0,off=snap.tellp();int vis=0;
  for(int y=bot;y<=top;y++){
   for(int x=lo;x<=hi;x++){
    int j=H+y*S+x;auto v=grid[j];sum+=v.count;
    check((v.count==0)==(v.last==0)&&v.last<=clock);
    bool seen=v.count||p==j;
    check(seen?(val[j]&~32)==encode(v.count%w.size()):!(val[j]&~32));vis+=seen;
   }
   snap.write((char*)&grid[H+y*S+lo],(hi-lo+1)*16);
  }
  check(vis==visited&&sum==clock&&side==1+max(hi-lo,top-bot));
  snap.flush();
  out<<kind<<','<<clock<<','<<side<<','<<p%S-C<<','<<p/S-C<<','<<heading<<','<<lo<<','<<hi<<','<<bot<<','<<top<<','<<visited<<','<<off<<','<<U(snap.tellp())-off<<','<<homes<<','<<first<<','<<last<<endl;
  check(out.good()&&snap.good());
 };
 auto landing=[&](U clock,int heading){
  int x=p%S-C,y=p/S-C;
  check(x>=-256&&x<=255&&y>=-256&&y<=255);
  val[p]=16;visited++;lo=min(lo,x);hi=max(hi,x);bot=min(bot,y);top=max(top,y);
  int a=max(hi-lo,top-bot)+1;
  if(a!=side){
   check(a==side+1);side=a;
   save(clock,heading,'E');homes=first=last=0;
  }
 };
 check(t<stop&&stop%4==0);
 #ifndef CALIBRATION
 check(t==44000000000000ULL && p==H && f==0);homes=0;first=last=44000000000000ULL;
 #endif
 save(t,2*(f>>7),'I');
 #ifdef CALIBRATION
 check(t==13120000000000ULL);last=13120000000000ULL;
 #else
 check(t==44000000000000ULL);last=44000000000000ULL;
 #endif
 // Bit 5 is instrumentation only. Keep the tag until all matching tests have fired.
 static unsigned watch[S*S];
 unsigned fired=0;
 constexpr unsigned ARC=1u<<16, FORECAST=1u<<17, STRIP=1u<<18, CHANGE=1u<<19;
 ifstream flags(argv[6]); int xx,yy; unsigned tag;
 check(flags.good());
 while(flags>>xx>>yy>>tag){
   check(abs(xx)<200&&abs(yy)<200&&tag>0&&tag<CHANGE);
   int k=H+xx+S*yy;watch[k]=tag; val[k]|=32;
 }
 check(flags.eof()&&watch[H]==0);
 ofstream log(prefix+".events");
 check(log.good());
 log<<"event,t,x,y,h,before,after,last_home"<<endl;
 // A sparse trigger only. The live colours, headings and clocks are never
 // overwritten by the forecast. Each trial is flushed before the first
 // physical step from the sampled square.
 constexpr unsigned SHELL=1u<<20, ZONE=(1u<<10)|(1u<<11)|(1u<<12);
 for(int y=-40;y<=39;y++)for(int x=-39;x<=39;x++)
   if(max({abs(x),y,-1-y})==39){int k=H+S*y+x;watch[k]|=SHELL;val[k]|=32;}
 ofstream trials(prefix+".trials"), images(prefix+".images",ios::binary);
 trials<<"type,home,t,x,y,h,offset";
 for(string prefix:{"base","current"}){
    trials<<','<<prefix<<"_return";
    for(int l=13;l>=11;--l)for(string k:{"t","x","y","h"})trials<<','<<prefix<<l<<"_"<<k;
 }
 trials<<endl;
 U observed=~U(0),previous_clock=~U(0);
 constexpr int stepd[]={S,1,-S,-1};
 auto predict=[&](U clock,int head){
   static unsigned char cur[S*S],base[S*S];
   copy(val,val+S*S,cur);
   for(int j=0;j<S*S;j++)cur[j]&=15;
   U off=images.tellp();
   for(int y=-76;y<=75;y++)images.write((char*)&cur[H+y*S-55],132);
   images.flush();check(images.good());
   copy(cur,cur+S*S,base);
   int a=p,d=head;
   bool valid=last&&clock>=last&&clock-last<=200000;
   if(valid){
     for(U t1=clock;t1>last;t1--){
       a-=stepd[d];check(a>=S&&a<S*S-S);
       int c=base[a]=(base[a]+9)%10;
       d=(d+(w[c]=='R'?3:1))&3;
     }
     valid=(a==H&&d==0);
   }
   auto trace=[&](bool reset){
     int u=reset?H:p,h=reset?0:head;
     int k=0;bool finished=false,passed=!reset;
     const auto*field=reset?base:cur;
     struct Hit {long long time=-1;int x=0,y=0,h=-1;};
     Hit entry[3];
     if(!reset||valid)for(;k<200000;){
       if(reset&&U(k)==clock-last)passed=(u==p&&h==head);
       if(u<S||u>=S*S-S||u%S==0||u%S==S-1)break;
       h=(h+(w[field[u]]=='R'?1:3))&3;u+=stepd[h];++k;
       int x=u%S-C,y=u/S-C;
       int l=1+min({x+55,76-x,y+76,75-y});
       if(l>=11&&l<=13&&entry[l-11].time<0)entry[l-11]={static_cast<long long>((reset?last:clock)+k),x,y,h};
       if(u==H&&h==0){finished=true;break;}
     }
     trials<<','<<(finished&&passed?static_cast<long long>((reset?last:clock)+k):-1);
     for(int i=2;i>=0;--i){auto v=entry[i];trials<<','<<v.time<<','<<v.x<<','<<v.y<<','<<v.h;}
   };
   trials<<"P,"<<last<<','<<clock<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<off;
   trace(true);trace(false);trials<<endl;check(trials.good());
 };
 // Record departures only, including the clocks of intervening home returns.
 constexpr unsigned OUTER=1u<<21;
 for(int y=-76;y<=75;y++)for(int x=-55;x<=76;x++)
   if(max({abs(x),y,-1-y})>=27){int j=H+y*S+x;watch[j]|=OUTER;val[j]|=32;}
 static int link[S*S];
 ifstream marks("links.txt");check(marks.good());
 int lx,ly,type,colour;
 while(marks>>lx>>ly>>type>>colour){
  check(lx>=-55&&lx<=76&&ly>=-76&&ly<=75&&type>0);
  int j=H+lx+ly*S;
  check((watch[j]&OUTER)&&!link[j]&&(val[j]&15)==colour);link[j]=type;
 }
 check(marks.eof());
 ofstream connections(prefix+".links");
 connections<<"kind,t,x,y,h,read,turn,previous,home"<<endl;
 ofstream outer(prefix+".outer");
 outer<<"t,x,y,h,colour,previous,home\n";
 ofstream west(prefix+".west");
 west<<"t,x,y,h,colour,home"<<endl;
 U west0=~U(0);
 // The signal stream is observational. Keep initial colours from the registered list.
 struct Target{int j,c,allowed;}; vector<Target> expected[3];
 static bool covered[S*S];
 for(int which=0;which<3;++which){
 static bool seen[S*S];fill(seen,seen+S*S,false);
 ifstream footprint(string(argv[7])+to_string(which)+".txt");
 int fx,fy,fc,bits;
 while(footprint>>fx>>fy>>fc>>bits){
   check(-55<=fx&&fx<=76&&-76<=fy&&fy<=75&&fc>=0&&fc<=9);
   int j=H+fx+fy*S;
   check(!seen[j]&&(watch[j]&OUTER)&&(bits&(1<<fc)));
   seen[j]=covered[j]=true; expected[which].push_back({j,fc,bits});
 }
 check(footprint.eof()&&expected[which].size()==(which==0?265:which==1?264:267));
 }
 ofstream signals(prefix+".signals");
 signals<<"event,t,x,y,h,colour,home,read0,turn0,read1,turn1,read2,turn2"<<endl;
 bool touched=false; U lastsignal=~U(0);
 // Record separately from outer and the cadence of the regular checkpoints.
 // This does not change the physical state. A site may have more than one label.
 static int focusCode[S*S];
 ifstream special(argv[8]);
 int qx,qy,qh,qc; int candidates=0,gateCount=0;
 check(special.good());
 while(special>>qx>>qy>>qh>>qc) {
   check(qx>=-55&&qx<=76&&qy>=-76&&qy<=75&&qh>=-1&&qh<=3);
   int j=H+qx+S*qy;
   check((watch[j]&OUTER)&&!focusCode[j]&&(val[j]&15)==qc);
   focusCode[j]=qh+2;
   if(qh<0){++candidates;}
   else{++gateCount;}
 }
 check(special.eof()&&candidates==18&&gateCount==352);
 ofstream focus(prefix+".focus"),colours(prefix+".colours",ios::binary);
 focus<<"t,x,y,h,read,turn,previous,home,tag,gate_h,exit,reverse,departure,image"<<endl;
 check(focus.good()&&colours.good());
 U focused=~U(0),images_saved=0;
 U previous_outer=~U(0);
 #include "tracker.inc"
 auto rare=[&](U clock,int head){
   val[p]&=~32;
   if(!val[p])landing(clock,head);
   unsigned mask=watch[p], c=val[p]&15;
   inspect(clock,head,c);
   if(side==152&&clock!=focused&&(focusCode[p]||(mask&ARC))){
     int code=focusCode[p],gh=code>=2?code-2:-1;
     bool cross=(gh==head&&w[c]=='L');
     long long record=-1;
     if(code&&images_saved<2048){
       record=images_saved++;
       for(int y=-76;y<=75;++y)for(int x=-55;x<=76;++x)colours.put(char(val[H+x+y*S]&15));
       colours.flush();check(colours.good());
     }
     focus<<clock<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<c<<','<<w[c]<<','<<static_cast<long long>(grid[p].last)-1<<','<<last<<','<<(code>1?"gate":code?"inner":"reverse")<<','<<gh<<','<<cross<<','<<bool(mask&ARC)<<','<<(clock<stop)<<','<<record<<endl;
     check(focus.good());focused=clock;
   }
   if(side==152&&(mask&OUTER)&&clock!=lastsignal){
     int x=p%S-C,y=p/S-C;
     auto signal=[&](const char *name){
       signals<<name<<','<<clock<<','<<x<<','<<y<<','<<head<<','<<c<<','<<last;
       for(auto &group:expected){
          int diff=0,incompatible=0;
          for(auto [j,n,allow]:group){int curr=val[j]&15;diff+=(curr!=n);incompatible+=!(allow&(1<<curr));}
          signals<<','<<diff<<','<<incompatible;
       }
       signals<<endl;
       check(signals.good());
     };
     if(covered[p]&&!touched){signal("first-footprint");touched=true;}
     if(x==48&&y==10&&head==0)signal("marker");
     if(x==-44&&y==45&&head==3)signal("corner");
     if(x==-45&&head==3)signal("west11");
     lastsignal=clock;
   }
   if(side==152&&(mask&OUTER)){
     val[p]|=32;
     if(clock<stop&&clock!=previous_outer){
       outer<<clock<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<c<<','<<static_cast<long long>(grid[p].last)-1<<','<<last<<'\n';
       if(link[p]){
         connections<<link[p]<<','<<clock<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<c<<','<<w[c]<<','<<static_cast<long long>(grid[p].last)-1<<','<<last<<endl;
         check(connections.good());
       }
       previous_outer=clock;
       if(west0==~U(0) && p%S-C==-42)west0=clock;
       if(west0!=~U(0) && clock-west0<=66){
         west<<clock<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<c<<','<<last<<endl;
         check(west.good());
       }
     }
   }
   auto note=[&](unsigned flag,const string &event){
     if(!(fired&flag)){
       log<<event<<','<<clock<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<c<<','<<(c+1)%10<<','<<last<<endl;
       fired|=flag;
       check(log.good());
     }
   };
   if(side==152&&(mask&(SHELL|ZONE))){
      val[p]|=32;
      if(clock!=previous_clock){
        if((mask&SHELL)&&observed!=last){predict(clock,head);observed=last;}
        if(mask&ZONE){
           trials<<"T,"<<last<<','<<clock<<','<<p%S-C<<','<<p/S-C<<','<<head<<",-1"<<endl;
           check(trials.good());
        }
        previous_clock=clock;
      }
   }
   unsigned prev=fired;
   for(int j=15;j>=0;--j)if(mask&(1u<<j))note(1u<<j,"layer-"+to_string(j+1));
   if(mask&ARC){
     note(ARC,"arc-touch");
     if(clock<stop&&(c==0||c==4))note(CHANGE,"arc-switch");
     if(!(fired&CHANGE))val[p]|=32;
   }
   if(mask&FORECAST)note(FORECAST,"forecast");
   if(mask&STRIP)note(STRIP,"strip");
   if(prev!=fired)save(clock,head,'A');
 };
 while(t<stop){
  U k=t<100000000ULL?100000000ULL:t<1000000000ULL?1000000000ULL:10000000000ULL;
  U target=min(stop,(t/k+1)*k);
  if(std::getenv("REGISTER_GROWTH"))check(std::system(("bash record.sh "+to_string(target)+" "+to_string(t)).c_str())==0);
  for(;t<target;t+=4){
   if(p==H&&f<128){
     if(__builtin_expect(bool(triggers|startPred),false))atHome(t);
     if(!homes++)first=t;
     last=t;
   }
   // A right turn advances the base heading by one, a left flips its sign.
   #define MOVE(r,delta) {int u=val[p]; if(__builtin_expect((u&48)!=16,0)){rare(t+r,r^(2*(f>>7)));u=val[p];} \
    auto &v=grid[p]; ++v.count;v.last=t+r+1;val[p]=stepcode[u&15]|(u&32);f^=u;p+=(delta)*(1-2*(f>>7));}
   MOVE(0,1)
   MOVE(1,-S)
   MOVE(2,-1)
   MOVE(3,S)
   #undef MOVE
  }
  if(!(val[p]&16)||(t==stop&&p!=H&&(val[p]&48)!=16))rare(t,2*(f>>7));
  outer.flush();check(outer.good());
  save(t,2*(f>>7),'C');
  cerr<<w<<" "<<t<<" "<<side<<" "<<homes<<endl;
 }
}
