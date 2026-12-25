// Verify the first contact and first change, stopping at the actual change.
// Input has one flag per site (1 if on the frozen union, else 0).
#include <array>
#include <iostream>
#include <stdexcept>
#include <cstdint>
using U=std::uint64_t;
constexpr int W=132, N=20064, H=76*W+55;
constexpr int step[]={W,1,-W,-1}, turn[]={1,3,3,3,3,1,1,1,1,1};
void require(bool ok) {if(!ok)throw std::runtime_error("port error");}
int main(){
    U t,end,rank;
    require(bool(std::cin>>t>>end>>rank) && std::cin.get()=='\n');
    std::array<unsigned char,N> field,port,visits{};
    for(auto f:{&field,&port}){
        std::cin.read(reinterpret_cast<char*>(f->data()),N);
        require(std::cin.gcount()==N);
    }
    int p=H,h=0,seen=0;
    for(;t<end;t++){
        require(0<=p&&p<N);
        int c=field[p];
        require(c<=9);
        if(port[p]){
            // Before the first change, any access to the other heading
            // must be at a singly occupied site of the frozen union.
            require(port[p]==1 && ++visits[p]<=6);
            auto write=[&](){
                std::cout<<t<<' '<<rank<<' '<<p<<' '<<h<<' '<<c<<' '<<int(visits[p])<<'\n';
            };
            if(!seen++)write();
            if(c==0||c==4){write();return 0;}
        }
        field[p]=(c+1)%10;
        h=(h+turn[c])%4;
        p+=step[h];
        if(p==H&&h==0)++rank;
    }
}
