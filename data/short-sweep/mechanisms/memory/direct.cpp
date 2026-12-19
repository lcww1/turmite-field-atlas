// Decode the literal turn blocks in time order and group by actual lattice coordinate.
// This checker uses no corner enumeration, interpolation or polygon.py.
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
#include <cassert>
#include <cstdint>
using namespace std;
using I=int64_t;
struct Entry { I time; int rank; };
struct Point { int x,y,old; };
struct Piece {
    int dx,dy,loX=0,hiX=0,loY=0,hiY=0;
    vector<Point> v;
    bool repeat;
};
int main(){
    int x0,y0,h0,dx,dy,parts,N,alpha;
    string word,small;
    cin>>word>>small>>x0>>y0>>h0>>dx>>dy>>parts>>N>>alpha;
    vector<Piece> data;
    int dirsX[]={0,1,0,-1},dirsY[]={1,0,-1,0};
    int h=h0,B=0,X=x0,Y=y0,rx=dx,ry=dy,q=abs(dx);
    I F=0,J=0;
    for(int index=0;index<parts;index++){
        string digits;
        Piece piece;
        cin>>piece.repeat>>digits;
        if(digits=="-") digits="";
        int x=0,y=0,d=h;
        for(char c:digits){
            int a=c>='a'? c-'a'+10:c>='A'?c-'A'+10:c-'0';
            assert(a>=0&&a<21);
            B=max(B,max(abs(X+x),abs(Y+y)));
            piece.loX=min(piece.loX,x);piece.hiX=max(piece.hiX,x);
            piece.loY=min(piece.loY,y);piece.hiY=max(piece.hiY,y);
            piece.v.push_back({x,y,a});
            h=(h+(word[a]=='L'?3:1))%4;x+=dirsX[h];y+=dirsY[h];
        }
        piece.dx=x;piece.dy=y;
        if(piece.repeat){
            assert(h==d&&abs(rx)==q&&abs(ry)==q&&(x==0||y==0));
            rx+=x;ry+=y;
            assert(abs(rx)==q&&abs(ry)==q);J+=digits.size();
        }else{F+=digits.size();X+=x;Y+=y;}
        data.push_back(std::move(piece));
    }
    assert(X==x0+dx&&Y==y0+dy&&h==h0&&rx==dx&&ry==dy);
    auto T=[&](I m){return F*m+J*m*(m-1)/2;};
    int K=(B+q-1)/q;
    int r=q*N,R=r+q-1,side=2*R+1;
    vector<Entry> last(4LL*q*side);
    I count=0,nsites=0,miss=0,load[2]={},peak[2]={};
    for(int m=N-K;m<=N+K;m++){
        int x=x0+dx*m,y=y0+dy*m;
        I t=T(m);
        for(auto& p:data) for(int j=0;j<(p.repeat?m:1);j++){
            if(x+p.loX<=R&&x+p.hiX>=-R&&y+p.loY<=R&&y+p.hiY>=-R&&
              (x+p.loX<=-r||x+p.hiX>=r||y+p.loY<=-r||y+p.hiY>=r)){
                I clk=t;
                for(auto v:p.v){
                    int a=x+v.x,b=y+v.y,d=max(abs(a),abs(b));
                    if(r<=d&&d<=R){
                        int face=abs(a)>=abs(b)?(a>=0?0:1):(b>=0?2:3);
                        auto& cell=last[((d-r)*4+face)*side+R+(face<2?b:a)];
                        int k=cell.rank++;
                        assert(k==v.old&&word[k]==small[k%small.size()]);
                        if(!k) nsites++;
                        else{
                            I age=clk-cell.time;
                            assert(age>0);
                            for(int i=0;i<2;i++) if(!i||k%small.size()){
                                load[i]+=age;peak[i]=max(peak[i],age);
                            }
                            if(k%small.size() && (__int128)J*age*age > (__int128)2*alpha*alpha*clk) miss++;
                        }
                        cell.time=clk;count++;
                    }
                    ++clk;
                }
            }
            x+=p.dx;y+=p.dy;t+=p.v.size();
        }
        assert(x==x0+dx*(m+1)&&y==y0+dy*(m+1)&&t==T(m+1));
    }
    cout<<count<<" "<<nsites<<" "<<miss<<" "<<load[0]<<" "<<load[1]<<" "<<peak[0]<<" "<<peak[1]<<endl;
}
