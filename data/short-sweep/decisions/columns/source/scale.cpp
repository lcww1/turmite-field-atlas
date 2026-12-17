// Extended literal blank walk in the fixed reporting frame. The gate test
// detects the FIRST departure outside the box. No supplied clocks are used.
#include <cstdlib>
#include <cstdio>
#include <cassert>
#include <string>
#include <algorithm>
using namespace std;
using I=long long;
using U=unsigned char;
int main(){
    constexpr int H=73728;
    auto mem=(U*)calloc(4LL*H*H,1); if(!mem)return 2;
    string word="LLRLRRLLLRLLLLLLLLL";
    U code[20]={},next[40]={};
    for(int c=0;c<=19;c++)code[c]=2*c+(word[c%19]=='R');
    for(int c=0;c<=19;c++)next[code[c]]=code[c%19+1];
    int x=0,y=0,d=2,front=0,minx=0;
    I start=0,B=1,visited=0;
    int rights=0,okIn=0,okOut=0,exit=-1,fresh=0,lead=0,bit=0;
    int first4=-1,at4=0,returns4=0,cross4=0,below4=0;
    puts("x,duration,gain,rights,reach,t,area,y,h,gate_start,gate_end,last_part,new_middle,first4_offset,first4_x,crossings4,below4");
    const int tick[6]={97,221,101,205,85,165};
    for(I t=0;;t++){
        if(abs(x)>70000||abs(y)>70000||visited>5000000000LL||t>60000000000LL){
            fprintf(stderr,"Censored t=%lld area=%lld x=%d y=%d\n",t,visited,x,y);return 3;
        }
        unsigned a=x+H,b=y+H;
        I ix=(((I(a>>7)*1152)+(b>>7))<<14)+((a&127)<<7)+(b&127);
        U &cell=mem[ix];U v=cell;int k=int(t-start);
        if(x>front){
            assert(!v&&x==front+1);
            printf("%d,%d,%lld,%d,%d,%lld,%lld,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d\n",front,k,visited+1-B,rights,front-minx,t,visited+1,y,d,okIn,okOut,k-exit,fresh,first4,at4,returns4,below4);
            if(x==68000)break;
            if(x%2000==0)fflush(stdout);
            front=minx=x;start=t;B=visited+1;rights=0;
            okIn=okOut=fresh=0;exit=-1;first4=-1;at4=returns4=cross4=below4=0;
            lead=x<140?2000000000:8*x+tick[(x-140)%6];k=0;
        }
        if(k>=lead){
            if(k==lead)okIn=x==front-6&&y==front-92&&d==2;
            if(exit<0){
                if(x>front-4 || y<17-front || y>front-92){
                    exit=k; okOut=x==front-10&&y==16-front&&d==2;
                }else fresh+=!v;
            }
            if(y<=-4){
                if(!cross4){
                    if(first4<0){first4=k;at4=x-front;}
                    ++returns4;cross4=1;
                }
                ++below4;
            }else cross4=0;
        }
        visited+=!v;minx=min(minx,x);
        bit=v&1;rights+=bit;
        cell=next[v];d=(d+3+2*bit)&3;
        x+=(d==1)-(d==3);
        y+=(d==0)-(d==2);
    }
    free(mem);
}

