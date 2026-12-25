// Extract only complete home trips that touch the pair, verifying the
// entire block by cumulative departures, last-write stamps and pose.
#include <iostream>
#include <stdexcept>
#include <cstdint>
using U=uint64_t;
constexpr int W=132,N=20064,H=W*76+55,A=H+10*W+47,B=A-W;
constexpr int step[]={W,1,-W,-1},turn[]={1,3,3,3,3,1,1,1,1,1};
struct Cell {U count,stamp;};
Cell board[N];
unsigned char d[N];
int poses[2*N];
void check(bool b){if(!b) throw std::runtime_error("pair block");}
int main(){
    U t,end;
    int x,y,h;
    check(bool(std::cin>>t>>end>>x>>y>>h)&&std::cin.get()=='\n');
    std::cin.read((char*)board,sizeof(board));check(std::cin.gcount()==sizeof(board));
    int j=H+y*W+x;
    U start=t;
    bool active=false, valid=false;
    int n=0;
    for(;t<end;++t){
        if(j==H && !h){
            if(active){
                check(valid);
                for(int i=0;i<N;i++)d[i]=board[i].count%10;
                while(n>0){auto& c=d[poses[--n]]; c=c?c-1:9;}
                std::cout.write((char*)&start,8);std::cout.write((char*)&t,8);
                std::cout.write((char*)d,sizeof(d));
            }
            valid=true;start=t;n=0;active=false;
        }
        check((unsigned)j<N&&n<2*N);
        poses[n++]=j;
        if(j==A||j==B)active=true;
        auto& c=board[j];
        h=(h+turn[c.count%10])%4;
        ++c.count;c.stamp=t+1;
        check(!((h==3&&j%W==0)||(h==1&&j%W==W-1)));
        j+=step[h];
    }
    check(!active);
    std::cout.write((char*)board,sizeof(board));
    std::cout.write((char*)&j,4);std::cout.write((char*)&h,4);
}
