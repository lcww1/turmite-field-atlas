import re
def read(f):
    data={}
    for l in open(f):
        if l.startswith('SHELL '):
            t,w,h,n=map(int,l.split()[1:])
            data[t]=(n,w,h,999999,999999)
        elif l.startswith('sample step '):
            t,n,w,h,x,y=map(int,re.findall('-?[0-9]+',l))
            if t in data: assert data[t][:3]==(n,w,h)
            data[t]=(n,w,h,x,y)
    return data
if __name__=='__main__':
    data=read('inputs/LRRRRLLR.log')
    data[21664540532]=(5000001203,70723,70712,999999,999999)
    for t,row in sorted(data.items()): print(t,*row)
