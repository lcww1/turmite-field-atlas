// Replay the indicated three clocks directly. No age table or extremum search.
#include <cstdint>
#include <fstream>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using T=int64_t;
static void check(bool ok){if(!ok)throw runtime_error("witness check failed");}
int main(int argc,char **argv){
    // rule [stream initial_clock x y heading], witness rows on stdin
    check(argc==2||argc==7);
    string word=argv[1];
    bool seeded=argc==7;
    ifstream raw(seeded?argv[2]:"",ios::binary);
    T start=seeded?stoll(argv[3]):0;
    int x=seeded?stoi(argv[4]):0,y=seeded?stoi(argv[5]):0;
    int directions[][2]={{0,1},{1,0},{0,-1},{-1,0}};
    int d=seeded?stoi(argv[6]):0;
    check(0<=d&&d<=3);
    int u=directions[d][0],v=directions[d][1];
    vector<vector<unsigned char>> strip(65536);
    int cache=-1;
    auto cell=[&]() -> unsigned char& {
        check(-32768<=x&&x<32768&&-32768<=y&&y<32768);
        auto &r=strip[y+32768];if(r.empty())r.resize(65536);
        return r[x+32768];
    };
    string line;
    T t=start;
    while(getline(cin,line)){
        for(char &a:line)if(a==',')a=' ';
        string w,k;
        T low,high,r,a,h,b,age;
        int i,j,p,q,c,endx,endy,heading;
        istringstream s(line);
        check(bool(s>>w>>k>>low>>high>>r>>a>>h>>b>>age>>i>>j>>p>>q>>c>>endx>>endy>>heading));
        check(w==word&&k==(seeded?"checkpoint":"blank")&&low==t&&a>=low&&a<h&&h<b&&b<high&&age==b-a&&c>0);
        check(r==max(abs(i-p),abs(j-q)));
        T biggest=0;
        for(;t<high;++t){
            auto &z=cell();
            if(!z&&seeded){
                if(cache<0){
                    int byte=raw.get();check(byte>=0);
                    z=byte%16;cache=byte/16;
                }else{z=cache;cache=-1;}
            }
            check(z<=word.size());
            int old=z?z-1:0;
            if(t>=a&&t<=b){
                if(t==a||t==b)check(x==i&&y==j);
                else check(x!=i||y!=j);
                if(t==h)check(x==p&&y==q);
                if(t==b)check(c==old);
                biggest=max<T>(biggest,max(abs(x-i),abs(y-j)));
            }
            z=(old+1)%word.size()+1;
            int sign=word[old]=='L'?1:-1;
            int f=-sign*v;v=sign*u;u=f;
            x+=u;y+=v;
        }
        check(biggest==r&&x==endx&&y==endy&&0<=heading&&heading<4);
        check(u==directions[heading][0]&&v==directions[heading][1]);
    }
    check(t>start);
    if(seeded&&t==start+(T(1)<<34)+128){
        check(cache<0||cache==15);
        int j=raw.get();
        check(j>=0&&size_t(j)<=word.size()&&(!cell()||j==cell())&&raw.get()==EOF);
    }
    cout<<word<<" "<<start<<" through "<<t<<" OK"<<endl;
}
