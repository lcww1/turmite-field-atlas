// Forecast the first trip with an opening, from a home board and query poses.
// This implementation never advances the physical walker one write at a time.
// Compress consecutive identical home itineraries to one batch.  Every cell
// may be used up to, and including, its first turn-changing read.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
constexpr int W=132, N=W*152, H=76*W+55;
using Field=array<unsigned char,N>;
constexpr int shift[4]={W,1,-W,-1};
int cost(int c) {return !c?1:c<=4?5-c:11-c;}
void check(bool c){if(!c) throw runtime_error("frozen forecast invariant");}
int step(int p,int c) {
    int i=p/4,h=((p&3)+((c>=1&&c<=4)?3:1))&3;
    int j=i+shift[h];
    check(j>=0 && j<N && (h%2==0 || i/W==j/W));
    return 4*j+h;
}
int main(){
    ios::sync_with_stdio(false);cin.tie(nullptr);
    int lim,n;
    while(cin>>lim>>n) {
        Field d={},v={};array<unsigned char,4*N> protectedPose={};
        vector<int> q(n);
        for(auto &p:q)cin>>p;
        check(cin.get()=='\n' && bool(cin.read((char*)d.data(),N)) && lim>0 && (n==1||n==2));
        for(int z:q) {
            int p=z;
            do {
                check(p!=4*H && !protectedPose.at(p));
                protectedPose[p]=1;
                p=step(p,d[p/4]);
            }while(p!=z);
        }
        int trips=0,batches=0,hit=-1,hpos=-1,digit=-1,largest=0;
        long long clock=0,checked=0,origin=-1,when=-1;
        vector<int> path;
        while(trips<lim && hit<0) {
            path.clear();
            int copies=lim-trips,p=4*H;
            do {
                check(!protectedPose[p]);
                int cell=p/4;
                int visits=++v[cell];
                check(visits<=2 && visits<=cost(d[cell]));
                copies=min(copies,cost(d[cell])/visits);
                path.push_back(p);
                p=step(p,d[cell]);
            }while(p!=4*H);
            ++batches;
            checked+=path.size();
            largest=max(largest,copies);
            // An opening requires a change at a protected cell. It can
            // only occur on the final copy allowed by the budget.
            int j=0;
            for(int x:path) {
                int i=x/4;
                if(protectedPose[x^2]) {
                    check(v[i]==1);
                    if(copies==cost(d[i])) {
                        hit=trips+copies;
                        origin=clock+(copies-1)*(long long)path.size();
                        when=origin+j;hpos=x;digit=(d[i]+copies-1)%10;
                        check(digit==0||digit==4);
                        break;
                    }
                }
                ++j;
            }
            for(int x:path) {
                int i=x/4;
                d[i]=(d[i]+copies)%10;
                v[i]=0;
            }
            trips+=copies;
            clock+=copies*(long long)path.size();
        }
        cout<<hit<<' '<<origin<<' '<<when<<' '<<hpos<<' '<<digit<<' '<<clock<<' '<<trips
            <<' '<<batches<<' '<<checked<<' '<<largest<<'\n';
        cout.write((char*)d.data(),N);
    }
}
