// Independent forward replay to a selected home. Work only from saved digits.
#include <cstdint>
#include <cstdio>
#include <stdexcept>
static unsigned char d[20064];
int main(){
 unsigned long long n;int j,h;
 if(scanf("%llu%d%d",&n,&j,&h)!=3 || getchar()!='\n'||fread(d,1,sizeof(d),stdin)!=sizeof(d))return 1;
 int dir[4]={132,1,-132,-1};
 while(n--){
  if((unsigned)j>=sizeof(d))return 2;
  int c=d[j]; d[j]=(c+1)%10;
  h=(h+((c>=1 && c<=4)?3:1))%4;
  int v=j+dir[h];if((h&1)&&v/132!=j/132)return 3;
  j=v;
 }
 if(j!=76*132+55 || h!=0)return 4;
 return fwrite(d,1,sizeof(d),stdout)!=sizeof(d);
}
