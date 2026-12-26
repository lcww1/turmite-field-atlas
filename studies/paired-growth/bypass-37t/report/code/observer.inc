 // Reconstruct all watched circuits by tracing *backwards*, independently of the
 // Ryzen's forward walk. Never read its forecasts or trigger stream.
 ofstream touched("touches"),acted("actual"),closed("closed"),sheets("boards",ios::binary);
 for(auto handle:{&touched,&acted,&closed,&sheets})handle->exceptions(ios::badbit|ios::failbit);
 int mask[N]={};
 int beginX[13]={43,43,47,47,47,47,47,47,47,47,47,47,47};
 int beginY[13]={2,-3,0,-1,2,-3,4,-5,6,-7,8,-9,-6};
 bool contact=false,recording=false;
 auto mark=[&](const array<Cell,N>& field){
    fill_n(mask,N,0);
    for(int i=0;i<13;i++){
       int y0=beginY[i],s=idx(beginX[i],y0),p=s,d=(i==12||y0>=0)?1:2,h0=d;
       int n=0;
       do{
          if((unsigned)p>=N||++n>2*N)throw 5;
          mask[p]|=1<<i;
          p-=dir[d];
          if((unsigned)p>=N)throw 6;
          int r=field[p].count%10;
          d=(d+((r>0&&r<5)?1:3))%4;
       }while(p!=s||d!=h0);
    }
 };
 {
    // Rewind the short initial prefix to recover the actual home field.
    auto field=a;
    int p=k,d=h;
    for(U i=t;i>home;--i){
       p-=dir[d];
       if((unsigned)p>=N||!field[p].count)return 7;
       auto c=--field[p].count%10;
       d=(d+(c>0&&c<5?1:3))%4;
    }
    if(p!=origin||d)return 8;
    mark(field);
 }
 auto arrive=[&]{
    if(recording)closed<<home<<','<<t<<','<<rank<<'\n';
    recording=contact;
    if(contact){
       mark(a);
       for(auto v:a)sheets.put(char(v.count%10));
    }
    contact=false;
 };
 auto trace=[&](unsigned c){
    if(mask[k]){
       touched<<t<<','<<home<<','<<k%132-55<<','<<k/132-76<<','<<h<<','<<c<<','<<mask[k]<<'\n';
       contact=true;
    }
    if(recording)acted<<t<<','<<home<<','<<k%132-55<<','<<k/132-76<<','<<h<<','<<c<<'\n';
 };
