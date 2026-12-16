// Inspect the interval including 256 steps before the discovery.
// Check the true trace against a prefix from the trillion-move field with
// the same entry pose. This targeted comparison was chosen retrospectively.
#include <cassert>
#include <vector>
#include <fstream>
#include <iostream>
#include <cstdint>
#include <string>
using namespace std;
using U=uint64_t;
constexpr int W=512,H=W/2,Z=H*(W+1);
constexpr int delta[]={W,1,-W,-1};
constexpr U target=1101171052667ULL;
const string word="LLRLRRLLLLLLLLLLLR";
struct Walk{
    vector<unsigned char> field=vector<unsigned char>(W*W);
    int p=Z,d=0;
    int x()const{return p%W-H;}
    int y()const{return p/W-H;}
    void step(){
        unsigned char v=field[p];
        assert(v<=18);
        int phase=v==18?0:v;
        d=(d+(word[phase]=='R'?1:3))&3;
        field[p]=phase+1;
        p+=delta[d];
    }
};
int main(){
    Walk a;
    for(int i=0;i<W;i++)a.field[i]=a.field[i*W]=a.field[i*W+W-1]=a.field[(W-1)*W+i]=255;
    ifstream src("work/slow.start");
    U t;int x,y,count;
    src>>t>>count>>x>>y>>a.d;
    assert(t==1000000000000ULL&&count==13369&&!x&&!y&&!a.d);
    for(int j=0,v;j<count;j++){
        src>>x>>y>>v;
        assert(src&&abs(x)<200&&abs(y)<200&&v>=1&&v<=18);
        a.field[Z+x+W*y]=v;
    }
    Walk b=a;
    while(t<target-256){
        assert(a.field[a.p]);
        a.step();++t;
        if(__builtin_expect(t%10000000000ULL==0,0))cerr<<t<<" "<<a.x()<<" "<<a.y()<<" "<<a.d<<endl;
    }
    ofstream f("output/trace.csv"),g("output/colours.csv");
    f<<"clock,x,y,h,state,new,continued_match\n";
    bool same=true;
    U first=0;
    while(t<=target+1000000){
        if(t==target){
            assert(a.x()==-44&&a.y()==-11&&a.d==3&&!a.field[a.p]);
            b.p=a.p;b.d=a.d;
            g<<"x,y,old,current\n";
            for(int i=0;i<W*W;i++)if(a.field[i]>0&&a.field[i]!=255)
                g<<i%W-H<<','<<i/W-H<<','<<int(b.field[i])<<','<<int(a.field[i])<<"\n";
        }
        if(t>=target&&same){
            same=(a.p==b.p&&a.d==b.d&&a.field[a.p]==b.field[b.p]);
            if(same)b.step();
            else{first=t;cerr<<"first read or pose disagreement "<<t<<" offset "<<t-target<<" "<<a.x()<<" "<<a.y()<<" "<<int(a.field[a.p])<<" "<<int(b.field[b.p])<<endl;}
        }
        if(t<=target+1024||t==first||!a.field[a.p])
            f<<t<<','<<a.x()<<','<<a.y()<<','<<a.d<<','<<int(a.field[a.p])<<','<<!a.field[a.p]<<','<<(t<target?-1:int(same))<<"\n";
        a.step();++t;
    }
    assert(f&&g);
}
