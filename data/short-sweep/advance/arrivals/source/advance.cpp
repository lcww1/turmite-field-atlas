// Resume a gap-three-separation pair R at indices 1 and n-2.
// Positive y is north. The stored board counts all departures, unreduced.
#include <iostream>
#include <fstream>
#include <algorithm>
#include <stdexcept>
#include <cstdint>
#include <string>
using namespace std;
using U=uint64_t;
constexpr int W=384, origin=(1+W)*192;
constexpr int step[]={W,1,-W,-1};
static U b[W*W];
int east(int i){return i%W-192;}
int north(int i){return i/W-192;}
static void check(bool b){if(!b)throw runtime_error("check failed");}
template<int n> void advance(const string &from, U cap, const string &output){
    ifstream f(from);
    ofstream csv(output+".csv"), state(output+".state"), log(output+".log");
    U t,r;
    int x,y,h,k; f>>r>>t>>x>>y>>h>>k;
    check(f && t<cap && cap<=20000000000000ULL && k>0 && k<100000 && h>=0 && h<4 && abs(x)<190 && abs(y)<190);
    int p=origin+x+W*y, l=x,e=x,s=y,a=y;
    for(int j=0;j<k;j++){
        U v; f>>x>>y>>v;
        check(f && abs(x)<190 && abs(y)<190 && v && v<=t && !b[origin+x+W*y]);
        b[origin+x+W*y]=v;
        l=min(l,x); e=max(e,x); s=min(s,y); a=max(a,y);
    }
    string extra; check(!(f>>extra));
    int area=k+!b[p]; U start=t;
    auto emit=[&](ostream& out){
        out<<r<<" "<<t<<" "<<east(p)<<" "<<north(p)<<" "<<h<<" "<<area-!b[p]<<"\n";
        int count=0; U time=0,turns=0;
        for(int i=0;i<W*W;++i)if(U m=b[i]){
            ++count;time+=m;turns+=2*(m/n)+(m%n>1)+(m%n>n-2);
            out<<east(i)<<" "<<north(i)<<" "<<m<<"\n";
        }
        check(out && count+!b[p]==area && time==t && turns==r && U(h)==((2*r-t)&3));
    };
    auto report=[&](){
        log<<r<<" "<<t<<" "<<east(p)<<" "<<north(p)<<" "<<h<<" "<<area<<" "<<l<<" "<<e<<" "<<s<<" "<<a<<endl;
        check(bool(log));
    };
    auto wait=[](U z){
        int j=z%n;
        return (j<=1?1-j:j<=n-2?n-2-j:n+1-j);
    };
    report(); emit(state);
    csv<<"area,t,rights,x,y,h,west,east,south,north\n";
    U next=t+10000000000ULL;
    while(t<cap && max(max(-l,e),max(-s,a))<150){
        int q=p+step[(h+3)&3],w=q-step[h],z=p-step[h];
        U P=b[p],Q=b[q],R=b[w],S=b[z];
        int m=min(min(4*wait(P),4*wait(Q)+1),min(4*wait(R)+2,4*wait(S)+3));
        int idx[]={p,q,w,z};
        int dest=idx[m&3]+step[(h+5-m%4)&3];
        if(__builtin_expect(Q&&R&&S&&b[dest]&&t+m<cap,1)){
            b[p]=P+(m+4)/4;
            b[q]=Q+(m+3)/4;
            b[w]=R+(m+2)/4;
            b[z]=S+(m+1)/4;
            h=(h+5-(m%4))&3;
            p=dest; t+=m+1; ++r;
        } else {
            for(int j=0;j<=m && t<cap;++j){
                int v=b[p]++%n;
                bool right=v==1||v==n-2;
                check(right==(j==m));
                h=(h+(right?1:3))&3;
                p+=step[h];++t;r+=right;
                if(!b[p]){
                    ++area; x=east(p);y=north(p);
                    l=min(l,x); e=max(e,x); s=min(s,y); a=max(a,y);
                    csv<<area<<','<<t<<','<<r<<','<<x<<','<<y<<','<<h<<','<<l<<','<<e<<','<<s<<','<<a<<'\n';
                    if(max(max(-l,e),max(-s,a))>=150)break;
                }
            }
        }
        if(__builtin_expect(t>=next,0)){report();csv.flush();next+=10000000000ULL;}
    }
    report(); emit(state);
    check(start<t && csv && state && log);
}
int main(int argc,char**argv){
    if(argc!=5)return 1;
    switch(stoi(argv[1])){
    case 22:advance<22>(argv[2],stoull(argv[3]),argv[4]);break;
    case 23:advance<23>(argv[2],stoull(argv[3]),argv[4]);break;
    case 24:advance<24>(argv[2],stoull(argv[3]),argv[4]);break;
    default:return 2;
    }
}
