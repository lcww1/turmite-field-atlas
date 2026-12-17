// Complete finite-paint exclusion for short periods and a fixed rule prefix.
// A common rotation sets the initial head north. For a class representative u
// the time key at u of a departure at u+qv is i-qP. Compare full v, not gcd(v).
#include <iostream>
#include <string>
#include <array>
#include <algorithm>
using namespace std;
int main(){
  const string prefix="LLRLRRLLL";
  cout<<"P,closed,primitive,compatible\n";
  for(int p=2;p<=20;p+=2){
    int closed=0,primitive=0,ok=0;
    for(unsigned z=0;z<(1u<<p);z++){
      int x[20],y[20],h[20],a=0,b=0,d=0;
      for(int i=0;i<p;i++){
        x[i]=a;y[i]=b;d=(d+(((z>>i)&1)?1:3))&3;h[i]=d;
        if(d%2)a+=2-d;else b+=1-d;
      }
      if(d || !(a||b))continue;
      closed++;
      bool shorter=false;
      for(int j=1;j<p;j++)if(p%j==0){
        int i=j;while(i<p && h[i]==h[i%j])i++;
        if(i==p){shorter=true;break;}
      }
      if(shorter)continue;
      primitive++;
      char rule[20]={};copy(prefix.begin(),prefix.end(),rule);
      bool valid=true;
      for(int i=0;i<p&&valid;i++){
        int rank=0;
        for(int j=0;j<p;j++){
          int dx=x[j]-x[i],dy=y[j]-y[i];
          int q=a?dx/a:dy/b;
          if(q*a==dx && q*b==dy && j-q*p<i)rank++;
        }
        char c=(z>>i)&1?'R':'L';
        if(rule[rank] && rule[rank]!=c)valid=false;
        rule[rank]=c;
      }
      if(valid)ok++;
    }
    cout<<p<<","<<closed<<","<<primitive<<","<<ok<<"\n";
  }
}
