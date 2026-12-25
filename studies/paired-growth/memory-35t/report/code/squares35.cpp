// Complete census of four-move home trips, with endpoint ledgers.
// Read two upper-half home cuts in the format of archive33.py. Group only
// consecutive repeats on which every square corner still gives the same turn.
#include "home35.hpp"
#include <string>
constexpr int X=144, Y=82, origin=61+Y*X;
constexpr int steps[]={X,1,-X,-1};
constexpr int targets[]={origin+44,origin-45+46*X,origin+48+10*X};
constexpr int heads[]={2,3,0};
unsigned char digit[X*2*Y];
U visits[X*Y];
constexpr int address(int i){return i%W+6+(i/W+6)*X;}
constexpr int cost(int a){return a==0?1:a<5?5-a:11-a;}
struct Bucket { U count=0,first=0; };
static Bucket result[2][256][3][5][100];
static Field examples[2][256][3][5];
static bool sampled[2][256][3][5];
static int keys[2][256][3][5];
static U pivots[2][256][3][5];
static int travel[2][256][3][5];
static U work=0;
struct Graph{
 int code=0,where[3]={4,4,4},length=0;
 void inspect(int s) {
    int next[]={origin,origin+s,origin+s-X,origin-X};
    int rev[]={2,s>0?3:1,0,s>0?1:3};
    for(int i=0;i<4;++i){
        int k=next[i],h=rev[i],len=0;
        // Entry at the opposite heading exits away from the square.
        do{
            h=(h+turn[digit[k]])&3;k+=steps[h];++len;
            need(k>=X&&k<X*(2*Y-1)&&k%X>0&&k%X<X-1&&len<4*X*Y);
            if(k==targets[0]&&h==2)where[0]=i;
            if(k==targets[1]&&h==3)where[1]=i;
            if(k==targets[2]&&h==0)where[2]=i;
        }while(k!=next[0]&&k!=next[1]&&k!=next[2]&&k!=next[3]);
        int j=k==next[0]?0:k==next[1]?1:k==next[2]?2:3;
        need(h==rev[j]);code=4*code+j; length+=len;
    }
    work+=length;
 }
};
static int reflected(int k){
 int x=k%X,y=k/X-Y;
 return y>=0?k:(Y-1-y)*X+x;
}
int main(int argc,char **argv){
 need(argc==3);
 ifstream in(argv[1],ios::binary);
 Home a,b;int x,y,h;U o,t;
 for(auto p:{&a,&b}){
    need(bool(cin>>o>>t>>x>>y>>h));p->read(in,o,t,x,y,h);
 }
 for(int j=0;j<N;++j)digit[address(j)]=a.d[j];
 U clock=a.t,total=0,shorts=0,runs=0;
 while(clock<b.t){
    int v=digit[origin],s=turn[v]==1?1:-1,u=digit[origin+s];
    if(turn[u]==turn[v]){
        ++runs;
        int n=min(cost(v),cost(u));n=min<U>(n,(b.t-clock)/4);
        need(n>0);
        int sign=s>0;
        Graph g;g.inspect(s);
        for(int j=0;j<3;++j){
            int m=g.where[j];
            auto &r=result[sign][g.code][j][m];
            for(int l=0;l<n;++l){
                int k=10*((v+l)%10)+(u+l)%10;
                if(!r[k].count)r[k].first=clock+4*l;
                ++r[k].count;
            }
            if(!sampled[sign][g.code][j][m]){
                sampled[sign][g.code][j][m]=true;
                pivots[sign][g.code][j][m]=clock;
                travel[sign][g.code][j][m]=g.length;
                keys[sign][g.code][j][m]=10*v+u;
                auto &snap=examples[sign][g.code][j][m];
                for(int i=0;i<N;++i)snap[i]=digit[address(i)];
            }
        }
        for(int k:{origin,origin+s}){
            visits[k-X*Y]+=n;
            digit[k]=digit[k-X]=(digit[k]+n)%10;
        }
        clock+=4*n;shorts+=n;total+=n;
        continue;
    }
    // Mirror the upper writes into the disjoint lower half. A downward
    // crossing completes exactly one upper half of a home excursion.
    int k=origin,d=0,count=0;
    do{
        need(k>=X*Y&&k<X*(2*Y-1)&&k%X>0&&k%X<X-1&&++count<=N);
        auto c=digit[k];++visits[k-X*Y];
        digit[k]=digit[k%X+X*(2*Y-1-k/X)]=(c+1)%10;
        d=(d+turn[c])&3;k+=steps[d];
    }while(k>=X*Y);
    need(d==2&&count%4==2&&count>2);
    clock+=2*count;++total;
 }
 need(clock==b.t);
 for(int i=0;i<N;++i){
    int j=address(i);
    need(a.a[i]+visits[reflected(j)-X*Y]==b.a[i]&&digit[j]==b.d[i]);
 }
 cout<<a.t<<','<<b.t<<','<<total<<','<<shorts<<','<<runs<<','<<work<<'\n';
 ofstream out(string(argv[2])+".bin",ios::binary),tab(string(argv[2])+".csv");
 for(int s=0;s<2;++s)for(int p=0;p<256;++p)for(int j=0;j<3;++j)for(int m=0;m<5;++m){
    if(!sampled[s][p][j][m])continue;
    auto &snap=examples[s][p][j][m];out.write((char*)snap.data(),N);
    int a=p/64*1000+p/16%4*100+p/4%4*10+p%4;
    tab<<pivots[s][p][j][m]<<','<<s<<','<<a<<','<<j<<','<<m<<','<<keys[s][p][j][m]<<','<<travel[s][p][j][m]<<'\n';
    for(int k=0;k<100;++k){
        auto &r=result[s][p][j][m][k];if(r.count)
            cout<<s<<','<<a<<','<<j<<','<<m<<','<<k<<','<<r.count<<','<<r.first<<'\n';
    }
 }
 need(bool(out)&&bool(tab));
}
