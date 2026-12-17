"""Draw two new figures directly from archived integer labels and clock records."""
import csv,gzip,sys,math
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
from matplotlib import pyplot as plt
from matplotlib import ticker
from matplotlib.lines import Line2D
from matplotlib.patches import Patch
out=Path(sys.argv[1])
ink='#123344';slate='#47616A';blue='#1261A0';accent='#BE4519';green='#007866';grid='#D4E0E2';pale='#ECF6F3'
plt.rcParams.update({'font.size':11,'axes.spines.right':False,'axes.spines.top':False,
 'font.family':'DejaVu Sans','text.color':ink,'axes.labelcolor':ink,'axes.edgecolor':'#B8CACC',
 'xtick.color':slate,'ytick.color':slate,'axes.titleweight':'bold','axes.titlesize':12.5,
 'axes.titlecolor':ink,'axes.axisbelow':True,'path.simplify':False})
def save(f,name):
 f.savefig(out/(name+'.png'),dpi=158,facecolor='white')
 plt.close(f)
def head(f,main,sub):
 f.text(.064,.96,main,fontsize=20,fontweight='bold',ha='left',va='top')
 f.text(.064,.897,sub,fontsize=12,color=slate,ha='left',va='top')
def nice(ax):
 ax.spines.left.set_visible(False)
 ax.tick_params(length=0,pad=6)
 ax.grid(axis='y',lw=.7,color=grid)
def draw_motion():
 fig,axes=plt.subplots(2,1,figsize=(12,8))
 fig.subplots_adjust(left=.09,bottom=.145,right=.97,top=.746,hspace=.525)
 head(fig,'The same two gates, very different journeys',
      'Two column crossings of the 19-letter walk. Distances are divided by the column number x.')
 swatches=[Line2D([0],[0],lw=2.8,color=c,label=label) for c,label in
   [(blue,'North–south position'),(accent,'Distance west of the leading column')]]
 swatches.append(Patch(color=pale,label='Between the two gates'))
 fig.legend(handles=swatches,ncol=3,frameon=False,loc='upper left',bbox_to_anchor=(.055,.857))
 with gzip.open(out/'edge19.bin.gz','rb') as f, gzip.open(out/'edge19-stats.csv.gz','rt') as st:
  for row in csv.DictReader(st):
   if int(row['captured'])==0:continue
   i=int(row['x']);g=int(row['gain']);d=int(row['steps'])
   b=f.read(d)
   if i not in [11281,24668]: continue
   c=np.frombuffer(b,dtype=np.uint8)%19
   h=(1+np.cumsum(np.where(np.isin(c,[2,4,5,9]),1,-1)))%4
   u=np.r_[0,np.cumsum(np.array([0,1,0,-1])[h])]
   v=np.r_[41-i,41-i+np.cumsum(np.array([1,0,-1,0])[h])]
   assert u[-1]==1 and v[-1]==40-i
   k=8*i+[97,221,101,205,85,165][(i-140)%6]
   assert (u[k],v[k],u[d-181],v[d-181])==(-6,i-92,-10,16-i)
   ax=axes[0 if i==11281 else 1]
   nice(ax)
   ax.set_title(f'Column {i:,}     ·     {d:,} moves     ·     {g:,} new cells',loc='left',pad=9)
   ax.set_xlim(0,14.25);ax.set_ylim(-1.15,1.16)
   ax.axvspan(k/g,(d-181)/g,color=pale,linewidth=0)
   ax.axhline(0,color='#BDD0D2',linewidth=.8)
   times=np.arange(d+1)/g
   ax.plot(times,v/i,color=blue,lw=1.6)
   ax.plot(times,-u/i,color=accent,lw=1.6)
   ax.scatter([k/g,(d-181)/g],[v[k]/i,v[d-181]/i],color=green,s=35,zorder=5,edgecolor='white')
   ax.text(k/g-.09,.98,'in',ha='right',va='bottom',color=green,fontsize=10,fontweight='bold')
   ax.text((d-181)/g+.095,-1.06,'out',color=green,ha='left',fontsize=10,fontweight='bold')
   ax.set_xticks(np.arange(15));ax.set_yticks([-1,-.5,0,.5,1])
   ax.text(.995,1.06,f'{d/g:.4f} moves / new cell',ha='right',va='baseline',transform=ax.transAxes,color=green,fontweight='bold')
   if i==24668:
    ax.text(8.95,.72,'The interior stays close to the front.',fontsize=12,color=slate)
    ax.text(8.95,.22,'The walk reaches only 43 columns back.',fontsize=11,color=slate)
    break
 axes[1].set_xlabel('Elapsed moves divided by the total number of new cells in that crossing',labelpad=10)
 fig.text(.064,.026,'The last 181 moves follow a fixed route for each parity. Both examples come from the earlier exploratory panel.',fontsize=10,color=slate)
 save(fig,'gates')
