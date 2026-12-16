// Extending the prefix at the last northward return by its final piece.
// Rows selected by the earlier catalogue. Do not use future data to infer
// the earlier tolerance, number of light sites, or any earlier gain.
#define main horizon_entry
#include "horizon.cpp"
#undef main
struct Tail:Run{
    std::vector<int> delta=std::vector<int>(W*W), extra=std::vector<int>(2*W);
    void evaluate(int area,Clock closed,int wantV,int wantH,int wantLight){
        check(w.time==closed&&!w.board[w.cell]&&pieces.size()>=4,"selection");
        int last=pieces.size()-1,cut=pieces[last].start;
        for(int i=cut;i<int(path.size());++i)++delta[path[i]];
        int added=0,promoted=0,oldLight=0;
        for(int c:touched){
            int n=reads[c]>>3,t=delta[c],old=n-t;
            if(!old){
                int x=c%W-H,y=c/W-H;
                int k=(x+y)%2==0?c%W:W+c/W;
                ++extra[k];
                added+=n<=32;
            }
            if(old>0&&old<=32){++oldLight;promoted+=(n>32);}
        }
        int v=0,h=0,v0=0,h0=0,eV=0,eH=0,attr=0,turn=0,supp=0,cap=0,changed=0;
        for(int k:keys){
            const auto& line=lines[k];const auto& hits=line.hits;
            int d=line.sites/8,a=(line.sites-extra[k])/8,shift=d-a;
            int maximum=0,lost=0;
            for(size_t i=0,b;i<hits.size();i=b){
                int j=hits[i].lap,p=0,q=0,o=0,z=0,y=0;
                for(b=i;b<hits.size()&&hits[b].lap==j;++b){
                    auto cand=hits[b];
                    if(cand.cell<0){++q;continue;}
                    ++p;
                    if(cand.from>=pieces[cand.prev].start)continue;
                    ++o;int c=cand.cell;
                    z+=!light(c);
                    y+=int(reads[c]>>3)-delta[c]>32;
                }
                check(d>=a && z>=y,"order");
                int pay=std::max(0,o-q),now=std::max(0,z-q),old=std::max(0,y-q);
                if(!d){
                    v+=pay;h+=now;
                    if(j==last){eV+=pay;eH+=now;}
                    else {attr+=now-old;turn+=z-y;}
                }
                if(!a&&j<last){
                    maximum=std::max(maximum,pay);v0+=pay;h0+=old;
                    if(d){lost+=pay;supp+=old;}
                }
                a=std::max(0,a+q-p);
                d=std::max(0,d+q-p);
            }
            int allowance=shift?shift+std::max(0,maximum-1):0;
            check(lost<=allowance,"loss cap");
            cap+=allowance;
            changed+=shift>0;
        }
        check(v==wantV&&h==wantH&&oldLight+added==wantLight+promoted,"full census");
        check(h+supp==h0+eH+attr&&attr<=turn&&turn<=16*promoted,"promotion bound");
        check(v<=v0+eV&&v0+eV<=v+cap,"gain bound");
        std::cout<<area<<','<<begin<<','<<w.time<<','<<begin+cut<<','<<last<<','<<v<<','<<h<<','<<wantLight<<','<<v0<<','<<h0<<','<<oldLight<<','<<added<<','<<promoted<<','<<eV<<','<<eH<<','<<attr<<','<<turn<<','<<supp<<','<<v0+eV-v<<','<<cap<<','<<changed<<"\n";
        for(int k:keys){auto& l=lines[k];l.hits.clear();l.sites=0;l.prev=l.last=-1;extra[k]=0;}
        for(int c:touched){reads[c]=delta[c]=0;prior[c]=-1;}
        keys.clear();touched.clear();path.clear();pieces.clear();
    }
};
int main(){
    Tail a;
    auto& w=a.w;
    int area,V,H0,S,n=0;
    Clock start,closed;
    std::cout<<"area,opening,closing,cut,laps,V,H,s,V0,H0,s0,added,promoted,E,EH,converted,offers,lostH,lostV,cap,changed\n";
    while(std::cin>>area>>start>>closed>>V>>H0>>S){
        check(w.time<start,"order");
        w.runTo(start-1);
        check(!w.board[w.cell]&&w.area+1==unsigned(area),"opening");
        w.step();a.begin=w.time;
        auto base=w.laps;
        while(w.time<closed)a.step(int(w.laps-base));
        a.evaluate(area,closed,V,H0,S);
        if(!(++n%1000))std::cerr<<w.time<<" "<<n<<std::endl;
    }
    std::cerr<<"done "<<n<<" "<<w.time<<std::endl;
    return 0;
}
