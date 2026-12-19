// LLRR. A split starts and ends just before a virgin departure. The only
// exception is a requested snapshot clock during a gap (for validation).
#include <algorithm>
#include <iostream>
#include <iomanip>
#include <cstring>
#include <cstdint>
#include <chrono>
#include <cassert>
#include <fstream>
#include <string>
using namespace std;
using I=int64_t;
constexpr int W=8192,H=W/2,O=H*W+H;
alignas(128) unsigned char tape[W*W];
alignas(128) I net[2*W];
int x(int c){return (c&(W-1))-H;}
int y(int c){return c/W-H;}
int rho(int c){return abs(x(c))+abs(y(c)+1);}
int main(int argc,char**argv){
  assert(argc>=3);
  int m,sx,sy,h,w;
  I t,r;
  string word;
  ifstream input(argv[1],ios::binary);
  input>>word>>t>>m>>sx>>sy>>h>>r>>w;
  assert(input&&word=="LLRR"&&w==W&&input.get()=='\n');
  input.read((char*)tape,sizeof tape);
  assert(input.gcount()==sizeof tape&&input.get()==EOF);
  int p=O+sx+W*sy;
  int xl=0,xr=0,yb=0,yt=0,seen=0;
  for(int c=0;c<W*W;++c){
    unsigned a=tape[c];
    if(c<W||c>=W*(W-1)||c%W==0||c%W==W-1)assert(a==128);
    else if(a){
      assert(a>=4&&a<=7);
      ++seen;
      xl=min(xl,x(c));xr=max(xr,x(c));yb=min(yb,y(c));yt=max(yt,y(c));
    }
  }
  assert(seen==m&&tape[p]==0&&(h&1)==(t&1));
  int end=stoi(argv[2]);assert(end>m);
  int arg=3;
  I validation=arg<argc?stoll(argv[arg++]):INT64_MAX;
  assert(validation>t);
  ofstream g("long.csv");
  g<<"area,opening,closing,returns,span,X,V,Y,row_net,variation,load,rho,rho_end\n";
  ofstream joined("joined.csv");
  joined<<"area,opening,closing,returns\n";
  I start=t; auto clock=chrono::steady_clock::now();
  int split=(m/250000+1)*250000;
  int signal=(m/100000+1)*100000;
  auto snap=[&](string name){
    ofstream f(name+".tmp",ios::binary);
    f<<"LLRR "<<t<<' '<<m<<' '<<x(p)<<' '<<y(p)<<' '<<h<<' '<<r<<' '<<W<<'\n';
    f.write((char*)tape,sizeof tape);
    f.close();assert(f);
    assert(!rename((name+".tmp").c_str(),(name+".bin").c_str()));
  };
  auto status=[&](){
    double dt=chrono::duration<double>(chrono::steady_clock::now()-clock).count();
    cerr<<m<<' '<<t<<' '<<x(p)<<' '<<y(p)<<' '<<h<<' '<<r<<' '<<fixed<<setprecision(3)<<dt<<' '<<(t-start)/dt/1e6<<endl;
    assert(g.flush()&&joined.flush());
  };
  const int inc[]={W,1,-W,-1};
  while(m<end){
    assert(!tape[p]);++m;
    xl=min(xl,x(p));xr=max(xr,x(p));yb=min(yb,y(p));yt=max(yt,y(p));
    tape[p]=5; h=(h+3)&3; p+=inc[h]; ++t; r+=p==O&&!h;
    const I opening=t,before=r;
    const int initial=rho(p);
    I X=0,V=0;
    // A full clear is cheap relative to the move count and avoids line tags.
    memset(net,0,sizeof net);
    while(true){
      if(t==validation){
        snap("time"+to_string(t));
        validation=arg<argc?stoll(argv[arg++]):INT64_MAX;
        assert(validation>t);
      }
      if(!tape[p])break;
      // For an odd clock the next outgoing direction is vertical. Handle
      // one odd leading step and any trailing even step at a validation.
      if((h&1)||validation-t==1){
        unsigned c=tape[p];assert(c<=7);
        tape[p]=4|((c+1)&3);
        h=(h+((c&2)?1:3))&3;
        int k=h&1?(p&(W-1)):W+p/W;
        net[k]+=h<2?1:-1; X+=k==H&&h==1; V+=k==W+H-1;
        p+=inc[h];++t;r+=p==O&&!h;
        continue;
      }
      unsigned d=h^2;  // 2 for north, 0 for south
      while(t<validation-1){
        unsigned a=tape[p];if(!a)break;assert(a<=7);
        int k=p&(W-1);
        tape[p]=4|((a+1)&3);
        d=(d^(a&2)^2);
        int dx=int(d)-1;
        p+=dx;
        net[k]+=dx;X+=(k==H)&(d==2);
        ++t;
        unsigned b=tape[p];
        if(!b){ h=d==2?1:3; break; }
        assert(b<=7);
        int l=p/W;
        tape[p]=4|((b+1)&3);
        d=d^(b&2);
        int dy=int(d)-1;
        p+=dy*W;
        net[W+l]+=dy;V+=(l==H-1);r+=(p==O)&(d==2);
        ++t;
      }
      if(!(t&1))h=d^2;
    }
    I n=t-opening;
    if(m<=10877628)joined<<m<<','<<opening<<','<<t<<','<<r-before<<'\n';
    if(n>m){
      I Y=0,R=0;
      for(int k=0;k<2*W;++k){
        R+=abs(net[k]);
        if(k!=W+H-1){
          bool inward=k<W?k<=H:k<W+H-1;
          Y+=max(I(0),inward?-net[k]:net[k]);
        }
      }
      I rowNet=net[W+H-1], span=max(xr-xl,yt-yb)+1, load=X+V+Y;
      assert(R==2*X+V+initial-rho(p)+2*Y+abs(rowNet));
      assert(load<=n&&span<=m&&n<=span*(2*m+2*load));
      g<<m<<','<<opening<<','<<t<<','<<r-before<<','<<span<<','<<X<<','<<V<<','<<Y<<','<<rowNet<<','<<R<<','<<load<<','<<initial<<','<<rho(p)<<'\n';
    }
    if(m==split||m==end){snap("area"+to_string(m));split+=250000;}
    if(m==signal||m==end||m%100000==10000||m%250000==0){ status();if(m==signal)signal+=100000; }
  }
  assert(validation==INT64_MAX);
}
