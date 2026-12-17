"""Generate the two upper paths at proposed doubling columns.
Only the archived 140,141 traces are needed for the lower templates.
"""
import csv,gzip,json,sys
from pathlib import Path
from collections import Counter
assert __debug__
m=bytes.fromhex
word="LLRLRRLLLRLLLLLLLLL"
def upper(k):
 L=3*2**k
 one=bytearray(m('06040406 06040505 070a090a 0c090b05 06050508')+m('08050508')*(L//2-3))
 for i in range(2,k+1):
  j=6*2**i
  one[j:j+8]=m('08050506 06050508')
 q=[3*2**t for t in range(k-1,0,-1)]
 up=m('0609070a 0a0a080b 0b0b0906 06070a07 07080b08 08090906')
 two=b''.join(up+m('06090906')*(j//2-2)for j in q)+m('0609070b 0a0a080c 0b0b0906 04040407')+b''.join(m('07040407')*(j//2-1)+m('090a0c09')for j in q[::-1])+m('0704')
 assert len(one)==2*L+8 and len(two)==4*L+16*k-22
 return bytes(one),two
def path(k,root):
 x=90+3*2**k
 g=json.loads((root/'gates.json').read_text())[4]
 u=m(g['begin'])+m(g['climb'])*((x-140)//2)+m(g['top'])
 with gzip.open(root/'edge19.bin.gz','rb') as f,gzip.open(root/'edge19-stats.csv.gz','rt') as st:
  for row in csv.DictReader(st):
   if int(row['captured']):
    b=f.read(int(row['steps']))
    if int(row['x'])==140:break
 # At column 140 the two lower segments are separated by 18 moves.
 a=b[-957:-767];s=b[-749:]
 assert len(a)==190 and a[:4]==m('08050508') and a[-4:]==m('06090906')
 assert s[:4]==m('04070704')
 r=(x-140)//2
 one,two=upper(k)
 out=u+one+a[:4]*r+a+a[-4:]*r+two+s[:4]*r+s
 assert len(out)==20*x+16*k-370
 assert sum(word[c%19]=='R'for c in out)==8*x-191
 return out
def hist(b):return [b.count(i)for i in [0,19,*range(1,19)]]
if __name__=='__main__':
 root=Path(sys.argv[1])
 for k in range(5,16):
  b=path(k,root)
  import hashlib
  print(k,90+3*2**k,len(b),hashlib.sha256(b).hexdigest(),hist(b))
