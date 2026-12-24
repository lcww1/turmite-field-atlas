// Recover a chosen home board using the nearer stored ledger in either direction.
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
using namespace std;
using U=uint64_t;
struct Cell{U n,last;};
constexpr int W=132,N=20064,O=76*132+55,delta[]={W,1,-W,-1},turn[]={1,3,3,3,3,1,1,1,1,1};
Cell grid[N];uint8_t d[N];
int main(int argc,char**argv){
 if(argc!=2)return 1;
 U off,t,target;int x,y,h;
 if(!(cin>>off>>t>>x>>y>>h>>target))return 2;
 ifstream src(argv[1],ios::binary);src.exceptions(ios::badbit|ios::failbit);
 src.seekg(off);src.read((char*)grid,sizeof(grid));int j=O+x+W*y;
 for(int i=0;i<N;i++)d[i]=grid[i].n%10;
 while(t>target){j-=delta[h];if((unsigned)j>=N)return 3;
   int c=d[j]=(d[j]?d[j]-1:9);
   h=(h-turn[c])&3;--t;
 }
 while(t<target){if((unsigned)j>=N)return 3;
   int c=d[j];d[j]=c==9?0:c+1;
   h=(h+turn[c])&3;j+=delta[h];++t;
 }
 if(j!=O||h)return 4;
 for(int i=0;i<76*W;i++)if(d[i]!=d[(151-i/W)*W+i%W])return 5;
 cout.write((char*)d,N);
}
