#pragma once
#include <algorithm>
#include <cstdlib>
#include <cstdint>
#include <cstdio>
#include <string>
#include <stdexcept>
#include <fstream>
#include <iostream>
#include <vector>
#include <array>
using I=long long;
using Cell=unsigned char;
struct State {
    I t=0,n=0;
    int x=0,y=0,d=0,l=0,r=0,b=0,u=0;
};
template<int B> struct Grid:State{
    static constexpr I W=1LL<<B,H=W/2;
    Cell *mem,*storage;
    // In memory the low bit stores the next turn (0 L, 1 R). Numbers on disk
    // retain 0 for a virgin site and 1..m for positive departure counts mod m.
    Cell encode[256]={},rawturn[256]={};
    Cell turn[256]={},next[256]={};
    static constexpr int dx[4]={0,1,0,-1}, dy[4]={1,0,-1,0};
    Grid(const std::string& w){
        mem=storage=(Cell*)calloc(W*W+8192,1);
        if(!mem)throw std::bad_alloc();
        for(int i=0;i<=int(w.size());++i){
            encode[i]=2*i+(w[i%w.size()]=='R');
            rawturn[i]=w[i%w.size()]=='R'?1:3;
        }
        if(encode[0])throw std::runtime_error("L-first required");
        for(int i=0;i<=int(w.size());++i){
            turn[encode[i]]=rawturn[i];
            next[encode[i]]=encode[1+i%w.size()];
        }
    }
    ~Grid(){free(storage);}
    static I index(int x,int y){return (y+H)*W+x+H;}
    Cell& at(int x,int y){return mem[index(x,y)];}
    I area(){return n+!at(x,y);}
    void run(I until){
        I p=index(x,y),nn=n;
        int dir=d,lo=l,hi=r,bot=b,top=u;
        constexpr I jump[4]={W,1,-W,-1};
        Cell *g=mem;
        while(t<until){
            int cnt=int(std::min({until-t,512LL,H+x,H-1-x,H+y,H-1-y}));
            if(cnt<=0)throw std::runtime_error("grid guard");
            t+=cnt;
            for(int i=0;i<cnt;i++){
                Cell a=g[p];
                dir=(dir+turn[a])&3;
                g[p]=next[a];
                nn+=!a;
                p+=jump[dir];
                int X=(p&(W-1))-H,Y=(p>>B)-H;
                lo=std::min(lo,X);hi=std::max(hi,X);
                bot=std::min(bot,Y);top=std::max(top,Y);
            }
            x=(p&(W-1))-H; y=(p>>B)-H;
        }
        d=dir;l=lo;r=hi;b=bot;u=top;n=nn;
    }
    void print(std::ostream &s){s<<t<<" "<<area()<<" "<<r-l+1<<" "<<u-b+1<<" "<<x<<" "<<y<<" "<<d<<" "<<l<<" "<<r<<" "<<b<<" "<<u<<"\n";}
};
