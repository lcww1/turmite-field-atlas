// Test primitive headings with horizontal or vertical axial drift of length two.
// Rotate the initial heading to north and retain all four choices of drift.
#include <iostream>
#include <array>
#include <string>
#include <vector>
#include <map>
#include <algorithm>
#include <cassert>
using namespace std;
int main(){
 for(int p:{4,20}){
   int copies=0,geo=0,compatible=0,all_rules=0;
   int x[20],y[20],h[20];
   for(unsigned z=0;z<(1u<<p);z++){
     int a=0,b=0,d=0;
     for(int i=0;i<p;i++){
       x[i]=a;y[i]=b;d=(d+(((z>>i)&1)?1:3))&3;h[i]=d;
       if(d%2)a+=2-d;else b+=1-d;
     }
     if(d || (a&&b) || abs(a)+abs(b)!=2)continue;
     copies++;
     bool primitive=true;
     for(int j=1;j<p;j++)if(p%j==0){
       int i=j;while(i<p && h[i]==h[i%j])i++;
       if(i==p)primitive=false;
     }
     if(!primitive)continue;
     geo++;
     map<pair<int,int>,vector<pair<int,int>>> lines;
     for(int i=0;i<p;i++){
       int k=a?x[i]:y[i],r=((k%2)+2)%2;
       lines[{a?y[i]:x[i],r}].emplace_back(i-((k-r)/(a?a:b))*p,i);
     }
     string seq(20,'?');
     bool valid=true;
     for(auto &kv:lines){
       auto &v=kv.second;sort(v.begin(),v.end());
       int j=0;
       for(auto item:v){
         char c=(z>>item.second)&1?'R':'L';
         if(seq[j]!='?' && seq[j]!=c)valid=false;
         seq[j++]=c;
       }
     }
     if(valid){
       all_rules++;
       bool ok=true;string base="LLRLRRLLL";
       for(int j=0;j<9;j++)if(seq[j]!='?' && seq[j]!=base[j])ok=false;
       if(ok)compatible++;
     }
   }
   cout<<p<<","<<copies<<","<<geo<<","<<all_rules<<","<<compatible<<"\n";
 }
}
