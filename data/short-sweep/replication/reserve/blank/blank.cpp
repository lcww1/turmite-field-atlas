// Independent physical replay from blank. No headers shared with the search.
// North is +y. Zero means virgin. At a used site bit 3 is set and bits 0..2 are colour.
#include <cstdio>
#include <cstdlib>
#include <cassert>
#include <fstream>
#include <iostream>
#include <sstream>
#include <vector>
#include <map>
#include <array>
#include <string>
#include <algorithm>
#include <zstd.h>
using namespace std;
using I=long long;
using B=unsigned char;
constexpr I N=65536,R=N/2,D=3623952824064LL,M=8000000;
constexpr I stride[]={N,1,-N,-1};
struct State {I t,n;int x,y,h,l,r,b,u;};
static_assert(sizeof(State)==48);
struct Walk {
 B* cells=static_cast<B*>(calloc(N*N,1));
 I t=0,n=0,p=R*N+R;
 int h=0,lo=0,hi=0,bot=0,top=0;
 int x()const{return int(p%N-R);}
 int y()const{return int(p/N-R);}
 void mark(){
     lo=min(lo,x()); hi=max(hi,x()); bot=min(bot,y()); top=max(top,y());
 }
 void run(I goal,ofstream& log){
     constexpr char word[]="LRRLRLLR";
     while(t<goal){
         int edge=int(R-1-max(abs(x()),abs(y())));
         assert(edge>=2);
         int len=int(min({goal-t,512LL,I(edge)}));
         if(t>=D-M)len=1;
         else if(t<D-M&&t+len>D-M)len=int(D-M-t);
         for(int k=0;k<len;k++){
             unsigned old=cells[p];
             if(!old){++n;mark();}
             if(t>=D-M)log.put(char((old<<2)|h));
             cells[p]=B(8+((old+1)&7));
             h=(h+(word[old&7]=='L'?3:1))&3;
             p+=stride[h];
         }
         t+=len;mark();
     }
 }
 string line()const{
     ostringstream s;s<<t<<" "<<n+(!cells[p])<<" "<<hi-lo+1<<" "<<top-bot+1<<" "<<x()<<" "<<y()<<" "<<h<<" "<<lo<<" "<<hi<<" "<<bot<<" "<<top;return s.str();
 }
 void compare(const char* path){
     ifstream in(path,ios::binary);string s;
     getline(in,s);assert(s=="SW12-1 LRRLRLLR");
     State w{};in.read((char*)&w,sizeof w);
     assert(w.t==t&&w.n==n&&w.x==x()&&w.y==y()&&w.h==h);
     assert(w.l==lo&&w.r==hi&&w.b==bot&&w.u==top);
     size_t sz=0;in.read((char*)&sz,8);assert(sz<20000);in.ignore(sz);
     I total=0;
     for(int j=bot;j<=top;j+=64){
         size_t nbytes=0;
         in.read((char*)&nbytes,8);assert(nbytes&&nbytes<10000000);
         vector<B> data(nbytes),tile((hi-lo+1)*min(64,top-j+1));
         in.read((char*)data.data(),nbytes);assert(in.good());
         assert(ZSTD_decompress(tile.data(),tile.size(),data.data(),data.size())==tile.size());
         size_t pos=0;
         for(int v=j;v<=min(j+63,top);v++)for(int u=lo;u<=hi;u++){
            int c=cells[N*(v+R)+u+R];
            assert(tile[pos++]==(c?1+((c-1)&7):0));total+=c!=0;
         }
     }
     assert(total==n);
     cout<<"FULL "<<t<<" "<<total<<" positive departure sites, "<<(hi-lo+1LL)*(top-bot+1LL)<<" cells agree"<<endl;
 }
};
int main(int argc,char**argv){
 assert(argc==6);
 ifstream src(argv[1]);map<I,string> tests;
 string row;
 while(getline(src,row)){assert(tests.emplace(stoll(row),row).second);}
 assert(tests.size()==89);
 tests[3600000000000LL]="3600000000000 620570548 28058 28280 10952 -7134 0 -14313 13744 -14243 14036";
 tests[D]="3623952824064 623826625 34063 45818 19720 -31748 2 -14334 19728 -31748 14069";
 ofstream stream(argv[2],ios::binary);
 Walk g;assert(g.cells&&stream.good());
 for(auto [t,s]:tests){
    while(g.t+25000000000LL<t){g.run(g.t+25000000000LL,stream);cout<<"progress "<<g.line()<<endl;}
    g.run(t,stream);
    cout<<"check "<<g.line()<<endl;
    assert(g.line()==s);
    if(t==2000000000000LL)g.compare(argv[3]);
    if(t==3600000000000LL)g.compare(argv[4]);
    if(t==D)g.compare(argv[5]);
 }
 stream.close();assert(stream.good());
 cout<<"PASS "<<tests.size()<<" endpoint records; 3 full checkpoints."<<endl;
}
