// A turn-based audit of every gap in the final interval, starting before the
// first failed discovery. North moves left in a column. Only turns and exits
// from the current gap determine the matches. No tolerance is used until the
// number of distinct sites on each line is final.
#include <algorithm>
#include <cassert>
#include <iostream>
#include <fstream>
#include <vector>
#include <cstdlib>
#include <cstdint>
#include <climits>
using namespace std;
using U=uint64_t;
constexpr int W=8192,M=W/2;
constexpr int step[]={-1,W,1,-W};
int X(int p){return p/W-M;}
int Y(int p){return M-p%W;}
int pos(int x,int y){return W*(M+x)+M-y;}
int rad(int p){return abs(X(p))+abs(Y(p)+1);}
int main(){
    ios::sync_with_stdio(false);cin.tie(nullptr);

    string name;
    int x,y,h,m,w;
    U t,r;
    cin>>name>>t>>m>>x>>y>>h>>r>>w;
    assert(name=="LLRR"&&w==W&&cin.get()=='\n'&&t==179162615624ULL&&m==8063729);
    int p=pos(x,y);
    vector<unsigned char> colour(W*W,255);
    for(int j=-M;j<M;j++){
        string row(W,' ');
        cin.read(row.data(),W);
        for(int i=-M;i<M;i++){
            unsigned char c=row[i+M];
            if(c==128){assert(i==-M||j==-M||i==M-1||j==M-1);continue;}
            assert(i>-M&&j>-M&&i<M-1&&j<M-1);
            assert(!c||(4<=c&&c<=7));
            colour[pos(i,j)]=c?1+c%4:0;
        }
    }
    assert(cin&&cin.get()==EOF&&!colour[p]);
    vector<unsigned> prior(W*W);
    vector<int> touched,active,arrivals;
    vector<int> n(W*2),net(W*2),centre(W*2),cost(W+2),pool(W+2);
    ofstream f("work/radii.csv");
    f<<"area,radius,clips,light,requests_above,pool_above\n";
    cout<<"area,opening,closing,returns,sites,sites32,O,quota0,retreat64\n";
    int count=0;
    U further=180000000000ULL;
    auto save=[&](string file){
        ofstream out("work/"+file+".bin",ios::binary);
        out<<"LLRR "<<t<<" "<<m<<" "<<X(p)<<" "<<Y(p)<<" "<<h<<" "<<r<<" "<<W<<"\n";
        for(int j=-M;j<M;j++){
            vector<unsigned char> row(W,128);
            if(j!=-M&&j!=M-1)for(int i=1;i<W-1;i++){
                int c=colour[pos(i-M,j)];
                assert(c<=4);
                row[i]=c?c+3:0;
            }
            out.write((char*)row.data(),W);
        }
        assert(out.flush());
    };
    while(t<250000000000ULL){
        assert(colour[p]==0);
        if(t>=further){
            save(to_string(further/1000000000));
            cerr<<"anchor "<<t<<" "<<m<<endl;
            further+=20000000000ULL;
        }
        colour[p]=2;h=(h+3)%4;p+=step[h];t++;++m;
        U start=t,lap=r;
        r+=(p==pos(0,0)&&!h);
        lap=r;
        while(colour[p]&&t<250000000000ULL){
            auto c=colour[p];
            assert(c<=4);
            int turn=c>=3?1:3;
            h=(h+turn)&3;
            colour[p]=1+c%4;
            int k=(h&1)?M+X(p):W+M+Y(p);
            unsigned before=prior[p];
            if(!before){
                if(n[k]++==0)active.push_back(k);
                touched.push_back(p);
            }
            unsigned packed=turn*4+h;
            if((before&15)==packed&&k!=W+M-1){
                bool outer=(h%2)?((X(p)>0)==(h==1)):((Y(p)>=0)==(h==0));
                arrivals.push_back((outer?1:-1)*(p*4+h));
            }
            prior[p]=(before&~15u)+16+packed;
            assert(prior[p]>=16);
            p+=step[h];++t;
            r+=(p==pos(0,0)&&!h);
        }
        if(colour[p]){
            cerr<<"unfinished "<<m<<" "<<start<<" "<<t<<" "<<touched.size()<<" "<<r-lap<<endl;
            break;
        }
        ++count;
        int O=0,last=0,s32=0;
        for(int a:arrivals){
            int v=abs(a)/4,dir=abs(a)%4,k=(dir%2)?M+X(v):W+M+Y(v);
            int z=net[k]+=(a>0?1:-1);
            int b=n[k]/8;
            if(z-b>centre[k]){
                ++centre[k];++O;
                int radius=rad(v+step[dir]);
                assert(a>0&&radius==rad(v)+1);
                last=max(last,radius);
                ++cost[radius];
            }
            if(z+b<centre[k])--centre[k];
        }
        for(int c:touched){
            if(prior[c]/16<=32){
                s32++;
                if(O){int v=rad(c);last=max(last,v);++pool[v];}
            }
            prior[c]=0;
        }
        int q=INT_MAX,d=0;
        if(O){
            assert(r>lap);
            int demand=0,supply=0,j=last+1;
            long long avail=0;
            for(int i=last;i>=0;i--){
                demand+=cost[i];supply+=pool[i];
                if(false)f<<m<<','<<i<<','<<cost[i]<<','<<pool[i]<<','<<demand<<','<<supply<<'\n';
                if(!demand)continue;
                q=min(q,supply/demand);
                while(j>0&&avail<64LL*demand)avail+=pool[--j];
                d=max(d,i-j);
            }
            if(64LL*O>s32)d=-1;
            assert(demand==O&&supply==s32);
            if(d||64LL*O>touched.size()||1LL*O*O>40LL*s32){
                demand=supply=0;
                for(int i=last;i>=0;i--){
                    demand+=cost[i];supply+=pool[i];
                    if(cost[i]||pool[i])f<<m<<','<<i<<','<<cost[i]<<','<<pool[i]<<','<<demand<<','<<supply<<'\n';
                }
            }
            for(int i=0;i<=last;i++)pool[i]=cost[i]=0;
        }else q=0;
        cout<<m<<','<<start<<','<<t<<','<<r-lap<<','<<touched.size()<<','<<s32<<','<<O<<','<<q<<','<<d<<'\n';
        if(count%25000==0||m==7472366||m==8063730){
            cerr<<t<<" "<<count<<" "<<m<<" "<<s32<<" "<<O<<" "<<q<<" "<<d<<endl;
            cout.flush();f.flush();
        }
        for(int k:active)n[k]=net[k]=centre[k]=0;
        active.clear();touched.clear();arrivals.clear();
    }
    assert(t==250000000000ULL);
    save("shell-final");
    assert(f&&cout.flush());
    cerr<<"done "<<count<<" "<<t<<" "<<m<<endl;
}
