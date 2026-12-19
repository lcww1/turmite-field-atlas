// Compare a proposed north-return invariant with physical walks and controls.
#include <algorithm>
#include <array>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
int main(){
    cout<<"rule,moves,north_returns,last_north,longest_complete_gap,gap_start,gap_stop,first_split,split_x,split_y,first_asymmetry,asymmetric_pairs_then,peak_pairs,last_symmetric,symmetric_returns,final_pairs\n";
    for(string w:{"LRL","LRR","LRLL","LRRR","LLLRR","LLRRL","LLRRR","LRRLL","LRRRL","LLRR","LLR","LLLR","LRRLRLLR"}){
        const int n=w.size(),side=4096;
        int T=w=="LLR"||w=="LLLR"?16000:10000000;
        vector<int> a(side*side);
        int x=0,y=0,dx=0,dy=1,bad=0,peak=0,first=0,initial=0,latest=0,good=0;
        int returns=0,gap=0,start=0,last=0,split=-1,sx=0,sy=0;
        auto site=[&](int x,int y)->int&{
            if(x< -side/2||x>=side/2||y< -side/2||y>=side/2)throw runtime_error("panel");
            return a[(y+side/2)*side+x+side/2];
        };
        for(int t=0;t<T;t++){
            int &c=site(x,y);
            char old=w[c%n],mirror=w[site(x,-1-y)%n];
            if(split<0&&c%2&&old!=w[(c-1)%n]){split=t;sx=x;sy=y;}
            bad-=(old!=mirror);++c;bad+=(w[c%n]!=mirror);
            int h=dx;
            if(old=='L'){dx=-dy;dy=h;}else{dx=dy;dy=-h;}
            x+=dx;y+=dy;
            if(!x&&!y&&dy==1){
                ++returns;
                if(t+1-last>gap){gap=t+1-last;start=last;}
                last=t+1;
                if(!bad){latest=last;++good;}
                else if(!first){first=last;initial=bad;}
                peak=max(bad,peak);
            }
        }
        int full=0;
        for(int j=0;j<side/2;j++)for(int i=-side/2;i<side/2;i++)
            full+=w[site(i,j)%n]!=w[site(i,-1-j)%n];
        if(full!=bad)throw runtime_error("incremental mirror");
        cout<<w<<','<<T<<','<<returns<<','<<last<<','<<gap<<','<<start<<','<<start+gap<<','
            <<split<<','<<sx<<','<<sy<<','<<first<<','<<initial<<','<<peak<<','<<latest<<','<<good<<','<<bad<<'\n';
    }
}
