// A separate transposed-plane implementation for resuming the clockwise K=21 walk.
// Reads one unwrapped departure-count field. A new arrival or physical cap stops the walk.
#include <array>
#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;
using Int=uint64_t;
constexpr int W=128;
constexpr int step[4]={1,W,-1,-W};
constexpr int index_of(int x,int y){return (x+W/2)*W+y+W/2;}
constexpr int X(int i){return i/W-W/2;}
constexpr int Y(int i){return i%W-W/2;}
constexpr int lead(Int c){
    int old=int(c%23);
    return old<=1?1-old:(old<22?21-old:2);
}
static Int value[W*W];
static void ensure(bool b,const string& why){if(!b)throw runtime_error(why);}
int main(int argc,char**argv)try {
    if(argc!=4)return 1;
    ifstream source(argv[1]);
    const Int cap=stoull(argv[2]);
    ofstream out(argv[3]);
    Int r,t;
    int x,y,h,marks;
    source>>r>>t>>x>>y>>h>>marks;
    ensure(bool(source)&&t<cap&&cap<=8000000000000ULL&&abs(x)<60&&abs(y)<60
           &&h>=0&&h<4&&marks>0&&marks<=W*W,"start");
    int p=index_of(x,y);
    for(int i=0;i<marks;++i){
        Int count; source>>x>>y>>count;
        ensure(bool(source)&&count>0&&abs(x)<60&&abs(y)<60&&!value[index_of(x,y)],"input");
        value[index_of(x,y)]=count;
    }
    string excess;
    ensure(!(source>>excess)&&value[p]>0,"nonempty head");
    auto emit=[&](){
        unsigned distinct=0; Int total=0,rights=0;
        out<<r<<" "<<t<<" "<<X(p)<<" "<<Y(p)<<" "<<h<<" "<<marks<<'\n';
        for(int j=0;j<W*W;++j)if(value[j]){
            Int c=value[j],k=c%23;
            total+=c;rights+=2*(c/23)+(k>1)+(k>21);++distinct;
            out<<X(j)<<" "<<Y(j)<<" "<<c<<'\n';
        }
        out.flush();
        ensure(bool(out)&&total==t&&rights==r&&distinct==unsigned(marks)&&Int(h)==((2*r-t)&3),"summary");
    };
    emit();
    const Int period=1000000000ULL;
    Int next=(r/period+1)*period;
    while(t<cap && value[p]){
        if(abs(X(p))>=60||abs(Y(p))>=60)throw runtime_error("grid guard");
        const int a=p, b=p+step[(h+3)%4], c=b-step[h], d=a-step[h];
        const Int A=value[a],B=value[b],C=value[c],E=value[d];
        const int first=min(min(4*lead(A),4*lead(B)+1),min(4*lead(C)+2,4*lead(E)+3));
        const int moves=first+1;
        if(__builtin_expect(!B||!C||!E||t+Int(moves)>cap,0)){
            for(int j=0;j<moves && t<cap && value[p];++j){
                const int u=int(value[p]++%23);
                const bool right=u==1||u==21;
                ensure(right==(j==first),"literal boundary");
                h=(h+(right?1:3))&3;
                p+=step[h];
                ++t;r+=right;
            }
        } else {
            const int pos[4]={a,b,c,d};
            value[a]=A+(moves+3)/4;
            value[b]=B+(moves+2)/4;
            value[c]=C+(moves+1)/4;
            value[d]=E+moves/4;
            h=(h+6-(moves&3))&3;
            p=pos[first&3]+step[h];
            t+=moves;
            ++r;
        }
        if(__builtin_expect(r==next && t<cap && value[p],0)){
            emit();next+=period;
        }
    }
    ensure(t==cap||value[p]==0,"end");
    emit();
    cout<<r<<" "<<t<<" "<<X(p)<<" "<<Y(p)<<" "<<h<<" "<<marks+!value[p]<<endl;
    return 0;
} catch(const exception& e) {cerr<<e.what()<<endl;return 2;}
