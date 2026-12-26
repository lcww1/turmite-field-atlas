// The two upward passages are represented by fixed arrival poses P and Q.
// P is the vertical successor beyond A. Q is the vertical arrival at B.
// Follow their actual frozen circuits at every switch on either one.
// Unobserved writes cannot change either circuit because their successors
// stay unmodified. Once linked, immediately expand the watched set.
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using U=uint64_t;
constexpr int W=132,N=W*152,H=W*76+55,delta[]={W,1,-W,-1},turn[]={1,3,3,3,3,1,1,1,1,1};
void check(bool ok){if(!ok)throw runtime_error("wait replay invariant");}
unsigned char d[N],tracked[N];
int P,Q,A,B,F;
struct Loop{
    vector<int> poses;
    int radius;
    bool linked;
    void follow(int z){
        int p=z;
        linked=false;
        radius=1000;
        poses.clear();
        do{
            int j=p/4,h=p%4;
            check((unsigned)p<4*N && poses.size()<2*N);
            poses.push_back(p);
            linked|=p==4*H;
            int x=j%W-55,y=j/W-76;
            radius=min(radius,max({abs(x),y,-1-y}));
            h=(h+turn[d[j]])&3;
            check(!((j%W==0&&h==3)||(j%W==W-1&&h==1)));
            p=(j+delta[h])*4+h;
        }while(p!=z);
    }
};
Loop upper,lower;
struct State{
    int mask, together, up, low, a,b, digit;
};
State scan(){
    for(auto &p:upper.poses)tracked[p/4]=0;
    for(auto &p:lower.poses)tracked[p/4]=0;
    upper.follow(P);lower.follow(Q);
    bool eq=false;
    for(int p:upper.poses){tracked[p/4]|=1;eq|=p==Q;}
    for(int p:lower.poses)tracked[p/4]|=2;
    int m=upper.linked+2*lower.linked;
    check(tracked[A] && tracked[B] && (!eq || m==0 || m==3) && (m!=3 || eq));
    return {m,int(eq),int(upper.poses.size()),int(lower.poses.size()),upper.radius,lower.radius,d[A]};
}
void fields(State s){
    cout<<s.mask<<','<<s.together<<','<<s.up<<','<<s.low<<','<<s.a<<','<<s.b<<','<<s.digit;
}
int main(){
    U t,end,rank;
    check(bool(cin>>t>>end>>rank>>A>>B>>F));
    check(cin.get()=='\n');
    cin.read((char*)d,N);check(cin.gcount()==N);
    for(auto v:d)check(v<10);
    check(A==B+delta[F]&&d[A]==d[B]);
    P=4*(A+delta[F])+F;
    Q=4*B+F;
    int j=H,h=0;
    U start=t,first=0,final=0;
    int enter=0,leave=0,cut=0,changed=0,hits=0,seen=0,na=0,nb=0,ep=0,eq=0,south=0,sides=0;
    State st=scan(),old=st;
    bool divided=false;
    cout<<"kind,home,end,rank,mask,together,upper,lower,r1,r2,digit,writes,which,changes,entries,exits,transients,first,last,na,nb,up_a,up_b,down,distinct,next_mask,next_together,next_upper,next_lower,next_r1,next_r2,next_a,next_b\n";
    for(;t<end;++t){
        check((unsigned)j<N);
        int k=d[j];
        if(tracked[j]){
            hits++;seen|=tracked[j];
            ep+=j*4+h==P;eq+=j*4+h==Q;
            na+=j==A;nb+=j==B;
            south+=j==B && h==((F+2)&3);
            if(k==0||k==4){
                d[j]=k+1;
                auto now=scan();
                if(!changed)first=t;
                ++changed;final=t;
                enter+=(now.mask&~st.mask)!=0;
                leave+=(st.mask&~now.mask)!=0;
                cut+=(now.mask==1||now.mask==2);
                sides+=now.together!=st.together;
                st=now;
            }
        }
        d[j]=k==9?0:k+1;
        h=(h+turn[k])&3;
        j+=delta[h];
        if(j==H && !h){
            if(hits){
                st.digit=d[A];
                check(ep<=1&&eq<=1&&ep+2*eq==old.mask);
                check(na==south+ep&&nb==south+eq&&south<=1);
                check((d[A]==d[B])==(ep==eq));
                cout<<"trip,"<<start<<','<<t+1<<','<<rank<<',';
                fields(old);
                cout<<','<<hits<<','<<seen<<','<<changed<<','<<enter<<','<<leave<<','<<cut<<','<<first<<','<<final
                    <<','<<na<<','<<nb<<','<<ep<<','<<eq<<','<<south<<','<<sides<<',';
                fields(st);cout<<','<<int(d[B])<<'\n';
                if(ep!=eq){
                    check(t+1==end);
                    divided=true;
                }
                first=final=0;
                enter=leave=cut=changed=hits=seen=na=nb=ep=eq=south=sides=0;
                old=st;
            }
            start=t+1;++rank;
        }
    }
    check(j==H && !h && start==end);
    cout<<"end,"<<end<<','<<end<<','<<rank<<',';
    fields(st);
    cout<<",0,0,0,0,0,0,0,0,0,0,0,0,0,0,";
    fields(st);cout<<','<<int(d[B])<<'\n';
    check(divided==(d[A]!=d[B]));
    cout.write((char*)d,N);
}
