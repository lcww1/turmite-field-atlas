#define main depth_main
#include "depth.cpp"
#undef main
int main(){
    G g("LR");
    g.run(13000);
    auto cert=screen(g,2);
    cout<<"LR "<<cert<<"\n";
    require(cert=="104 2 -2","wrong certificate");
    G h("LLRLR");
    h.run(1234567);
    auto a=screen(h,5);
    require(a.empty(),"unexpected highway");
    G control("LLRLR");control.run(1234567);
    require(memcmp((State*)&h,(State*)&control,44)==0,"shadow pose change");
    for(int j=h.b;j<=h.u;j++)require(memcmp(&h.at(h.l,j),&control.at(h.l,j),h.r-h.l+1)==0,"shadow write");
    cout<<"shadow noninterference OK\n";
}
