// Whole-walk test of terminal directional bias. 0 means virgin, 1..4 are
// the four phases. North decreases the row index. No aligned pairs or clipping.
#include <algorithm>
#include <cassert>
#include <iostream>
#include <cstdint>
#include <vector>
#include <fstream>
using namespace std;
using N=int64_t;
constexpr int W=8192,H=W/2,origin=(H-1)*W+H;
constexpr int inc[]={-W,1,W,-1};
int x(int p){return p%W-H;}
int y(int p){return H-1-p/W;}
int rho(int p){return abs(x(p))+abs(y(p)+1);}
int main(int argc,char**argv){
    assert(argc==3);
    string out=argv[1]; N stop=stoll(argv[2]);
    vector<unsigned char> tape(W*W);
    for(int j=0;j<W;j++)
        tape[j]=tape[(W-1)*W+j]=tape[j*W]=tape[j*W+W-1]=255;
    vector<N> net(2*W);
    vector<int> Keys;
    vector<unsigned char> lines(2*W);
    int p=origin,h=0;
    int xl=0,xr=0,yb=0,yt=0;
    N t=0,m=0,r=0,longer=0,over=0,full=0;
    auto snapshot=[&](string label){
        ofstream f(out+"-"+label+".bin",ios::binary);
        f<<"LLRR "<<t<<" "<<m<<" "<<x(p)<<" "<<y(p)<<" "<<h<<" "<<r<<" "<<W<<"\n";
        for(int j=-H;j<H;++j){
            vector<unsigned char> row(W,128);
            if(j!=-H&&j!=H-1)for(int i=1;i<W-1;i++){
                unsigned c=tape[(H-1-j)*W+i];
                assert(c<=4);
                row[i]=c?c+3:0;
            }
            f.write((char*)row.data(),W);
        }
        assert(f.flush());
    };
    ofstream g(out+".csv"),log(out+"-state.txt");
    g<<"area,opening,closing,returns,span,X,V,Y,row_net,variation,load,rho,rho_end\n";
    N next=5000000000LL;
    while(t<stop){
        assert(!tape[p]);
        if(t==129999622123LL||t==157152880611LL||t==179162615624LL)snapshot(to_string(t));
        if(t>=next){cerr<<t<<" "<<m<<" "<<longer<<" "<<over<<endl;next+=5000000000LL;g.flush();}
        ++m;
        xl=min(xl,x(p));xr=max(xr,x(p));yb=min(yb,y(p));yt=max(yt,y(p));
        tape[p]=2;h=(h+3)%4;p+=inc[h];++t;r+=p==origin&&!h;
        N opening=t,before=r,X=0,V=0,Y=0,R=0;
        int initial=rho(p);
        while(t<stop&&tape[p]){
            const unsigned c=tape[p];
            assert(c<=4);
            tape[p]=c%4+1;
            h=(h+(c<=2?3:1))&3;
            int k=(h%2)?p%W:W+p/W;
            if(!lines[k]){lines[k]=1;Keys.push_back(k);}
            X+=k==H&&h==1;
            V+=k==W+H;
            net[k]+=(h<2?1:-1);
            p+=inc[h];++t;
            r+=p==origin&&!h;
        }
        if(tape[p]){
            log<<"unfinished "<<m<<" "<<opening<<" "<<t<<" "<<r-before<<"\n";
            break;
        }
        ++full;
        N rowNet=net[W+H];
        for(int k:Keys){
            R+=abs(net[k]);
            if(k!=W+H){
                bool positive=k<W?k<=H:k>W+H;
                Y+=max(N(0),positive?-net[k]:net[k]);
            }
            lines[k]=0;net[k]=0;
        }
        Keys.clear();
        N n=t-opening,span=max(xr-xl,yt-yb)+1,load=X+V+Y;
        assert(load<=n&&span<=m);
        assert(R==2*X+V+initial-rho(p)+2*Y+abs(rowNet));
        assert(n<=span*(2*m+2*load));
        if(n>m){
            ++longer;over+=load>m;
            g<<m<<','<<opening<<','<<t<<','<<r-before<<','<<span<<','<<X<<','<<V<<','<<Y<<','<<rowNet<<','<<R<<','<<load<<','<<initial<<','<<rho(p)<<'\n';
        }
    }
    snapshot("final");
    log<<"state "<<t<<" "<<m<<" "<<x(p)<<" "<<y(p)<<" "<<h<<" "<<r<<"\n";
    log<<"complete "<<full<<" longer "<<longer<<" load_exceeded "<<over<<"\n";
    assert(g.flush()&&log.flush());
}
