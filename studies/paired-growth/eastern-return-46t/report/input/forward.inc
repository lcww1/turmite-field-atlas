 // Evaluate an opening from the forward segment and the unwritten preparation.
 // No later membership observations are available to this function.
 ofstream decisions(prefix+".forward");
 decisions<<"previous,trigger,opening,target,prefix,cut,arrival"<<endl;
 auto decide=[&](U trigger,U opening,int bit,int length,int cell,int dir0,
                 const uint8_t* board,const uint8_t* original){
    static uint8_t future[S*S],onPath[S*S];
    fill_n(onPath,S*S,0);
    int q=H,d=0;
    for(int i=0;i<length;++i){
       onPath[q]=1;
       d=(d+(w[board[q]]=='R'?1:3))&3;q+=stepd[d];
    }
    const auto z=probes[bit];
    check(length>=0&&q==idx(z.x,z.y)&&d==z.d);
    copy_n(board,S*S,future);
    int u=cell,h=dir0;
    U tick=opening;
    long long fail=-1,arrival=-1;
    while(true){
       h=(h+(w[original[u]]=='R'?1:3))&3;u+=stepd[h];++tick;
       if(u==H&&h==0){arrival=static_cast<long long>(tick+length);break;}
       if(!validSite(u)||tick-last>=40128){fail=-2;break;}
       auto c=future[u];future[u]=(c+1)%10;
       if(onPath[u]&&w[c]!=w[future[u]]){fail=static_cast<long long>(tick);break;}
    }
    decisions<<last<<','<<trigger<<','<<opening<<','<<bit<<','<<length<<','<<fail<<','<<arrival<<endl;
    check(decisions.good());
 };
