"""Retain the transposed stepper, emitting each event and field before comparison."""
from pathlib import Path
s=Path("source/verify.cpp").read_text()
s=s[:s.index("    U stop,expected;")]+"""    U stop=7440000000000ULL;
    ofstream out(base+".events");
"""+s[s.index("    U nextPrint="):]
s=s[:s.index("                U a,b;")]+"""                out<<c<<','<<t<<','<<right<<','<<Xval(at)<<','<<Yval(at)<<','<<h<<','<<xmin<<','<<xmax<<','<<ymin<<','<<ymax<<endl;
""".replace("Xval(at)","at/W-172").replace("Yval(at)","at%W-172")+s[s.index("            }\n            if(R)break;"):]
s=s[:s.index("    check(!(events>>")]+"""    ofstream end(base+".end");
    end<<right<<" "<<t<<" "<<(at/W-172)<<" "<<(at%W-172)<<" "<<h<<" "<<(c-!grid[at])<<endl;
    for(int y=-172;y<172;y++)for(int x=-172;x<172;x++)
        if(grid[ind(x,y)])end<<x<<" "<<y<<" "<<grid[ind(x,y)]<<"\\n";
    check(end&&out);
}
int main(){compare<23>("work/check");}
"""
Path("work/second.cpp").write_text(s)

