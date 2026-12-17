// Physical x-major replay. Rewind all writes exactly before the intervention.
// Stops immediately when either coordinate reaches absolute value 32766.
#include <iostream>
#include <cstdint>
#include <string>
#include <vector>
#include <cassert>
#include <algorithm>
using namespace std;
using T=long long;
using B=uint8_t;
struct Ant{
    int x=0,y=0,h=0;
    T t=0;
    B *field;
    Ant(){field=(B*)calloc(65536ULL*65536,1);assert(field);}
    ~Ant(){free(field);}
    B &cell(){return field[((T)(x+32768)<<16)+(y+32768)];}
    int read(){return cell()%21;}
    void step(const string &w){
        int c=read();
        h=(h+(w[c]=='R'?1:3))%4;
        cell()=c+1;
        if(h%2)x+=2-h;else y+=1-h;
        ++t;
    }
    bool guard(){return abs(x)>=32766||abs(y)>=32766;}
};
void nominate(const vector<B>&hist,T when){
    int m=hist.size(),len=min(3*65536,m),base=m-len;
    vector<int>fail(len,0);
    // Find a repeated suffix of at least three full periods. KMP on
    // reversed heading sequence covers periods even at the first landmark.
    int p=0;
    for(int i=1;i<len;++i){
        int j=fail[i-1];
        while(j&&hist[m-1-i]!=hist[m-1-j])j=fail[j-1];
        fail[i]=j+(hist[m-1-i]==hist[m-1-j]);
        int q=i+1-fail[i];
        if(3*q<=i+1)p=q;
    }
    if(!p||p>65536)return;
    int x=0,y=0;
    for(int i=m-p;i<m;++i){int h=hist[i];if(h%2)x+=2-h;else y+=1-h;}
    if(x||y)cout<<"candidate "<<when<<" "<<p<<" "<<x<<" "<<y<<"\n";
}
int main(int argc,char **argv){
    assert(argc==4);
    string w=argv[1];assert(w.size()==21);
    T stop=stoll(argv[2]),at=-1;
    int k=stoi(argv[3]),read=-1,x=0,y=0,h=0;
    assert(k<21);
    {
        Ant a;
        while(a.t<stop){
            assert(!a.guard());
            if(a.read()>=k){at=a.t;read=a.read();x=a.x;y=a.y;h=a.h;}
            a.step(w);
        }
    }
    cout<<"suffix "<<at+1<<" "<<read<<" "<<x<<" "<<y<<" "<<h<<"\n";
    if(at<0)return 0;
    Ant b;
    while(b.t<at)b.step(w);
    assert(b.read()==read&&b.x==x&&b.y==y&&b.h==h);
    w[read]=w[read]=='L'?'R':'L';
    vector<B>hist;
    for(int n:{8192,65536,262144,1048576,2097152,4194304,8388608,16777216,33554432,67108864}){
        while(b.t<at+n&&!b.guard()){
            b.step(w);hist.push_back(b.h);
        }
        if(b.guard()){nominate(hist,b.t);cout<<"guard "<<b.t<<"\n";break;}
        if(n>1048576)nominate(hist,b.t);
    }
    cout<<"end "<<b.t<<"\n";
}
