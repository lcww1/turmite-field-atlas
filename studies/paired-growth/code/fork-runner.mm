#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <vector>
#include <fstream>
#include <iostream>
#include <chrono>
#include <cstdint>
#include <stdexcept>
#include <cstring>
using namespace std;
using u32=uint32_t;
struct State{u32 n,bits,side,x,y,h,lo,hi,front,gain,first,flag,rpos,ringlen,frontHi,gainHi,firstHi,hasFirst;};
struct Event{u32 pos,code;};
static void advance(State &s,uint8_t *b,Event *ring,u32 moves){
 const int dx[]={0,1,0,-1},dy[]={1,0,-1,0};
 for(u32 j=0;j<moves&&!s.flag;j++){
  int x=s.x,y=s.y,k=y*s.side+x,old=b[k]&31;
  if(x<1||y<1||x+1>=s.side||y+1>=s.side){s.flag=1;return;}
  bool border=false;for(int i=0;i<4;i++)if(!(b[k+dx[i]+dy[i]*(int)s.side]&128))border=true;
  if(border){if(++s.front==0)s.frontHi++;if(!s.hasFirst){s.first=s.lo;s.firstHi=s.hi;s.hasFirst=1;}}
  u32 updated=(old+1)%s.n;
  ring[s.rpos]={(s.y<<16)|s.x,(u32)(old|(s.h<<8)|(updated<<16)|(border?1u<<24:0u))};s.rpos=(s.rpos+1)%s.ringlen;
  b[k]=128|updated;s.h=(s.h+((s.bits&(1u<<old))?1:3))%4;
  s.x=x+dx[s.h];s.y=y+dy[s.h];auto &cell=b[s.y*s.side+s.x];if(!(cell&128)&&++s.gain==0)s.gainHi++;cell|=128;
  if(++s.lo==0)s.hi++;
 }
}
NSString *source=@R"metal(
#include <metal_stdlib>
using namespace metal;
struct State{uint n,bits,side,x,y,h,lo,hi,front,gain,first,flag,rpos,ringlen,frontHi,gainHi,firstHi,hasFirst;};
kernel void walk(device State *states[[buffer(0)]],device uchar *fields[[buffer(1)]],device uint2 *history[[buffer(2)]],constant uint &steps[[buffer(3)]],uint id[[thread_position_in_grid]]){
 State s=states[id];device uchar*b=fields+id*s.side*s.side;device uint2 *ring=history+id*s.ringlen;
 for(uint i=0;i<steps&&s.flag==0;i++){
  if(s.x==0||s.y==0||s.x>=s.side-1||s.y>=s.side-1){s.flag=1;break;}
  uint pos=s.y*s.side+s.x;bool near=((b[pos-1]&b[pos+1]&b[pos-s.side]&b[pos+s.side])&128u)==0u;
  if(near){s.front++;if(!s.front)s.frontHi++;if(!s.hasFirst){s.first=s.lo;s.firstHi=s.hi;s.hasFirst=1;}}
  uint c=b[pos]&31u,next=(c+1==s.n)?0:c+1;
  ring[s.rpos]=uint2(s.x+(s.y<<16),c+(s.h<<8)+(next<<16)+(uint(near)<<24));s.rpos++;if(s.rpos==s.ringlen)s.rpos=0;
  b[pos]=uchar(128u|next);s.h=(s.h+(((s.bits>>c)&1u)?1u:3u))&3u;
  switch(s.h){case 0:s.y++;break;case 1:s.x++;break;case 2:s.y--;break;default:s.x--;break;}
  pos=s.y*s.side+s.x;uchar val=b[pos];if((val&128u)==0u){s.gain++;if(!s.gain)s.gainHi++;}b[pos]=val|128u;s.lo++;if(!s.lo)s.hi++;
 }
 states[id]=s;
}
)metal";
template<class T>void readv(ifstream &in,vector<T>&v){if(!in.read((char*)v.data(),v.size()*sizeof(T)))throw runtime_error("short input");}
template<class T>void writev(ofstream &out,vector<T>&v){if(!out.write((char*)v.data(),v.size()*sizeof(T)))throw runtime_error("write");}
int main(int argc,char**argv){@autoreleasepool{
 if(argc!=6)return 2;ifstream in(argv[2],ios::binary);u32 hdr[3];in.read((char*)hdr,sizeof hdr);auto [k,bside,rsize]=hdr;if(!k||bside<8||bside>8192||!rsize||k>256)return 3;
 vector<State>s(k);vector<uint8_t>b((size_t)k*bside*bside);vector<Event>r((size_t)k*rsize);
 readv(in,s);readv(in,b);readv(in,r);for(auto a:s)if(a.side!=bside||a.ringlen!=rsize||!a.n||a.n>31||a.h>3||a.rpos>=rsize||a.x>=bside||a.y>=bside)return 4;
 auto start=chrono::steady_clock::now();u32 steps=stoul(argv[4]),chunk=stoul(argv[5]);if(!chunk)return 5;
 double gpu=0;
 if(string(argv[1])=="cpu"){for(u32 j=0;j<k;j++)advance(s[j],b.data()+(size_t)j*bside*bside,r.data()+j*rsize,steps);}
 else{auto d=MTLCreateSystemDefaultDevice();if(!d)return 6;NSError*err=nil;auto lib=[d newLibraryWithSource:source options:nil error:&err];if(!lib){cerr<<err.localizedDescription.UTF8String;return 7;}auto fn=[lib newFunctionWithName:@"walk"];auto pipe=[d newComputePipelineStateWithFunction:fn error:&err];if(!pipe)return 8;auto q=[d newCommandQueue];
  auto a=[d newBufferWithBytes:s.data() length:s.size()*sizeof(State) options:MTLResourceStorageModeShared];auto f=[d newBufferWithBytes:b.data() length:b.size() options:MTLResourceStorageModeShared];auto hist=[d newBufferWithBytes:r.data() length:r.size()*sizeof(Event) options:MTLResourceStorageModeShared];if(!a||!f||!hist)return 9;
  for(uint32_t done=0;done<steps;){uint32_t n=min(steps-done,chunk);auto cmd=[q commandBuffer];auto e=[cmd computeCommandEncoder];[e setComputePipelineState:pipe];[e setBuffer:a offset:0 atIndex:0];[e setBuffer:f offset:0 atIndex:1];[e setBuffer:hist offset:0 atIndex:2];[e setBytes:&n length:4 atIndex:3];[e dispatchThreads:MTLSizeMake(k,1,1) threadsPerThreadgroup:MTLSizeMake(min((uint32_t)32,k),1,1)];[e endEncoding];[cmd commit];[cmd waitUntilCompleted];if(cmd.status!=MTLCommandBufferStatusCompleted){cerr<<cmd.error.localizedDescription.UTF8String;return 10;}gpu+=cmd.GPUEndTime-cmd.GPUStartTime;done+=n;}
  memcpy(s.data(),a.contents,s.size()*sizeof(State));memcpy(b.data(),f.contents,b.size());memcpy(r.data(),hist.contents,r.size()*sizeof(Event));
 }
 ofstream out(argv[3],ios::binary);out.write((char*)hdr,sizeof hdr);writev(out,s);writev(out,b);writev(out,r);out.close();
 cout<<"{\"wall\":"<<chrono::duration<double>(chrono::steady_clock::now()-start).count()<<",\"gpu\":"<<gpu<<",\"lanes\":"<<k<<",\"steps\":"<<steps<<"}\n";
 }}
