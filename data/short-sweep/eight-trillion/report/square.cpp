// Extra literal replay for the common-scale figure. The tiny guard checks this prefix only.
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <string>
int main(){
    int counts[96][96]={},heading=0,x=0,y=0,returns=0,last=0;
    const std::string w="LRLLLLLLLLLLLLRL";
    for(int t=0;t<=124257952;++t){
        assert(abs(x)<48&&abs(y)<48);
        if(t && !x && !y){returns++;last=t;}
        if(t==100000000||t==124255940||t==124257952){
            printf("%d %d %d %d %d %d\n",t,x,y,heading,returns,last);
            for(int j=-47;j<=47;++j)for(int i=-47;i<=47;++i){
                int n=counts[j+48][i+48];
                if(n||(i==x&&j==y))printf("%d %d %d\n",i,j,n);
            }
        }
        int& n=counts[y+48][x+48];
        heading=(heading+(w[n++%16]=='L'?3:1))%4;
        x+=(heading==1)-(heading==3);
        y+=(heading==0)-(heading==2);
    }
}
