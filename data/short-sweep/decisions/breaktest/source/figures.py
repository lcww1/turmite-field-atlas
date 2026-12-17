"""Build two charts directly from the scored records."""
from pathlib import Path
import csv,gzip,json,sys
import numpy as np
import matplotlib
matplotlib.use('Agg')
from matplotlib import pyplot as plt,ticker
from matplotlib.lines import Line2D
from matplotlib.patches import FancyArrowPatch,Patch
out=Path(sys.argv[1])
P=json.loads((out/'results.json').read_text())
S=P['segments'];B=P['break_test'];F=B['first'];D=49152
ink='#143344';slate='#425F6B';blue='#145F9D';rust='#B34A20';green='#007769';grid='#DBE5E9';pale='#E1F0ED'
plt.rcParams.update({'font.size':11,'font.family':'DejaVu Sans','text.color':ink,
 'axes.labelcolor':ink,'axes.titlecolor':ink,'axes.titleweight':'bold','axes.titlesize':12,
 'xtick.color':slate,'ytick.color':slate,'axes.edgecolor':grid,'axes.axisbelow':True})
def title(f,main,note):
 f.text(.062,.955,main,weight='bold',fontsize=20,va='top')
 f.text(.062,.884,note,fontsize=11.5,va='top',color=slate)
def style(a):
 for key in ('left','right','top'):a.spines[key].set_visible(False)
 a.grid(axis='y',lw=.7,color=grid)
 a.tick_params(length=0,pad=5)
def save(f,name):
 f.savefig(out/(name+'.png'),dpi=145,facecolor='white')
 plt.close(f)
def plot_break():
 r=np.loadtxt(out/'scores.csv.gz',skiprows=1,delimiter=',',dtype=np.int64).T
 x=r[0];step=r[3];m=(step==0)|(step==4*D)
 fig=plt.figure(figsize=(12.5,8.3))
 title(fig,'Where the two duration choices break',
  'Each crossing is compared with the one 49,152 columns earlier. The band is the original forecast window for the first failure.')
 a=fig.add_axes([.095,.543,.865,.252]);style(a)
 a.set_title('Increase in moves divided by 49,152',loc='left',pad=12)
 a.axvspan(134767,137715,fc=pale,zorder=-3)
 a.scatter(x[m],16+step[m]/D,s=3,color=blue,linewidths=0)
 a.scatter(x[~m],16+step[~m]/D,s=3,color=rust,linewidths=0)
 a.axvline(F,color=rust,lw=1.2,ls='--')
 a.set_xlim(x[0]-70,x[-1]+100)
 a.set_xticks([116105,120000,124000,128000,132000,136000]);a.xaxis.set_major_formatter(ticker.StrMethodFormatter('{x:,.0f}'))
 a.set_yticks([8,12,16,20,24,28,32]);a.set_xlabel('Starting column x',labelpad=8)
 a.annotate(f'First failure at {F:,}',xy=(F,.83),xytext=(F-1900,.83),
   xycoords=('data','axes fraction'),textcoords=('data','axes fraction'),ha='right',va='center',
   color=rust,weight='bold',arrowprops=dict(arrowstyle='-|>',color=rust,lw=1.3))
 t=fig.add_axes([.235,.125,.70,.238]);style(t)
 t.grid(visible=False);t.grid(axis='x',color=grid)
 order=['d16','median','linear','inherited'];labels=['Always short','Median rule','Linear rule','Inherited duration']
 t.set_xlim(0,1.05);t.set_ylim(-.75,3.65)
 t.set_yticks(np.arange(4),labels[::-1])
 for j,name in enumerate(order):
  n=S['before_break']['n'];hits=S['before_break']['hits'][name]
  t.barh(3-j,1,color=grid,height=.48,zorder=1)
  t.barh(3-j,hits/n,color=green if name=='linear' else blue,height=.48,zorder=2)
  t.text(1.02,3-j,f'{hits:,}',va='center',ha='left',weight='bold',color=ink)
 t.xaxis.set_major_formatter(ticker.PercentFormatter(xmax=1,decimals=0))
 fig.text(.064,.407,f"Single-duration matches among the {n:,} new crossings before the first failure",weight='bold',fontsize=13)
 fig.text(.064,.035,'The old inherited duration can fall outside both choices. This diagnostic panel ends at the observed break.',color=slate,fontsize=10.5)
 save(fig,'break')
