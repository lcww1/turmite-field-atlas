// Scalar continuation from the frozen initial state. Record the real
// prefix support for the independent translated-orbit calculation.
#define main depth_main
#include "depth.cpp"
#undef main
int main(int argc,char**argv)try{
    require(argc==7,"prefix WORD START_SNAPSHOT SAMPLES FULL STOP STOP_SNAPSHOT");
    string w=argv[1],hist,other;
    G g(w);snapshot(g,w,argv[2],hist,true);require(g.t==1000000000000LL,"start state");
    ifstream observations(argv[3]);string line,ref;
    I full=stoll(argv[4]),stop=stoll(argv[5]);
    require(full>g.t&&stop>=full,"clocks");
    while(getline(observations,line)){
        I t=stoll(line);
        if(t<=1000000000000LL){ref+=line+"\n";continue;}
        if(t>full)break;
        g.run(t);ostringstream s;g.print(s);
        require(s.str()==line+"\n","scheduled sample");
    }
    require(ref==hist,"baseline history");
    g.run(full);
    cout<<w<<" ";g.print(cout);cout.flush();
    g.run(stop);
    G h(w);snapshot(h,w,argv[6],other,true);
    ostringstream a,b;g.print(a);h.print(b);
    require(a.str()==b.str()&&g.n==h.n,"terminal record mismatch");
    for(int j=g.b;j<=g.u;j++)
        require(memcmp(&g.at(g.l,j),&h.at(g.l,j),g.r-g.l+1)==0,"terminal cell mismatch");
    cout<<"matched ";g.print(cout);return 0;
}catch(exception& e){cerr<<e.what()<<"\n";return 1;}
