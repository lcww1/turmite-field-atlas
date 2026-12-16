#include "probe.hpp"
int main(int argc,char**argv)try{
    require(argc==2,"one rule");string w=argv[1],hist,base="work/longer/"+w;G g(w);
    require(w.size()==19&&w.substr(0,9)=="LLRLRRLLL","prefix");
    G* gs[]={&g};ostringstream o;
    const I end=4000000000LL;
    for(I t=1000000;t<=end;t=t<100000000?t*10:t+100000000){
        I q=t-g.t;I r=advance_group<1>(gs,q);
        bool cap=(r!=q||g.area()>=900000000LL||max(abs(g.x),abs(g.y))>=31744);
        ostringstream s;g.print(s);hist+=s.str();o<<"read "<<s.str();
        string p=screen(g,w.size());
        if(!p.empty()||cap||t==end){
            int z=p.empty()?period(g,19,2097152):0;
            o<<"test "<<g.t<<" "<<z<<" "<<cap<<" "<<(p.empty()?"none":p)<<"\n";
            commit(base+".log",o.str());
            require(z==0||z<=65536||z>2097152,"wide candidate");
            cout<<w<<" "<<g.t<<" "<<(p.empty()?"none":p)<<"\n";
            return 0;
        }
    }
    return 1;
}catch(exception&e){cerr<<e.what()<<endl;return 1;}
