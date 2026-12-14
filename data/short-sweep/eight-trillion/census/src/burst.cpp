// Independent blank replay of the K=4 burst. Ordinary heading, column/row offsets,
// visited symbol c+1, with zero meaning never occupied. No paired-run code or state.
#include <algorithm>
#include <array>
#include <iostream>
#include <fstream>
#include <memory>
#include <vector>
#include <string>
#include <stdexcept>
#include <cstdint>
using namespace std;
using Byte=uint8_t;
constexpr int N=1024,O=N/2,mid=O*N+O;
constexpr char alphabet[]="0123456789A";
int main(int argc,char**argv)try{
    if(argc!=2)throw runtime_error("usage: burst WORK");
    string folder=argv[1],w="LLLRLLRLLLL";
    ofstream arrivals(folder+"/arrivals.csv"),field(folder+"/field.txt"),trace(folder+"/reads.txt");
    if(!arrivals||!field||!trace)throw runtime_error("output");
    ofstream* streams[]={&arrivals,&field,&trace};
    arrivals<<"t,side,area,x,y,h,xmin,xmax,ymin,ymax\n";
    vector<Byte> board(N*N);
    int p=mid,h=0,xmin=0,xmax=0,ymin=0,ymax=0,area=0,side=0;
    int offset[4]={N,1,-N,-1};
    unsigned turn[12]={};Byte update[12]={};
    for(int i=0;i<=11;i++){
        int c=max(i-1,0);
        turn[i]=(w[c]=='L'?3:1);update[i]=1+(c+1)%11;
    }
    string reads;reads.reserve(1800000);
    for(long long t=0;t<33000000000LL;++t){
        Byte v=board[p];
        if(__builtin_expect(!v,false)){
            int x=p%N-O,y=p/N-O;
            if(x<=-O+1||x>=O-1||y<=-O+1||y>=O-1)throw runtime_error("guard");
            xmin=min(xmin,x);xmax=max(xmax,x);ymin=min(ymin,y);ymax=max(ymax,y);
            ++area;
            int span=max(xmax-xmin,ymax-ymin)+1;
            if(span>side){
                if(span!=side+1)throw runtime_error("span");
                side=span;
                arrivals<<t<<','<<side<<','<<area<<','<<x<<','<<y<<','<<h<<','<<xmin<<','<<xmax<<','<<ymin<<','<<ymax<<'\n';
                if(side==273){
                    board[p]=1;
                    for(int j=ymin;j<=ymax;j++){
                        for(int i=xmin;i<=xmax;i++){
                            Byte u=board[mid+j*N+i];
                            field<<(u?alphabet[u-1]:'.');
                        }
                        field<<'\n';
                    }
                }
                if(side==469)break;
            }
        }
        if(__builtin_expect(side>=273&&side<468,false))reads+=alphabet[v?v-1:0];
        board[p]=update[v];
        h=(h+turn[v])&3;
        p+=offset[h];
    }
    if(side!=469)throw runtime_error("side 469 not reached");
    trace<<reads<<'\n';
    for(auto file:streams){
        file->close();
        if(!file->good())throw runtime_error("write");
    }
    cout<<"Reached "<<side<<" with "<<area<<" sites and "<<reads.size()<<" burst reads\n";
    return 0;
}catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
