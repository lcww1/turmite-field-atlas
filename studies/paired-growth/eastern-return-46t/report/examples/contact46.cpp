// One ant, exact physical steps. Input from contact46.py on standard input.
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
using U=std::uint64_t;
constexpr int width=132, area=20064;
constexpr U start=45053984503368ULL, home=45065628085636ULL, end=45065628085775ULL;
using Grid=std::array<unsigned char,area>;
void need(bool b){if(!b)std::exit(1);}
int main(int argc,char**argv){
    need(argc==2);
    const std::string mode=argv[1];
    const bool hold=mode=="suppressed",natural=mode=="natural";
    need(natural||hold||mode=="one"||mode=="ready");
    Grid d,in,goal;
    for(auto g:{&d,&in,&goal})need(std::fread(g->data(),1,area,stdin)==area);
    for(int j=0;j<area;++j)if(in[j]){
        auto& c=d[j];
        if(mode=="one"&&c!=4&&c!=0)c=(c+1)%10;
        if(mode=="ready")c=(c>=1&&c<=4)?4:0;
    }
    int x=0,y=0,h=0;
    constexpr int dx[4]={0,1,0,-1},dy[4]={1,0,-1,0};
    for(U t=start;t<=end;++t){
        need(x>=-55&&x<=76&&y>=-76&&y<=75);
        if(t==home&&natural)need(x==0&&y==0&&h==0&&goal==d);
        const int j=(y+76)*width+x+55;
        auto c=d[j];
        if(in[j]){
            std::printf("%llu %d %d %d %d\n",static_cast<unsigned long long>(t),x,y,h,int(c));
            if(!hold&&(c==0||c==4))return 0;
        }
        if(!hold||!in[j])d[j]=(c+1)%10;
        h=(h+(c>=1&&c<=4?3:1))&3;
        x+=dx[h];y+=dy[h];
    }
    return hold?0:1;
}
