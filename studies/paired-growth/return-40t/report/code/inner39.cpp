// Generate a smaller cut for the cases that cease to align at radius 27.
// Read a pair of exact home fields. Condense reflected trips to crossing records.
#include <cstdint>
#include <cstdio>
#include <stdexcept>
#include <algorithm>
#include <vector>
#include <cstring>
using I=std::int64_t;
using C=unsigned char;
constexpr int W=132,A=W*76,O=55;
constexpr int step[]={W,1,-W,-1};
I a[A],goal[A];C state[A],outer[A];
void need(bool x){if(!x)throw std::runtime_error("inner replay");}
#pragma pack(push,1)
struct Arc{I t;uint16_t j;C h;I end;uint16_t i;C k;};
#pragma pack(pop)
int flip(int j){return (151-j/W)*W+j%W;}
int main(int argc,char**argv){
    need(argc==2);int radius=std::atoi(argv[1]);
    I t,stop,expected;
    need(fread(&t,8,1,stdin)&&fread(&stop,8,1,stdin)&&fread(&expected,8,1,stdin));
    need(fread(a,8,A,stdin)==A && fread(goal,8,A,stdin)==A);
    for(int j=0;j<A;++j){state[j]=a[j]%10;outer[j]=std::max(abs(j%W-55),j/W)>=radius;}
    std::vector<Arc> history,chunk;
    I trips=0;
    while(t<stop){
        int j=O,h=0,l=0;
        bool hit=false;
        do{
            need(j<A && j%W>0 && j%W<W-1);
            if(outer[j]){
                if(!hit){
                    hit=true;
                    chunk.push_back({t+l,(uint16_t)(A+j),(C)h,0,0,0});
                }
                ++a[j];
            }else if(hit){
                hit=false;auto& z=chunk.back();z.end=t+l;z.i=A+j;z.k=h;
            }
            int c=state[j];state[j]=c==9?0:c+1;
            h=(h+((c>=1 && c<=4)?3:1))&3;
            j+=step[h];++l;
        }while(j>=0);
        need(h==2 && l%4==2);++trips;
        I v=t+2*l;
        if(!chunk.empty()){
            if(hit){auto& z=chunk.back();z.end=t+l;z.i=A+j;z.k=h;}
            history.insert(history.end(),chunk.begin(),chunk.end());
            for(auto q=chunk.rbegin();q!=chunk.rend();++q){
                Arc m{v-(q->end-t),(uint16_t)flip(q->i-step[q->k]),(C)((4-q->k)&3),
                      v-(q->t-t),(uint16_t)flip(q->j-step[q->h]),(C)((4-q->h)&3)};
                if(hit && q==chunk.rbegin()){
                    auto &last=history.back();
                    need(last.i==m.j && last.k==m.h && last.end==m.t);
                    last.i=m.i;last.k=m.k;last.end=m.end;
                }else history.push_back(m);
            }
            chunk.clear();
        }
        t=v;
    }
    need(t==stop && trips==expected);
    for(int j=0;j<A;++j)need(state[j]==goal[j]%10 && (!outer[j]||a[j]==goal[j]));
    static_assert(sizeof(Arc)==22);
    need(fwrite(history.data(),22,history.size(),stdout)==history.size());
}
