// Fetch the complete trip ending at each supplied home time.
// Recover the previous digit board by decrementing all departures on that trip.
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <cstring>
using namespace std;
using U=uint64_t;
constexpr int W=132,N=W*152,O=76*W+55;
constexpr int delta[]={W,1,-W,-1},turn[]={1,3,3,3,3,1,1,1,1,1};
uint8_t d[N],beforeBoard[N];
int trail[N*2];
void check(bool ok){if(!ok)throw runtime_error("trip not found");}
int main(){
    U t,end;
    check(bool(cin>>t)&&cin.get()=='\n');
    cin.read((char*)d,N);
    check(cin.gcount()==N);
    int j=O,h=0,n=0;
    U home=t;
    while(cin>>end){
        check(t<end);
        for(;t<end;++t){
            if(j==O && !h){home=t;n=0;}
            check((unsigned)j<N && n<2*N);
            trail[n++]=j;
            int c=d[j];
            d[j]=c==9?0:c+1;
            h=(h+turn[c])&3;
            j+=delta[h];
        }
        check(j==O && !h && U(n)==end-home);
        memcpy(beforeBoard,d,N);
        while(n){
            auto& v=beforeBoard[trail[--n]];
            v=v==0?9:v-1;
        }
        cout.write((char*)&home,sizeof(home));
        cout.write((char*)beforeBoard,N);
    }
}
