"""Mechanism diagram and physical trajectory profile generated from the raw tape."""
import gzip, numpy as np
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
from segments import get,split
from scan import translation
from pathlib import Path
import matplotlib.ticker as ticker


mpl.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.spines.left':False,'axes.spines.bottom':False})
ink='#122E43';muted='#496172';s1='#007965';s2='#A64014';light='#D9E5EA'
r=get('selected.json')
buf=gzip.decompress(Path('replay/streams/135608.bin.gz').read_bytes())
tape=split(r[135608],buf)[1][593339:-85532]
h=(3+np.cumsum(np.frombuffer(tape.translate(translation),np.uint8).astype(int)*2-1))&3
x=np.r_[0,np.cumsum(np.array([0,1,0,-1])[h])]
y=np.r_[0,np.cumsum(np.array([1,0,-1,0])[h])]
assert (x[-1],y[-1],x.min())==(0,-49153,-2814)
fig=plt.figure(figsize=(13,6),facecolor='white')
fig.text(.046,.924,'Why the crossing at 135,608 takes 34,188 extra moves',fontsize=19,fontweight='bold',color=ink)
fig.text(.046,.859,'The earlier crossing leaves different colours at the next decision. One step becomes a 132,493-step excursion.',fontsize=11,color=muted)
ax=fig.add_axes([.043,.103,.48,.64]);ax.axis('off');ax.set(xlim=(-.12,3.36),ylim=(-.34,3.75))
ax.text(-.1,3.68,'A   How three departures change the next turn',fontweight='bold',fontsize=12,color=ink)
for j,title in enumerate(['First contact','Later contact','Next crossing']):ax.text(.72+j,3.15,title,ha='center',fontsize=10,color=muted)
for y0,label,vals,cols in [(2.5,'86,455 → 86,456',[4,5,6],[s1]*3),(.88,'135,607 → 135,608',[4,4,5],[s1,s2,s1])]:
    ax.text(-.08,y0+.16,label.split(' → ')[0],ha='left',va='center',fontweight='bold',color=ink)
    ax.text(-.08,y0-.16,'→ '+label.split(' → ')[1],ha='left',va='center',color=muted,fontsize=9)
    for j,(a,col,d) in enumerate(zip(vals,cols,['west','east','west'])):
        xx=.72+j
        ax.scatter([xx],[y0],s=790,c=col,zorder=3)
        ax.text(xx,y0,str(a),ha='center',va='center',color='white',fontweight='bold',fontsize=13)
        ax.text(xx,y0-.42,d+' in',ha='center',fontsize=9,color=muted)
        if j:ax.annotate('',(xx-.13,y0),(xx-.86,y0),arrowprops=dict(arrowstyle='->',color=muted))
    ax.text(.72,y0-.76,'One site, visited three times' if vals[-1]==6 else 'Middle visit lies 49,152 rows lower',color=ink if vals[-1]==6 else s2,ha='left',fontsize=9.5)
    ax.text(2.72,y0-.76,'L · south' if vals[-1]==6 else 'R · north',ha='center',fontsize=9.5,fontweight='bold',color=ink)
ax=fig.add_axes([.589,.233,.363,.45])
fig.text(.553,.732,'B   Vertical position during the excursion',fontweight='bold',fontsize=12,color=ink)
a=621538-593339;b=a+98304
ax.axvspan(a,b,color='#FBE8DF')
ax.grid(axis='y',color=light);ax.plot(y,color=ink,lw=1.65)
ax.plot(range(a,b+1),y[a:b+1],color=s2,lw=1.8)
ax.set(xlim=(-2300,len(tape)+2200),ylim=(-56000,10000))
ax.set_yticks([0,-20000,-40000]);ax.set_xticks([0,50000,100000,132493])
for axis in (ax.xaxis,ax.yaxis):axis.set_major_formatter(ticker.StrMethodFormatter('{x:,.0f}'))
ax.tick_params(colors=muted,length=0,labelsize=9);ax.set_xlabel('Moves since the changed turn',color=muted,labelpad=9)
ax.text(40000,2600,'98,304-step descent',color=s2,fontweight='bold',fontsize=10)
ax.text(126000,-53950,'Exit  −49,153 rows',ha='right',color=ink,fontsize=9)
fig.text(.045,.055,'Numbers inside circles are old colours. Coordinates use the half-turned frame. The vertical profile uses every recorded step.',fontsize=9.4,color=muted)
fig.savefig('break.png',dpi=160)
