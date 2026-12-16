// Does a heavy site always have all four neighbours in the interval?
// First determine a failing span on the actual blank trajectory. Then
// compare that span with its containing discovery gap.
#include "alignment_walker.hpp"
#include <iostream>
#include <algorithm>
int main(){
    Walker w;
    constexpr int p=Walker::origin+Walker::width,q=p+Walker::width;
    constexpr Clock t=134043251;
    Clock start=0,last=0,discover=0,find=0,first=0;
    unsigned n=0,o=0,after=0;
    while(w.time<=t){
        int z=w.cell;
        if(!w.board[z])discover=w.time;
        if(z==q){last=w.time;start=w.time+1;n=o=0;}
        if(z==p){if(!n)first=w.time; ++n;}
        o+=w.cell==Walker::origin;
        w.step();
    }
    check(n==33,"record");
    std::cout<<"previous_N "<<last<<" first_source "<<first<<" start "<<start<<" stop "<<w.time
             <<" source "<<n<<" origin "<<o<<" last_discovery "<<discover<<"\n";
    while(true){
        if(w.cell==q)++after;
        if(!w.board[w.cell]){find=w.time;break;}
        w.step();
    }
    std::cout<<"next_discovery "<<find<<" remaining_N "<<after<<"\n";
    Walker checkw;
    int c0=0,c1=0,c2=0,s=0,so=0;
    while(checkw.time<find){
        if(checkw.time>discover){
            c0+=checkw.cell==Walker::origin;c1+=checkw.cell==p;c2+=checkw.cell==q;
        }
        if(first<=checkw.time&&checkw.time<=t){
            s+=checkw.cell==p;so+=checkw.cell==Walker::origin;
            check(checkw.cell!=q && checkw.board[checkw.cell]!=0,"no virgin or north");
        }
        checkw.step();
    }
    std::cout<<"full_origin "<<c0<<" full_source "<<c1<<" full_N "<<c2<<" short_origin "<<so<<" short_source "<<s<<"\n";
}
