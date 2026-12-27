// All combinations of the differing digits on two home boards at the same clock.
// The visit count on unused cells is irrelevant. No symmetry reduction.
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <vector>
using namespace std;
constexpr int N=132*152;using Field=array<unsigned char,N>;
constexpr int at(int x,int y,int h){return ((y+76)*132+x+55)*4+h;}
constexpr int H=at(0,0,0),Z=at(48,7,1),O=at(44,3,1);
void check(bool b){if(!b)abort();}
int moveP(int p,int c){
    int k=p/4,x=k%132,y=k/132,h=(p+(c>=1&&c<=4?3:1))&3;
    x+=(h==1)-(h==3);y+=(h==0)-(h==2);
    check(unsigned(x)<132 && unsigned(y)<152);
    return 4*(132*y+x)+h;
}
bool linked(const Field& a){
    int p=H;
    for(int n=0;n<4*N;n++){
        p=moveP(p,a[p/4]);
        if(p==Z)return true;
        if(p==H)return false;
    }
    abort();
}
int main(){
    Field a,b;
    cin.read((char*)a.data(),N);cin.read((char*)b.data(),N);check(bool(cin));
    vector<int> c;
    for(int i=0;i<N;i++)if(a[i]!=b[i])c.push_back(i);
    check(c.size()==13);
    cout<<"mask,cut,x,y,h,digit,home_if_uncut,first_read,pose_prefix,first_divergence\n";
    vector<int> ref,longref;
    for(int mask=0;mask<8192;mask++){
        auto d=a;
        for(int j=0;j<13;j++)if(mask>>j&1)d[c[j]]=b[c[j]];
        int p=H;
        for(int t=0;t<231;t++){
            if(!mask)ref.push_back(p);
            check(p==ref[t] && (t==0||p!=H) && a[p/4]==b[p/4]);
            int r=d[p/4];d[p/4]=(r+1)%10;p=moveP(p,r);
        }
        check(p==O && d[p/4]==0 && !linked(d));d[p/4]=1;p=moveP(p,0);check(linked(d));
        int dt=0,cut=0,hit=0,first=0,same=0,last=-1,pos=-1;
        while(p!=H&&dt<40128){
            ++dt;
            if(!mask)longref.push_back(p);
            if(!first){if(dt<=int(longref.size())&&longref[dt-1]==p)same++;else first=dt;}
            if(p==Z&&!hit)hit=dt;
            int r=d[p/4];d[p/4]=(r+1)%10;int q=p;p=moveP(p,r);
            if((r==0||r==4)&&!linked(d)){cut=dt;pos=q;last=r;break;}
        }
        check(cut||p==H);
        cout<<mask<<','<<cut<<',';
        if(cut)cout<<pos/4%132-55<<','<<pos/4/132-76<<','<<pos%4<<','<<last<<",0,";
        else cout<<",,,,"<<dt+1<<',';
        cout<<hit<<','<<same<<','<<first<<'\n';
    }
}
