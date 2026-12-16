// Verify one saved continuation from a seed. Columns are contiguous.
// Skip only complete all-L circuits which read no virgin cell. Every right
// turn, every first departure and every discovery uses literal dynamics.
#include <cstdint>
#include <algorithm>
#include <stdexcept>
#include <fstream>
#include <string>
#include <iostream>
using U=std::uint64_t;
using namespace std;
constexpr int W=344;
static U grid[W*W],checkGrid[W*W];
constexpr int moveBy[4]={1,W,-1,-W};
int ind(int x,int y){return (x+172)*W+y+172;}
void check(bool ok){if(!ok)throw runtime_error("mismatch");}
template<int N> void compare(const string& base){
    ifstream snapshots(base+".state"), events(base+".csv"), logs(base+".log");
    string line;getline(events,line);
    char commas[9];int x,y,h,c;
    int xmin=500,xmax=-500,ymin=500,ymax=-500;
    U right,t;
    snapshots>>right>>t>>x>>y>>h>>c;
    check(snapshots && abs(x)<160&&abs(y)<160&&h>=0&&h<4&&c>0&&c<=100000);
    int at=ind(x,y);
    auto grow=[&](int i){
        int xx=i/W-172,yy=i%W-172;
        xmin=min(xmin,xx);ymin=min(ymin,yy);xmax=max(xmax,xx);ymax=max(ymax,yy);
        check(abs(xx)<160 && abs(yy)<160);
    };
    grow(at);
    for(int i=0;i<c;++i){
        U cnt;snapshots>>x>>y>>cnt;
        check(snapshots && abs(x)<160 && abs(y)<160 && cnt>0 && !grid[ind(x,y)]);
        grid[ind(x,y)]=cnt;grow(ind(x,y));
    }
    c+=!grid[at];
    U stop,expected;int xEnd,yEnd,hEnd,kEnd;
    snapshots>>expected>>stop>>xEnd>>yEnd>>hEnd>>kEnd;
    check(snapshots&&stop>t&&stop<=20000000000000ULL&&kEnd>0&&kEnd<=100000);
    for(int i=0;i<kEnd;++i){
        U cnt;snapshots>>x>>y>>cnt;
        check(snapshots&&abs(x)<160&&abs(y)<160&&cnt&&!checkGrid[ind(x,y)]);
        checkGrid[ind(x,y)]=cnt;
    }
    check(!(snapshots>>line));
    U nextPrint=t+100000000000ULL;
    int table[N];
    for(int residue=0;residue<N;residue++){
        int a=0;
        while((residue+a)%N!=1&&(residue+a)%N!=N-2)++a;
        table[residue]=a;
    }
    // The square lies to the left of each incoming direction.
    int offsets[4][3]={{-W,-W-1,-1},{1,1-W,-W},{W,W+1,1},{-1,W-1,W}};
    while(t<stop){
        int b=at+offsets[h][0],d=at+offsets[h][1],e=at+offsets[h][2];
        U a0=grid[at],b0=grid[b],d0=grid[d],e0=grid[e];
        U laps=min(min(table[a0%N],table[b0%N]),min(table[d0%N],table[e0%N]));
        if(laps && a0&&b0&&d0&&e0 && t+4*laps<=stop){
            grid[at]+=laps;grid[b]+=laps;grid[d]+=laps;grid[e]+=laps;t+=4*laps;
        }
        for(int i=0;i<4&&t<stop;++i){
            int r=grid[at]++%N;
            bool R=r==1||r==N-2;
            h=R?(h+1)%4:(h+3)%4;at+=moveBy[h];++t;right+=R;
            if(__builtin_expect(!grid[at],0)){
                ++c;grow(at);
                U a,b;int count,X,Y,H,L,E,S,A;
                events>>count>>commas[0]>>a>>commas[1]>>b>>commas[2]>>X>>commas[3]>>Y>>commas[4]>>H>>
                    commas[5]>>L>>commas[6]>>E>>commas[7]>>S>>commas[8]>>A;
                check(events && c==count && a==t && b==right && ind(X,Y)==at && h==H &&
                      L==xmin && E==xmax && S==ymin && A==ymax);
                for(char sep:commas)check(sep==',');
            }
            if(R)break;
        }
        if(__builtin_expect(t>=nextPrint,0)){
            cerr<<N<<" "<<t<<" "<<right<<" "<<c<<endl;nextPrint+=100000000000ULL;
        }
    }
    check(!(events>>line));
    check(t==stop&&right==expected&&at==ind(xEnd,yEnd)&&h==hEnd&&c==kEnd+!grid[at]);
    check(equal(grid,grid+W*W,checkGrid));
    cout<<N<<" "<<t<<" "<<right<<" "<<c<<" "<<xEnd<<" "<<yEnd<<" "<<hEnd<<" all events and field verified"<<endl;
}
int main(int argc,char**argv){
    if(argc!=3)return 1;
    switch(stoi(argv[1])){
        case 22:compare<22>(argv[2]);break;
        case 23:compare<23>(argv[2]);break;
        case 24:compare<24>(argv[2]);break;
        default:return 2;
    }
}
