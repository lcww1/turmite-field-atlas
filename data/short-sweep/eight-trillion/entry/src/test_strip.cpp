// Check all phases and starting headings against brute chronological
// enumeration, including negative coordinates and tile edges.
#define main experiment_main
#include "walk.cpp"
#undef main
#include <random>
int main(int argc,char**argv){
    if(argc!=2)return 2;
    string target=argv[1],word="LLRLRRLRLLLLLRLLRRLRLLLLLLLLLRRLLLL";
    mt19937 mt(272);
    Codec codec(word);Plane board;
    for(int a=-63;a<=63;a++)for(int b=-63;b<=63;b++){
        auto& c=(*board.obtain(a,b))[board.index(a,b)];
        if(mt()%3)c=codec.code[mt()%int(word.size())];
    }
    int checks=0;
    for(int phase=0;phase<272;phase++)for(int dir=0;dir<4;dir++){
        int x=int(mt()%32)-16,y=int(mt()%32)-16,h=dir;
        Strip fast(codec,word,target,phase,dir);
        int calculated=fast.count(board,x,y,-63,63);
        unordered_map<U,pair<int,bool>> count;
        for(int i=0;i<272*68;i++){
            U k=key(x,y);
            auto& entry=count[k];
            char step=target[(phase+i)%272];
            int color=codec.value[board.peek(x,y)];
            entry.second|=word[(color+entry.first)%word.size()]!=step;++entry.first;
            h=(h+(step=='R'?1:3))&3;x+=dx[h];y+=dy[h];
        }
        int expected=0;
        for(auto& [_,v]:count)expected+=v.second;
        check(calculated==expected,"chronological mask evaluation");
        ++checks;
    }
    cout<<checks<<" full-template coordinate and orientation checks\n";
}
