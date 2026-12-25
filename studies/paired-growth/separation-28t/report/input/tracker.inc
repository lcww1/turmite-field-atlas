 // Only contains observation state. Bit 5 forces a visit to rare() without
 // modifying the digit, the visited flag, or the high heading bit.
 constexpr int Nposes=13;
 struct Probe{int x,y,d;};
 constexpr Probe probes[Nposes]={{43,2,1},{43,-3,2},{47,0,1},{47,-1,2},
    {47,2,1},{47,-3,2},{47,4,1},{47,-5,2},{47,6,1},{47,-7,2},{47,8,1},{47,-9,2},{47,-6,1}};
 static unsigned short owners[S*S];
 static uint8_t counts[S*S];
 vector<int> tagged;
 struct Event{int k,d,c;};
 vector<Event> prediction;
 ofstream touch(prefix+".touches"),plans(prefix+".plans"),answers(prefix+".checks");
 ofstream saved(prefix+".boards",ios::binary), routes(prefix+".forecasts",ios::binary);
 touch<<"t,home,x,y,h,read,mask"<<endl;
 plans<<"home,previous,trigger_count,changed,mask,board,offset,steps,min_layer,marker";
 for(auto z:probes)plans<<",y"<<z.y<<"x"<<z.x;
 plans<<endl;
 answers<<"home,returned,seen,planned,first_error,matched"<<endl;
 U triggers=0,editCount=0,activeMask=0,stamp=~U(0),startPred=0,seenPred=0;
 int64_t mismatch=-1;
 auto idx=[](int x,int y){return H+x+y*S;};
 auto validSite=[](int k){return k>=0&&k<S*S&&k%S-C>=-55&&k%S-C<=76&&k/S-C>=-76&&k/S-C<=75;};
 auto mark=[&](int k){val[k]|=32;tagged.push_back(k);};
 auto frozen=[&](int k,int d){
    int v=(d+((val[k]&128)?3:1))&3;
    return pair<int,int>{k+stepd[v],v};
 };
 bool enabled=true;
 auto disarm=[&](U at){
    for(int k:tagged){owners[k]=0;counts[k]=0;if(!watch[k])val[k]&=~32;}
    tagged.clear();prediction.clear();enabled=false;
    log<<"tracker-limit,"<<at<<",0,0,0,0,0,"<<last<<endl;
 };
 auto refresh=[&](U at){
   for(int k:tagged){owners[k]=0;counts[k]=0;if(!watch[k])val[k]&=~32;}
   tagged.clear();
   if(side!=152||!enabled)return;
   for(int i=0;i<Nposes;i++){
      auto [x,y,h]=probes[i];
      int k=idx(x,y),d=h,n=0;
      do{
        if(!validSite(k)||++n>40128){disarm(at);return;}
        if(!owners[k])mark(k);
        owners[k]|=1u<<i;
        auto next=frozen(k,d);k=next.first;d=next.second;
      }while(k!=idx(x,y)||d!=h);
   }
 };
 refresh(t);
 auto atHome=[&](U now){
    // Resolve the old forecast before testing whether its successor is due.
    if(startPred){
       bool matched=seenPred==prediction.size()&&now-startPred==seenPred&&mismatch<0;
       answers<<startPred<<','<<now<<','<<seenPred<<','<<prediction.size()<<','<<mismatch<<','<<matched<<endl;
       check(answers.good());
       startPred=0;prediction.clear();
    }
    refresh(now);
    if(triggers&&side==152&&enabled){
       U boff=saved.tellp(),roff=routes.tellp();
       for(int y=-76;y<=75;y++)for(int x=-55;x<=76;x++)saved.put(char(val[idx(x,y)]&15));
       int k=H,d=0,firstMark=-1,nearest=152;
       int firstPose[Nposes];fill(firstPose,firstPose+Nposes,-1);
       do{
         if(!validSite(k)||prediction.size()>=40128){disarm(now);triggers=editCount=activeMask=0;return;}
         int x=k%S-C,y=k/S-C,at=prediction.size();
         nearest=min(nearest,1+min({x+55,76-x,y+76,75-y}));
         for(int i=0;i<Nposes;i++)if(k==idx(probes[i].x,probes[i].y)&&d==probes[i].d)firstPose[i]=at;
         if(x==48&&y==10&&!d)firstMark=at;
         int c=((val[k]&15)+counts[k]++)%10;
         prediction.push_back({k,d,c});mark(k);
         routes.put(char(x+55));routes.put(char(y+76));routes.put(char(d));routes.put(char(c));
         auto next=frozen(k,d);k=next.first;d=next.second;
       }while(k!=H||d!=0);
       saved.flush();routes.flush();touch.flush();
       plans<<now<<','<<last<<','<<triggers<<','<<editCount<<','<<activeMask<<','<<boff<<','<<roff
         <<','<<prediction.size()<<','<<nearest<<','<<firstMark;
       for(int a:firstPose)plans<<','<<a;
       // Every forecast and its precise board are flushed before the
       // northbound home departure that begins the predicted trip.
       plans<<endl;check(saved.good()&&routes.good()&&touch.good()&&plans.good());
       startPred=now;seenPred=0;mismatch=-1;
    }
    triggers=editCount=activeMask=0;
 };
 #include "early.inc"
 ofstream entry(prefix+".entries"), fields(prefix+".fields",ios::binary);
 entry<<"t,home,x,y,h,read,offset"<<endl;
 U countEntries=0;
 auto inspect=[&](U clock,int head,unsigned c){
    if(clock>=stop||side!=152)return;
    if(clock==stamp){if(owners[p]||startPred)val[p]|=32;return;}
    stamp=clock;
    if((head==1&&(p==idx(47,6)||p==idx(47,-6)||p==idx(47,8)))||(head==0&&p==idx(48,10))){
       long long offset=-1;
       if(countEntries++<1024){
          offset=fields.tellp();
          for(int y=-76;y<=75;++y)for(int x=-55;x<=76;++x)fields.put(char(val[idx(x,y)]&15));
          fields.flush();
       }
       entry<<clock<<','<<last<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<c<<','<<offset<<endl;
       check(fields.good()&&entry.good());
    }
    if(startPred) {
       U i=clock-startPred;
       if(mismatch<0&&(i!=seenPred||i>=prediction.size()||prediction[i].k!=p||
          prediction[i].d!=head||unsigned(prediction[i].c)!=c))mismatch=i;
       ++seenPred;
       val[p]|=32;
    }
    if(owners[p]){
       if(!triggers)forecastOpenings(clock,head);
       ++triggers;editCount+=c==0||c==4;activeMask|=owners[p];
       touch<<clock<<','<<last<<','<<p%S-C<<','<<p/S-C<<','<<head<<','<<c<<','<<owners[p]<<'\n';
       val[p]|=32;
    }
 };
