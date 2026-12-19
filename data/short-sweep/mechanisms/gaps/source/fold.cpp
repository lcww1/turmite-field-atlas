// Generate candidate discovery-boundary anchors via reflection. The direct
// checker ultimately validates every segment by literal physical steps.
#include <algorithm>
#include <cassert>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <cstring>
#include <iomanip>
#include <string>
using namespace std;
using I=int64_t;
constexpr size_t W=8192,H=W/2,O=H*W+H;
unsigned char tape[W*W];
I t,r;
int m,h;
size_t p;
const int delta[]={int(W),1,-int(W),-1};
bool home(){return p==O&&!h;}
void step(){
  unsigned a=tape[p];assert(a<=7);
  m+=!a;
  tape[p]=4|((a+1)&3);
  h=(h+((a&2)?1:3))&3;p+=delta[h];++t;r+=home();
}
void snapshot(){
  assert(tape[p]==0);
  string name="area"+to_string(m);
  ofstream out(name+".tmp",ios::binary);
  out<<"LLRR "<<t<<' '<<m<<' '<<int(p%W)-int(H)<<' '<<int(p/W)-int(H)<<' '<<h<<' '<<r<<' '<<W<<'\n';
  out.write((char*)tape,sizeof tape);
  out.close();assert(out);assert(!rename((name+".tmp").c_str(),(name+".bin").c_str()));
}
void halves(bool check){
  for(int j=0;j<int(H);++j){
    unsigned char *up=tape+(H+j)*W, *down=tape+(H-j-1)*W;
    if(check)assert(!memcmp(up,down,W));
    else memcpy(down,up,W);
  }
}
int main(int argc,char**argv){
  assert(argc==3);
  int x,y,w;string word;
  ifstream f(argv[1],ios::binary);
  assert(f>>word>>t>>m>>x>>y>>h>>r>>w);
  assert(word=="LLRR"&&w==W&&f.get()=='\n');
  f.read((char*)tape,sizeof tape);
  assert(f.gcount()==sizeof tape&&f.get()==EOF);
  p=O+x+W*y;
  assert(tape[p]==0);
  int end=stoi(argv[2]);assert(m<end);
  I t0=t;auto clock=chrono::steady_clock::now();
  for(int k=m/250000+1;;k++){
    int target=min(k*250000,end);
    while(!home())step();
    halves(true);
    while(m<target-3000){
      size_t u=O;
      unsigned d=2;
      int fresh=0;
      I duration=0;
      // Leg one begins going north into the origin. Its last departure
      // crosses from y=0 to y=-1. Each iteration advances two moves.
      do {
        unsigned a=tape[u];assert(a<=7);
        fresh+=(a==0);
        tape[u]=4|((a+1)&3);
        d^=a;
        size_t v=(u+1)-(d&2);
        unsigned b=tape[v];assert(b<=7);
        fresh+=(b==0);
        tape[v]=4|((b+1)&3);
        d^=b;
        u=(v+W)-((d&2)*W);
        d^=2;
        duration+=4;
      }while(u>=H*W);
      t+=duration;
      m+=2*fresh;
      ++r;
    }
    assert(m<=target);
    halves(false);
    while(m<target||tape[p])step();
    assert(m==target);snapshot();
    double dt=chrono::duration<double>(chrono::steady_clock::now()-clock).count();
    cerr<<m<<' '<<t<<' '<<r<<' '<<fixed<<setprecision(3)<<dt<<' '<<(t-t0)/dt/1e6<<endl;
    if(target==end)break;
  }
}
