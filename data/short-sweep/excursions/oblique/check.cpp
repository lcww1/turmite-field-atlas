// Cross-check cut accounting against an independent literal ant. No stored seeds.
#include <algorithm>
#include <array>
#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>
using namespace std;
using Count = long long;
constexpr int H=128;
constexpr int K=2*H;

struct Site {Count total=0, child=0, transfers=0; int colour=0;};
Site grid[K][K];

void require(bool b){if(!b)abort();}
Site& get(int i,int j){require(abs(i)<H && abs(j)<H);return grid[i+H][j+H];}

Count layer(int x,int fy,int phase){
    Count total=0, q=0, prev=0, prevq=0, demand=0;
    int first=-H+4;
    if((first+x)%2)++first;
    Count flow=0;
    for(int y=first;y<H-3;y+=2){
        Site &A=get(x,y+1),&B=get(x,y);
        Count a=A.total,b=B.total,r=B.child;
        // A and B are NW and SW of the right face at x+1/2,y+1/2.
        require(b-r==flow);
        require(A.child==get(x+1,y).total && A.child==get(x+1,y+1).total);
        demand+=2*max(a-A.child,a-r);
        flow=a-r;
        require(flow>=0 && (y==fy || (A.transfers+B.transfers)%2==0));
        total+=a+b;q+=A.transfers+B.transfers;
    }
    require(flow==0);
    for(int y=-H+1;y<H;y++){
        prev+=get(x-1,y).total;
        prevq+=get(x-1,y).transfers;
    }
    require(total%2==0 && prev%2==0 && q%2==1 && prevq%2==1 && q+prevq>=demand);
    int lower[]={36,22,10,6,4};
    require(total>=lower[phase]);
    if(total==lower[phase] && phase<2)require(prev>=(phase?24:40));
    return total;
}
int main(int argc,char**argv){
    require(argc==3);
    int phase=atoi(argv[1]);
    Count steps=atoll(argv[2]),minimum=steps;
    string w="LLLRR";
    int x=0,y=0,d=0,dx[]={0,1,0,-1},dy[]={1,0,-1,0},maxlevel=-1,home=0;
    for(Count t=0;t<steps;t++){
        auto& z=get(x,y);
        bool right=w[(phase+z.colour)%5]=='R';
        bool child=d==2||d==3;
        int level=x-1+int(child);
        int fy=y-1+((x+y)&1);
        require(level<=maxlevel);
        if(right&&!child&&level==maxlevel){
            if(level>=2)minimum=min(minimum,layer(level,fy,phase));
            ++maxlevel;
        }
        ++z.total;
        z.transfers+=right;
        z.child+=child;
        z.colour=(z.colour+1)%5;
        d=(d+(right?1:3))&3;
        x+=dx[d];y+=dy[d];
        home+=x==0&&y==0&&d==0;
    }
    cout<<phase<<","<<steps<<","<<maxlevel-2<<","<<minimum<<","<<home<<"\n";
}
