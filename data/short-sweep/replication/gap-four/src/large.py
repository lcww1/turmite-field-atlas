"""Instrument the tiled engine for first arrivals and early rejection of two-write candidates."""
from pathlib import Path
p=Path(__file__).parent
s=(p/'walk.cpp').read_text().replace('    template<bool record> void advance(I count){',r'''    int current=1;
    string digits;
    ofstream log;
    void out(){
        if(current>1)log<<digits<<'\n';
        digits.clear();
    }
    void arrive(I t,U z,int d,I a,int west,int east_,int south,int north_){
        out();
        current=1+max(east_-west,north_-south);
        log<<current<<','<<t<<','<<east(z)<<','<<north(z)<<','<<d<<','<<west<<','<<east_<<','<<south<<','<<north_<<','<<a+1<<',';
    }
    template<bool record> void advance(I count){''')
s=s.replace('                C z=tile[index];','''                C z=tile[index];
                if(__builtin_expect(digits.size()<12,0))digits.push_back("0123456789ABCDEF"[z%m]);''')
s=s.replace('                ++done;', '''                ++done;
                if(__builtin_expect(1+max(r-l,u-b)>current,0))arrive(t+done,s,heading,n,l,r,b,u);''')
s=s.replace('    vector<I> times={final};','''    a.log.open(prefix+".sides");check(bool(a.log),"side log");
    vector<I> times={final};''')
s=s.replace('        auto line=a.row()+"\\n";','''        a.out();a.log.close();check(bool(a.log),"write side log");
        auto line=a.row()+"\\n";''')
assert s.count("a.out();")==1
(p/'large.cpp').write_text(s)

