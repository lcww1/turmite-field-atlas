// North increases the row index. Mark the 18 occupied states by 1..18.
#include <cassert>
#include <iostream>
#include <fstream>
#include <cstdint>
using namespace std;
constexpr int width=2048;
static unsigned char a[width*width];
int at(int x,int y){return (y+1024)*width+x+1024;}
int main(){
    ifstream in("work/slow.start");
    uint64_t t;int n,x,y,h;
    in>>t>>n>>x>>y>>h;int i=at(x,y);
    assert(t==1000000000000ULL && n==13369);
    for(int j=0,k;j<n;j++){
        in>>x>>y>>k;
        assert(in&&k>0&&k<=18&&!a[at(x,y)]);
        a[at(x,y)]=k;
    }
    assert(a[i]);
    int jump[4]={width,1,-width,-1};
    ofstream out("work/two.events");
    while(t<1160000000000ULL){
        unsigned b=a[i];
        h=(h+((b==2||b==4||b==5||b==17)?1:3))&3;
        a[i]=b==18?1:b+1;
        i+=jump[h];++t;
        if(!a[i]){
            int x=i%width-1024,y=i/width-1024;
            assert(-1023<x&&x<1023&&-1023<y&&y<1023);
            out<<++n<<','<<t<<','<<x<<','<<y<<','<<h<<endl;
        }
    }
    ofstream f("work/two.end");
    f<<t<<" "<<n<<" "<<i%width-1024<<" "<<i/width-1024<<" "<<h<<"\n";
    for(int k=0;k<width*width;k++)if(a[k])f<<k%width-1024<<" "<<k/width-1024<<" "<<int(a[k])<<"\n";
    assert(f&&out);
}
