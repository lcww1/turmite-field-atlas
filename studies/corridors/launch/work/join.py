from collections import Counter
import sys
exact=b'225522542225422352666306331044203331443143'
def main():
 out=open('turns','w');col=open('colours','w');word=Counter()
 t=-1;u=-1;pre=-1;n=0;m=0
 for l in open('blocks.tsv','rb'):
  b,w=l.rstrip().rsplit(b' ',1)
  v=int(b.split(b' ',1)[0]);word[w]+=1
  if v!=t+42:
   assert v>t+42
   if n:print(a,n,first.decode(),last.decode(),neq,file=out)
   n=0;neq=0;first=w;a=b.decode()
  if w==exact:
   if v!=u+42:
    if m:print(label,m,file=col)
    m=0;label=b.decode()
   m+=1;u=v;neq+=1
  n+=1;t=v;last=w
 if n:print(a,n,first.decode(),last.decode(),neq,file=out)
 if m:print(label,m,file=col)
 for s,j in word.most_common():print(j,s.decode())
if __name__=='__main__': main()
