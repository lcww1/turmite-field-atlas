#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
int main(){
 FILE *codes=fopen("work/descriptors.txt","rt");
 static uint8_t ok[2000000];int code;
 char line[150];
 while(fgets(line,sizeof line,codes)){
 if(sscanf(line,"%d",&code)!=1||code<0||code>=2000000)return 1;ok[code]=1;}
 fclose(codes);
 unsigned char buf[65536];size_t n;
 uint32_t id=0,num=1;
 while((n=fread(buf,1,sizeof buf,stdin)))for(size_t j=0;j<n;j++){
  if(buf[j]=='\n'){
   if(id>=2000000)return 2;
   if(ok[id])printf("%u %u\n",num,id);
   id=0;num++;
  }else if(buf[j]>='0'&&buf[j]<='9')id=10*id+buf[j]-'0';
  else if(buf[j]!='\r')return 1;
 }
 fprintf(stderr,"scanned %u\n",num-1);
 return num!=510000001||ferror(stdin);
}