def draw_scale():
 A=np.loadtxt(out/'scale.csv.gz',skiprows=1,delimiter=',',dtype=np.int64).T
 x,d,g=A[:3]
 fig=plt.figure(figsize=(12,8.4));head(fig,'From an irregular clock to two exact choices',
     'For each new column, use the duration 24,576 columns earlier. The long branch adds 98,304 more moves than the short one.')
 q=fig.add_gridspec(2,1,top=.787,bottom=.146,left=.097,right=.971,hspace=.56,height_ratios=[1,1])
 a,b=[fig.add_subplot(q[k]) for k in range(2)]
 for ax in (a,b):nice(ax)
 a.set_title('The original clock     ·     moves per new cell',loc='left',pad=9)
 ids=np.arange(140,68000)
 a.scatter(ids,d[ids]/g[ids],color=blue,s=.55,alpha=.5,lw=0,rasterized=True)
 a.set_xlim(0,68000);a.set_ylim(7.75,14.25)
 a.axvspan(60000,66000,color=pale,zorder=-2)
 a.xaxis.set_major_formatter(ticker.StrMethodFormatter('{x:,.0f}'))
 a.set_yticks([8,10,12,14])
 a.set_xlabel('Column x',labelpad=7)
 for v in (8,14):a.axhline(v,color=green,lw=1,ls=(0,(4,4)))
 a.scatter(90+3*2**np.arange(4,15)+2, (d[90+3*2**np.arange(4,15)+2]/g[90+3*2**np.arange(4,15)+2]),s=18,color=accent,lw=0,zorder=5)
 a.text(.995,1.065,'Orange dots mark the smallest values of d − 8g',ha='right',transform=a.transAxes,color=accent,fontsize=10)
 b.set_title('The difference across scales     ·     increase in duration divided by 24,576',loc='left',pad=9)
 ids=np.arange(60000,68000);q=(d[ids]-d[ids-24576])/24576
 b.set_xlim(59900,68100);b.set_ylim(min(7,q.min()-.5),max(30,q.max()+.5))
 b.axvspan(60000,66000,color=pale)
 b.axvline(66000,color=green,lw=1.2)
 b.axvline(66953,color=accent,lw=1.1,ls='--')
 b.scatter(ids,q,s=3,c=np.where(ids<66953,green,accent),lw=0,rasterized=True)
 b.set_yticks(sorted(set([16,20]+list(range(10,int(q.max())+1,5)))-{15}))
 b.xaxis.set_major_formatter(ticker.StrMethodFormatter('{x:,.0f}'))
 b.set_xlabel('Column x',labelpad=7)
 b.text(60100,b.get_ylim()[1]-2,'6,000 / 6,000 in the two predicted branches',fontsize=11,color=green,fontweight='bold')
 b.annotate('First failure at 66,953',xy=(66953,11.7),xytext=(65400,11.7),color=accent,ha='right',va='center',weight='bold',fontsize=10,arrowprops={'arrowstyle':'->','color':accent})
 fig.text(.064,.026,'The green band covers the primary test. The next 2,000 intervals tested where the relation would fail.',fontsize=10,color=slate)
 save(fig,'clock')
draw_motion()
draw_scale()

