#define main unused
#include "segment.cpp"
#undef main
int main(){
    Board s;
    s.load("input/1000000000000.snap");
    const U end=1160000000000ULL;
    assert(s.t==1000000000000ULL&&s.n==13369&&s.a[s.p]);
    constexpr int jump[4]={-1,W,1,-W};
    ofstream f("output/early.events");
    U n=s.n, t=s.t;
    int d=s.d,p=s.p;
    auto a=s.a.data();
    while(t<end){
        for(U k=0;k<10000000000ULL;k++){
            unsigned c=a[p];
            c-=18*(c==18);
            a[p]=c+1;
            d=(d+(word[c]=='R'?1:3))&3;
            p+=jump[d];++t;
            if(!a[p]){
                assert(abs(X(p))<H-1&&abs(Y(p))<H-1);
                f<<++n<<','<<t<<','<<X(p)<<','<<Y(p)<<','<<d<<endl;
            }
        }
        cerr<<t<<" "<<n<<" "<<X(p)<<" "<<Y(p)<<" "<<d<<endl;
    }
    ofstream out("output/early.end");
    out<<t<<" "<<n<<" "<<X(p)<<" "<<Y(p)<<" "<<d<<"\n";
    for(int y=1-H;y<=H;y++) for(int x=-H;x<H;x++) if(a[indexof(x,y)])
        out<<x<<" "<<y<<" "<<int(a[indexof(x,y)])<<"\n";
    assert(out && f);
    return 0;
}
