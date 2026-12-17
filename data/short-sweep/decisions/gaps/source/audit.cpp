// Physical LLRR phase audit. Increasing x contiguous, y increasing north.
// Read an LLRR state just before a virgin departure. Parameters are the
// output prefix and stop time in moves. Clipping signs point inward.
#include <algorithm>
#include <cassert>
#include <cstdlib>
#include <cstdint>
#include <iostream>
#include <fstream>
#include <string>
#include <vector>
#include <limits>
#include <climits>
using namespace std;
using I = int64_t;
constexpr int W=8192,H=W/2,home=H*(W+1),gate=home-W,row=W+H-1;
constexpr int inc[]={W,1,-W,-1};
int X(int p){return p%W-H;}
int Y(int p){return p/W-H;}
int radius(int p){return abs(X(p))+abs(Y(p)+1);}
int key(int p,int h){return h%2?p%W:p/W+W;}
int dir(int p,int h){return (h<2?1:-1)*((h%2?X(p)<=0:Y(p)<-1)?1:-1);}
struct Line {
    int sites=0;
    I raw=0,score=0,low=0,high=0,balance=0,inside=0,outside=0;
    void add(int z){
        score+=z;low=min(low,score);high=max(high,score);
        balance+=z;
        if(balance>sites/8){++inside;--balance;}
        if(balance< -sites/8){++outside;++balance;}
    }
};
int main(int argc,char**argv){
    assert(argc==3);
    ios::sync_with_stdio(false);cin.tie(nullptr);
    string out=argv[1];
    I end=stoll(argv[2]);
    ofstream details(out+".csv"),full(out+"-all.csv"),log(out+"-state.txt");
    full<<"area,opening,closing,returns,sites,sites32,O,quota0,retreat64\n";
    details<<"area,opening,closing,returns,sites,sites32,O,quota0,retreat64,gate_south,U,Q,orphans,empty,extra,B,E,J,I,D,T,Z,A,east0,vertical,rho,rho_end,T_abs,Z_neg,gate_sites,gate_width,other_width,C,tight_radius,slack12\n";
    string code;
    int h,x,y,m,w;
    I t,r;
    cin>>code>>t>>m>>x>>y>>h>>r>>w;
    assert(code=="LLRR"&&w==W&&cin.get()=='\n'&&t<end);
    vector<unsigned char> field(W*W);
    cin.read((char*)field.data(),W*W);
    assert(cin&&cin.get()==EOF);
    int p=home+y*W+x;
    auto snapshot=[&](string label){
        ofstream f(out+"-"+label+".bin",ios::binary);
        f<<"LLRR "<<t<<" "<<m<<" "<<X(p)<<" "<<Y(p)<<" "<<h<<" "<<r<<" "<<W<<"\n";
        f.write((char*)field.data(),W*W);
        assert(f.flush());
    };
    int ever=0;
    for(int j=0;j<W*W;j++){
        if(j%W==0||j%W==W-1||j/W==0||j/W==W-1)assert(field[j]==128);
        else {
            assert(field[j]==0||(field[j]>=4&&field[j]<=7));
            ever+=field[j]!=0;
        }
    }
    assert(ever==m);
    vector<uint32_t> prev(W*W);
    vector<int> cells,active,pairs,demand(W+2),pool(W+2),tails(W+3);
    vector<Line> lines(2*W);
    vector<pair<int,I>> mirrors;
    int count=0,large=0;
    I next=180000000000LL;
    while(t<end){
        assert(field[p]==0&&p!=gate&&r%2==0);
        if(t==157152880611LL||t==179162615624LL) snapshot(to_string(t));
        if(t>=next){snapshot(to_string(next/1000000000));next+=20000000000LL;}
        field[p]=5;++m;++t;h=(h+3)%4;p+=inc[h];r+=p==home&&h==0;
        assert(!(r%2));
        const I a=t,laps=r;
        const int rho=radius(p);
        I south=0,vertical=0,east=0,U=0,Q=0,orphans=0,empty=0,extra=0;
        int below=0;
        I lastOrigin=-1,expectedSpan=-1;
        while(field[p]!=0&&t<end){
            const unsigned c=field[p];assert(c<8);
            const int k0=X(p),j0=Y(p);
            if(j0==0&&(r&1)&&k0&&!(k0%2)){
                assert(h==2&&lastOrigin>=0);
                mirrors.emplace_back(k0,t-lastOrigin);
                ++U;
            }
            field[p]=(c==7?4:c+1);
            h=(h+(c>=6?1:3))&3;
            int q=key(p,h);
            auto& line=lines[q];
            uint32_t u=prev[p];
            if(!u){
                if(!line.sites++)active.push_back(q);
                cells.push_back(p);
            }
            if(q==row){
                ++vertical;
                if(!k0) south+=h==2;
                else{
                    assert(h==2&&!(k0%2)&&(c&1)==(r&1));
                    if(r&1){
                        int index=int(mirrors.size())-1-below++;
                        assert(index>=0&&mirrors[index].first==k0);
                        I expected=mirrors[index].second+(t-lastOrigin)+1;
                        if(expectedSpan>=0)assert(expected==expectedSpan);
                        else expectedSpan=expected;
                        orphans+=!u;
                        Q+=u!=0;
                    }
                }
            }else{
                east+=k0==0&&h==1;
                line.raw+=dir(p,h);
            }
            if((c&1)&&u&&(u&3)==unsigned(h)){
                assert(prev[p+inc[h]]);
                if(q==row)line.add(h==0?1:-1);
                else pairs.push_back(p*4+h);
            }
            assert(u<UINT32_MAX-7);
            prev[p]=(u&~3U)+4+h;
            p+=inc[h];++t;
            if(p==home&&!h){
                if(r&1){
                    assert(below==(int)mirrors.size());
                    if(expectedSpan>=0)assert(t-lastOrigin==expectedSpan);
                    empty+=below==0;extra+=max(0,below-1);
                    mirrors.clear();below=0;expectedSpan=-1;
                }
                ++r;lastOrigin=t;
            }
        }
        if(field[p]){
            log<<"unfinished "<<m<<" "<<a<<" "<<t<<" "<<cells.size()<<" "<<r-laps<<"\n";
            break;
        }
        ++count;
        I nr=r-laps,B=nr/2-south/2;
        assert(!(r%2)&&B>=0&&U==Q+orphans&&U==nr/2-empty+extra);
        I E=0,J=0,T=0,Z=0,in=0,O=0,D=0,T_abs=0,Z_neg=0,other_width=0;
        int top=0;
        for(int e:pairs){
            auto& l=lines[key(e/4,e%4)];
            const I before=l.outside;
            l.add(dir(e/4,e%4));
            if(l.outside!=before){
                int j=radius(e/4+inc[e%4]);
                assert(j==radius(e/4)+1&&j<=W);
                ++demand[j];top=max(top,j);
            }
        }
        for(int k:active)if(k!=row){
            const auto& l=lines[k];
            I excess=max(l.inside,l.outside);
            assert(l.balance+l.inside-l.outside==l.score);
            assert(l.high-l.low<=2*(l.sites/8)+excess);
            other_width+=l.high-l.low;
            E+=excess;J+=l.sites/8;
            in+=l.inside;O+=l.outside;D+=max(I(0),l.outside-l.inside);
            T+=l.raw-2*l.score;Z+=l.balance;
            T_abs+=abs(l.raw-2*l.score);Z_neg+=max(I(0),-l.balance);
        }
        const auto& g=lines[row];
        I A=2*east+vertical;
        I s=cells.size(),GW=g.high-g.low;
        assert(GW<=max(B,Q)&&8*J+g.sites<=s);
        assert(E==in+D&&D<=O);
        assert(2*(in-O)==A+rho-radius(p)-T-2*Z);
        assert(2*E==A+rho-radius(p)-T-2*Z+2*O+2*D);
        assert(s+E+B<=t-a);
        int light=0;
        for(int cell:cells){
            if(prev[cell]/4<=32){
                ++light;
                if(O){int j=radius(cell);++pool[j];top=max(top,j);}
            }
            prev[cell]=0;
        }
        int budget=0,retreat=0,tight=-1;
        I slack=numeric_limits<I>::max();
        if(O){
            for(int j=top;j>=0;j--)tails[j]=pool[j]+tails[j+1];
            int asks=0;
            budget=INT_MAX;
            for(int j=top;j>=0;j--){
                asks+=demand[j];
                if(!demand[j])continue;
                budget=min(budget,tails[j]/asks);
                I diff=tails[max(0,j-12)]-64LL*asks;
                if(diff<slack){slack=diff;tight=j;}
                while(retreat<j&&tails[j-retreat]<64LL*asks)++retreat;
            }
            assert(asks==O&&tails[0]==light);
            if(64*O>light)retreat=-1;
            fill_n(pool.begin(),top+1,0);
            fill_n(demand.begin(),top+1,0);
            fill_n(tails.begin(),top+1,0);
        }
        auto emit=[&](ostream& f){f<<m<<','<<a<<','<<t<<','<<nr<<','<<s<<','<<light<<','<<O<<','<<budget<<','<<retreat;};
        emit(full);full<<'\n';
        if(t-a>m){
            ++large;
            emit(details);
            for(I v:{south,U,Q,orphans,empty,extra,B,E,J,in,D,T,Z,A,east,vertical,I(rho),I(radius(p)),T_abs,Z_neg,I(g.sites),GW,other_width,GW+other_width,I(tight),(O?slack:I(0))})details<<','<<v;
            details<<'\n';
        }
        for(int k:active)lines[k]={};
        cells.clear();active.clear();pairs.clear();
        if(count%25000==0||count==1){
            cerr<<t<<" "<<m<<" "<<count<<" "<<large<<" "<<r<<endl;
            assert(details.flush()&&full.flush());
        }
    }
    assert(t==end);
    snapshot("final");
    log<<"state "<<t<<" "<<m<<" "<<X(p)<<" "<<Y(p)<<" "<<h<<" "<<r<<"\n";
    log<<"complete "<<count<<" longer "<<large<<"\n";
    assert(full.flush()&&details.flush()&&log.flush());
}

