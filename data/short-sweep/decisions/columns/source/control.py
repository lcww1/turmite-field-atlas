"""Read-by-read comparison of the width-78 schedule with fresh physical logs."""
import sys,json,gzip,hashlib
from pathlib import Path
assert __debug__
cert=Path(sys.argv[1]);tape=Path(sys.argv[2])
assert hashlib.sha256(cert.read_bytes()).hexdigest()=='e92f990c6d48306ef4620201f39a483df74419969812c6f4bec95efcf2ff9c48'
p=json.loads(cert.read_text())
assert p['first']==[608405,191,-196,1] and p['delta']==[78,-78] and p['word']=='LLRLRRLLLRLLLLLLLLLL'
assert p['radius']==3950 and p['final_block']==99
moves=[(k%2,bytes(int(c,20) for c in s)) for row in p['rows'] for k,s in enumerate(row)]
assert sum(len(m) for k,m in moves if not k)==366272
assert sum(len(m) for k,m in moves if k)==136968
table=bytes(i%20 for i in range(256))
raw=gzip.decompress(tape.read_bytes())
assert max(raw)<=20
full=raw.translate(table)
t=608405;n=0
while t<len(full):
 assert t==608405+297788*n+68484*n*n
 b=b''.join(m*(n if k else 1) for k,m in moves)
 size=min(len(b),len(full)-t)
 assert b[:size]==full[t:t+size]
 t+=size
 if size==len(b):n+=1
print('All',len(full)-608405,'captured post-entrance labels agree exactly through move',t-1)
print(n,'complete blocks,',size,'moves checked in the last block.')
print('Lengths of fixed and repeated strings agree. Verified 20 sector source hash and declared final index 99.')

