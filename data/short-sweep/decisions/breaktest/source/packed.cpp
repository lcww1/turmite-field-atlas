// Independent, bounded moving storage for the scale-15 test.
// Tape values are total departures modulo 19 (1..19) with virgin 0.
// Guard every access. Never treat a discarded site as blank.
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <string>
#include <algorithm>
#include <vector>
#include <iostream>
using namespace std;
using I=long long;
using U=unsigned char;
constexpr I H=138496;
constexpr int width=368*128; // full columns retained above y=-128
constexpr I SB=H*128*5/8;
struct Gate{
 vector<U> begin,climb,top,base;
 void read(){
  for(auto v:{&begin,&climb,&top,&base}){
   string a;if(!(cin>>a))abort();
   for(unsigned i=0;i<a.size();i+=2)v->push_back(stoi(a.substr(i,2),nullptr,16));
  }
  if(climb.size()!=16||base.size()!=181)abort();
 }
};
struct Metrics{
 int ev[20]{},left=0,X=0,bottom=0,failures=0,entry=0,exit=0,disco=0,right=0;
 int north=-1,door2=-1,wrong=0,otherTrips=0;
 int first4=-1,x4=0,u_v=100000000,uPv=100000000,lowerLag=0,trough=0;
};
int main(int argc,char**argv){
 if(argc!=3)return 2;
 FILE* saved=fopen(argv[2],"wb");
 if(!saved)return 3;
 bool capture=false; vector<U> labels;
 labels.reserve(4000000);
 int goal=atoi(argv[1]);if(goal<140||goal>138000)return 2;
 Gate G[6];for(auto &m:G)m.read();
 constexpr I upper=SB*(width/128);
 U* A=(U*)calloc(upper+2,1);U* B=(U*)calloc(2*128*H,1);
 if(!A||!B)return 3;
 fprintf(stderr,"tape bytes %lld, reach cap %d, lower reach cap 128\n",upper+2+2*128*H,width-128);
 string W="LLRLRRLLLRLLLLLLLLL";
 int turn[20],next[20];for(int i=0;i<20;i++){turn[i]=W[i%19]=='R'?1:3;next[i]=1+i%19;}
 I T=0,area=0;
 int x=0,y=0,h=2,f=0,cut=2000000000;
 Metrics p;
 vector<U> pred;
 pred.reserve(1120000);
 Gate *part=nullptr;
 puts("x,t,area,y,h,reach,rights,gate_start,gate_end,last_part,first4_offset,first4_x,middle_new,min_u_minus_v,min_u_plus_v,virgin,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,c10,c11,c12,c13,c14,c15,c16,c17,c18,fixed_failures,lower_reach,min_y,upper_return,second_crossing,wrong_poses,other_trips,captured");
 for(I t=0;;++t){
  int k=int(t-T);
  if(x<f-width+128||x>f+1||abs(y)>138240||(y< -128&&x<f-128)||t>235000000000LL||k>100000000){
   fprintf(stderr,"Censored before read at (%d,%d) t=%lld front=%d\n",x,y,t,f);return 4;
  }
  unsigned X=(x+width)%width;
  if(x>f){
   printf("%d,%lld,%lld,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",f,t,area+1,y,h,f-p.left,p.right,p.entry,p.exit,k-p.bottom,p.first4,p.x4,p.disco,p.u_v,p.uPv);
   for(int n:p.ev)printf(",%d",n);
   printf(",%d,%d,%d,%d,%d,%d,%d,%d\n",p.failures,p.lowerLag,p.trough,p.north,p.door2,p.wrong,p.otherTrips,capture);
   if(capture){
    if(labels.size()!=size_t(k)||fwrite(labels.data(),1,k,saved)!=size_t(k))return 8;
    labels.clear();
   }
   if(x==goal)break;
   if(x%2000==0)fflush(stdout);
   if(!(x&127)){
    memset(A+(X>>7)*SB,0,SB);
    memset(B+(x&128)*H,0,128*H);
   }
   f=x;k=0;T=t;p=Metrics{};p.left=f;
   int span=f-90;
   capture=(span>=96&&span%3==0&&((span/3)&(span/3-1))==0)||f==42377||f==66953||f==116105;
   if(f>=140){
    part=&G[(f-140)%6];
    int q=(f-140)/2;
    cut=int(part->begin.size()+q*16+part->top.size());
    pred.resize(cut);
    U*z=pred.data();
    memcpy(z,part->begin.data(),part->begin.size());z+=part->begin.size();
    for(int r=0;r<q;r++){memcpy(z,part->climb.data(),16);z+=16;}
    memcpy(z,part->top.data(),part->top.size());
   }
  }
  unsigned c;
  if(y>=-128){
   unsigned Y=y+128;
   // Tiled x and y, row-major inside each 128 square. Pack 8 cells
   // in five bytes. Reading the adjacent byte at a slab edge is safe.
   I q=(X>>7)*SB;
   int j=((Y>>7)<<14)+((Y&127)<<7)+(X&127);
   int bit=j*5,shift=bit&7;
   U*m=A+q+(bit>>3);
   uint16_t z=uint16_t(m[0])+(uint16_t(m[1])<<8);
   c=(z>>shift)&31;
   if(c>=20)return 6;
   z=uint16_t((z&~(31<<shift))|(next[c]<<shift));
   m[0]=z&255;m[1]=z>>8;
  }else{
   U&tape=B[(x&255)*H+H+y];c=tape;tape=next[c];p.lowerLag=max(p.lowerLag,f-x);
  }
  if(k==0&&c!=0)return 7;
  if(capture){
   if(labels.size()>=4000000)return 9;
   labels.push_back(U(c));
  }
  if(k>=cut){
   if(k==cut)p.entry=(x==f-6&&y==f-92&&h==2);
   if(p.first4<0){
    if(y<=-4){p.first4=k;p.x4=x-f;p.wrong+=(h!=2||y!=-4||p.x4!=-6+(f&1));}
   }else if(p.north<0){
    if(y>-4){p.north=k;p.wrong+=(h!=0||y!=-3||x-f!=-5-(f&1));}
   }else if(p.door2<0){
    if(y<=-4){p.door2=k;p.wrong+=(h!=2||y!=-4||x-f!=-4-(f&1));}
   }else if(y>-4){
    p.otherTrips++;
   }
   if(!p.bottom){
    if(x>f-4||y>f-92||y<17-f){
     p.bottom=k;p.exit=(x==f-10&&y==16-f&&h==2);
    }else{
     p.disco+=!c;p.u_v=min(p.u_v,x-y);p.uPv=min(p.uPv,x+y);
    }
   }
   if(p.bottom){
    int i=k-p.bottom;
    p.failures+=(i>=181||part->base[i]!=c);
   }
  }else if(f>=140)p.failures+=pred[k]!=c;
  area+=!c;p.left=min(p.left,x);p.trough=min(y,p.trough);
  p.ev[c==0?0:(c==19?1:c+1)]++;p.right+=turn[c]==1;
  h=(h+turn[c])&3;
  int dx[]={0,1,0,-1};
  x+=dx[h];y+=dx[(h+1)&3];
 }
 free(A);free(B);if(fclose(saved)!=0)return 8;
}

