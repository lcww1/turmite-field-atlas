from glob import glob
def load():
 a={};e={}
 for f in sorted(glob('trials/*')):
  for l in open(f):
   w=l.split()
   if len(w)==9 and w[0]=='S':
    _,t,x,y,h,p,seed,n,stop=w;a[int(t)]=(int(x),int(y),int(h),p,seed,int(n),stop)
   elif len(w)==8 and w[0]=='R':
    _,t,b,z,d,seed,n,stop=w;e[int(t)]=(int(b),int(z),int(d),seed,int(n),stop)
 return a,e
