 // Runs once at the first contact with a pre-trip circuit, before that write.
 // Use only the current board and the last home clock. No changes to val or grid.
 ofstream early(prefix+".early"),cuts(prefix+".cuts");
 early<<"previous,t,x,y,h,digit,return,steps,before,after,joined,split,upper,lower,east6,east8"<<endl;
 cuts<<"previous,first,t,x,y,h,digit,before,after"<<endl;
 #include "forward.inc"
 auto forecastOpenings=[&](U now,int heading){
   static uint8_t start[S*S],work[S*S];
   if(now<last||now-last>=40128){early<<"limit,"<<last<<endl;return;}
   for(int y=-76;y<=75;++y)for(int x=-55;x<=76;++x)
     start[idx(x,y)]=work[idx(x,y)]=val[idx(x,y)]&15;
   int k=p,d=heading;
   for(U i=now;i>last;--i){
     k-=stepd[d];
     if(!validSite(k)){early<<"limit,"<<last<<endl;return;}
     int colour=start[k]=(start[k]+9)%10;
     d=(d+(w[colour]=='R'?3:1))&3;
   }
   if(k!=H||d){early<<"undo,"<<last<<endl;return;}
   int pos[Nposes],n;
   auto maskFromHome=[&](){
     int z=H,dir=0,mask=0;n=0;fill_n(pos,Nposes,-1);
     do{
       if(!validSite(z)||n>=40128)return -1;
       for(int i=0;i<Nposes;++i){
         auto a=probes[i];
         if(z==idx(a.x,a.y)&&dir==a.d){pos[i]=n;mask|=1<<i;}
       }
       dir=(dir+(w[work[z]]=='R'?1:3))&3;z+=stepd[dir];++n;
     }while(z!=H||dir);
     return mask;
   };
   int m=maskFromHome(),initial=m,gained=0,lost=0;
   U at=now;k=p;d=heading;
   do{
     if(!validSite(k)||m<0||at-last>=40128){early<<"limit,"<<last<<endl;return;}
     int c=work[k];work[k]=(c+1)%10;
     if(w[c]!=w[work[k]]){
        int next=maskFromHome();
        if(next<0){early<<"limit,"<<last<<endl;return;}
        if(next>0)for(int bit=0;bit<Nposes;++bit)
           if((next&~m)&(1<<bit))decide(now,at,bit,pos[bit],k,d,work,start);
        if(next!=m){
           cuts<<last<<','<<now<<','<<at<<','<<k%S-C<<','<<k/S-C<<','<<d<<','<<c<<','<<m<<','<<next<<'\n';
           gained|=next&~m;lost|=m&~next;m=next;
        }
     }
     // The pre-trip turn, independent of the hypothetical colour updates.
     d=(d+(w[start[k]]=='R'?1:3))&3;k+=stepd[d];++at;
   }while(k!=H||d);
   int end=maskFromHome();
   cuts.flush();
   early<<last<<','<<now<<','<<p%S-C<<','<<p/S-C<<','<<heading<<','<<(val[p]&15)<<','<<at<<','<<n<<','<<initial<<','<<end<<','<<gained<<','<<lost
        <<','<<pos[0]<<','<<pos[1]<<','<<pos[8]<<','<<pos[10]<<endl;
   check(early.good()&&cuts.good());
 };
