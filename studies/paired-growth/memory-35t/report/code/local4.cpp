// Check the local bypass at every complete home, stopping at the first
// separation home, or the end of the observation window if still shared.
#include <cstdint>
#include <iostream>
#include <stdexcept>
using U=std::uint64_t;
constexpr int W=132,N=152*W,H=76*W+55,step[]={W,1,-W,-1};
unsigned char d[N];
void check(bool v){if(!v)throw std::runtime_error("local bypass");}
bool left(int j){return 1<=d[j] && d[j]<=4;}
int A,B,k;
int advance(int p){
    int j=p/4;
    int h=(p%4+(left(j)?3:1))%4;
    check((h!=1||j%W!=W-1)&&(h!=3||j%W!=0));
    j+=step[h];check(unsigned(j)<N);
    return 4*j+h;
}
bool bypass(){
    check(d[A]==d[B]);
    int q=4*B+k, p=4*(A+step[k])+k;
    int u=advance(q),v=advance(u),w=advance(v);
    bool ok=left(u/4)!=left(B) && left(v/4)!=left(B);
    check(ok==(advance(w)==p));
    return ok;
}
int main(){
    U t,end;
    check(bool(std::cin>>t>>end>>A>>B>>k)&&std::cin.get()=='\n');
    std::cin.read((char*)d,N);
    check(std::cin.gcount()==N && k>=0 && k<4 && A==B+step[k]);
    int i=H,h=0;
    bool present=bypass(), start=present, dirty=false;
    U on=0,n=0,loss=0,gain=0,first=0,latest=0;
    while(t<end){
        int c=d[i];
        dirty|=(c==0||c==4);
        h=(h+(left(i)?3:1))%4;
        check((h!=1||i%W!=W-1)&&(h!=3||i%W!=0));
        d[i]=c==9?0:c+1;
        i+=step[h];++t;
        check(unsigned(i)<N);
        if(i!=H||h)continue;
        ++n;on+=present;
        if(dirty){
            bool after=bypass();
            if(present&&!after){++loss;latest=t;if(!first)first=t;}
            if(!present&&after)++gain;
            present=after;dirty=false;
        }
    }
    check(i==H&&!h);
    std::cout<<start<<' '<<present<<' '<<n<<' '<<on<<' '<<gain<<' '<<loss<<' '<<first<<' '<<latest<<'\n';
}