def square():
 data=[]
 with gzip.open(out/'inventory.csv.gz','rt')as f:
  for row in csv.DictReader(f):
   if 116104<=int(row['x'])<=116153:data.append(row)
 assert len(data)==50
 fig=plt.figure(figsize=(12.5,7.75))
 title(fig,'Four states behind the two duration choices',
    'Compare changes in the colour populations since each reset. A move up the square selects the longer crossing.')
 a=fig.add_axes([.045,.23,.345,.495]);a.set_aspect('equal');a.axis('off');a.set_xlim(-.34,1.34);a.set_ylim(-.27,1.27)
 for sx in (0,1):
  a.add_patch(FancyArrowPatch((.125,sx+.041),(.875,sx+.041),arrowstyle='-|>',lw=1.8,color=blue,mutation_scale=15))
  a.add_patch(FancyArrowPatch((.875,sx-.041),(.125,sx-.041),arrowstyle='-|>',lw=1.8,color=blue,mutation_scale=15))
  a.text(.5,sx+.077,'A',color=blue,ha='center',va='bottom',weight='bold')
  a.text(.5,sx-.074,'B',color=blue,ha='center',va='top',weight='bold')
  a.add_patch(FancyArrowPatch((sx-.041,.11),(sx-.041,.89),arrowstyle='-|>',lw=2.2,color=rust,mutation_scale=15))
  a.add_patch(FancyArrowPatch((sx+.041,.89),(sx+.041,.11),arrowstyle='-|>',lw=1.8,color=blue,mutation_scale=15))
  a.text(sx-.078,.50,'H',color=rust,ha='right',va='center',weight='bold')
  a.text(sx+.078,.50,'C',color=blue,ha='left',va='center',weight='bold')
  for sy in (0,1):
   a.text(sx,sy,f'{sx}, {sy}',ha='center',va='center',color='white',weight='bold',
    bbox=dict(boxstyle='round,pad=.45',facecolor=ink,edgecolor='none'))
 fig.text(.065,.763,'Pair of population differences',weight='bold',fontsize=13)
 fig.text(.427,.763,'An observed stretch after column 116,104',weight='bold',fontsize=13)
 for j,(code,col,label)in enumerate([('u',blue,'Colour 7'),('v',green,'Colour 9')]):
  t=fig.add_axes([.49,.542-.236*j,.464,.127]);style(t)
  ids=np.arange(len(data))
  ys=[int(r[code]) for r in data]
  t.step(ids,ys,where='post',lw=1.9,color=col)
  t.set_xlim(0,49);t.set_ylim(-.15,1.15);t.set_yticks([0,1])
  t.set_title(label,loc='left',color=col,pad=7)
  t.set_xticks(np.arange(0,50,5))
  if j==1:
   k=[i for i in ids[1:] if not ys[i-1] and ys[i]]
   t.scatter(k,np.ones(len(k)),s=55,color=rust,marker='^',edgecolors='white',zorder=6)
   t.set_xlabel('Crossings beyond column 116,104',labelpad=6)
  else:t.set_xticklabels([])
 fig.text(.063,.165,'Each coordinate is divided by 49,152. The triangular marks show transitions from 0 to 1 in colour 9.',color=ink,fontsize=11)
 fig.text(.063,.105,'These differences use the actual field at the end of the crossing. They diagnose the branch after it has occurred.',color=slate,fontsize=10.5)
 fig.text(.063,.056,'An exact relation on the recorded prefix does not guarantee the next transition.',color=slate,fontsize=10.5)
 save(fig,'square')
if F and F>116154:plot_break();square()

