// Independent reflection check on every physical departure. Slice boundaries
// are repaired by rewinding to home, not by assuming the observed midpoint.
#include <array>
#include <fstream>
#include <iostream>
#include <cstdint>
#include <algorithm>
using namespace std;
using U=uint64_t;
constexpr int W=132, H=76, A=W*H, N=2*A, O=A+55;
struct Site{U n,t;};
static_assert(sizeof(Site)==16);
static Site leftState[N],rightState[N];
static U cnt[N];
static int other[N],seq[N+1];
constexpr int delta[4]={W,1,-W,-1};
inline int sign(int d){return (d>=1&&d<=4)?-1:1;}
int main(int argc,char**argv){
 if(argc!=2)return 1;
 U t,T,lo,hi,home,rank,finish;int x,y,h,X,Y,F;
 if(!(cin>>t>>x>>y>>h>>lo>>T>>X>>Y>>F>>hi>>home>>rank>>finish))return 2;
 ifstream file(argv[1],ios::binary); file.exceptions(ios::failbit|ios::badbit);
 file.seekg(lo);file.read(reinterpret_cast<char*>(leftState),sizeof leftState);
 file.seekg(hi);file.read(reinterpret_cast<char*>(rightState),sizeof rightState);
 int at=O+y*W+x;
 for(int i=0;i<N;i++){
    cnt[i]=leftState[i].n;other[i]=(2*H-1-i/W)*W+i%W;
 }
 for(U j=t;j>home;--j){
    at-=delta[h];if((unsigned)at>=N||!cnt[at])return 3;
    h=(h-sign((--cnt[at])%10))&3;
 }
 if(at!=O||h!=0)return 4;
 for(int j=0;j<A;j++)if(cnt[j]!=cnt[other[j]])return 5;
 int n=0,maxHalf=0,maxCross=0;
 U down=0,up=0,left=0,right=0,count=0;
 bool lower=false;
 for(U i=home;i<T;++i){
    if((unsigned)at>=N)return 6;
    int r=sign((cnt[at]++)%10),next=(h+r)&3;
    if(at>=A){
       if(lower||n==N)return 7;
       if(at==O&&h==0){
          if(n)return 8;
          count+=(i>=t);
       }
       seq[n++]=other[at]*8+((-next)&3)*2+(r==1);
       if(i>=t)++left;
    }else{
       if(!lower){
          if(n%4!=2||h!=2||at<A-W)return 9;
          lower=true;
          if(i>=t){
             ++down;maxHalf=max(maxHalf,n);maxCross=max(maxCross,abs(at%W-55));
          }
       }
       if(!n||seq[--n]!=at*8+h*2+(r==1)){
          cerr<<"reflection "<<i<<" "<<at%W-55<<" "<<at/W-H<<" "<<h<<"\n";
          return 10;
       }
       if(i>=t)++right;
    }
    h=next;at+=delta[h];
    if(lower&&!n){
       if(at!=O||h!=0)return 11;
       if(i>=t)++up;
       lower=false;
    }
 }
 if(count!=finish-rank||at!=O+Y*W+X||h!=F||left+right!=T-t)return 12;
 for(int i=0;i<N;i++)if(cnt[i]!=rightState[i].n)return 13;
 cout<<t<<','<<T<<','<<count<<','<<left<<','<<right<<','<<down<<','<<up<<','<<2*maxHalf<<','<<maxCross<<','<<n<<','<<lower<<'\n';
}
