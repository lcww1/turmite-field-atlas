// Last-entry proof for LRL. Coordinates are measured from the entry.
// A physical query occurs before each departure, including a forced stop.
#include <algorithm>
#include <iostream>
#include <stdexcept>
#include <cstdint>
using namespace std;
static constexpr int guard=2048, H=guard+64;
struct Site{int w,t;};
struct Step{int x,y; Site prev;};
Site board[guard/2+1][H]; Step path[guard];
static uint64_t branches, failure, exits;
static int bestX,bestTime,r,cut;static uint64_t pick;
static inline bool far(int x,int y,int t,int j){
  for(int i=j+1;i<t;i++)if(abs(x-path[i].x)>r||abs(y-path[i].y)>r)return true;
  return false;
}
// Bits 0,1,2 indicate possible colours. The empty mask means unseen.
// The initial tape may be nonzero only in [0,r-1] by [-r,r].
// Intersect with the radius-r squares of all preceding positions.
// Their latest lower x, lower y and upper y limits are e,a,b.
// The upper x restriction is redundant because the head stays in x >= 0.
void explore(int x,int y,int d,int t,int a,int b,int e,int depth){
  const int start=t;
  for(;;){
    if(x<0){if(depth>=cut||!(pick>>depth))++exits;break;}
    if(t>=guard)throw runtime_error("excursion time guard");
    bestX=max(bestX,x);bestTime=max(bestTime,t);
    Site &cell=board[x][y+H/2];
    int m=cell.w;
    if(!m)m=(x<r&&y>=a&&y<=b&&x>=e)?7:1;
    else if(m!=1&&far(x,y,t,cell.t)){
        if(!(m&1)){if(depth>=cut||!(pick>>depth))++failure;break;}
        m=1;
    }
    a=max(a,y-r);b=min(b,y+r);e=max(e,x-r);
    path[t]={x,y,cell};
    const int vx[]={0,1,0,-1},vy[]={1,0,-1,0};
    // At a binary split bit 0 requests R and bit 1 requests L.
    // Jobs sharing a prefix count its node only in the zero-padded job.
    if((m&2)&&(m&5)){
       if(depth<cut){
        if(!(pick>>depth))++branches;
        m=(pick>>depth&1)?(m&5):2;
       }else{
        ++branches;
        int v=(d+1)&3; cell={4,t};
        explore(x+vx[v],y+vy[v],v,t+1,a,b,e,depth+1);
        m&=5;
       }
       ++depth;
    }
    // Right writes colour 2. Left can map 0 to 1 or 2 to 0.
    cell={m==2?4:((m&1)<<1)|(m>>2),t++};
    d=(d+(m==2?1:3))&3;
    x+=vx[d];y+=vy[d];
  }
  // Roll back even the visits made before the first split.
  while(t>start){auto u=path[--t];board[u.x][u.y+H/2]=u.prev;}
}
int main(int argc,char**argv){
 if(argc!=4) return 1;
 r=atoi(argv[1]);cut=atoi(argv[2]);pick=atoll(argv[3]);
 if(r<1||r>20||cut<0||cut>22||pick>=(1ULL<<cut))return 1;
 explore(0,0,1,0,-r,r,0,0);
 cout<<r<<','<<cut<<','<<pick<<','<<branches<<','<<exits<<','<<failure<<','<<bestX<<','<<bestTime<<endl;
}
