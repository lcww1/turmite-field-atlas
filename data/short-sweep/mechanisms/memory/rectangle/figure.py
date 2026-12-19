"""Rebuild the two-rule comparison from the exact ring and phase tables."""
import csv
import json
from fractions import Fraction
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
from matplotlib import pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.ticker import PercentFormatter
base=Path(__file__).resolve().parent
ink,gray,teal,red='#162d3b','#536672','#086e86','#c74c24'
plt.rcParams.update({'font.size':12,'font.family':'DejaVu Sans','text.color':ink,
                     'axes.labelcolor':ink,'xtick.color':gray,'ytick.color':gray})
fig,(a,b)=plt.subplots(1,2,figsize=(13.8,6.3))
fig.subplots_adjust(left=.076,right=.969,top=.715,bottom=.225,wspace=.235)
fig.text(.04,.919,'Two walks with the same discovery rate and mean age',size=20,weight='bold')
fig.text(.04,.858,'Each discovers one site per four moves in the limit. Each has limiting mean normalised age 3.',color=gray,size=13)
for ax,title in [(a,'Fraction of moves missing the window'),(b,'Live sites across a revolution')]:
    ax.set_title(title,fontsize=14,fontweight='bold',loc='left',pad=13)
    ax.set_axisbelow(True)
    ax.grid(axis='y',color='#dce5e8',lw=1)
    ax.spines[['top','right','left']].set_visible(False)
    ax.spines['bottom'].set_color('#adbfc5')
    ax.tick_params(length=0,pad=7)
rows=[row for row in csv.DictReader((base/'classes.csv').open()) if row['region']=='inner']
positive=[row for row in rows if int(row['gap_slope'])>0]
mass=len(positive)/len(rows)
atom=sum(4*int(row['gap_intercept'])-536-int(row['A'])>8 for row in positive)/len(rows)
ref=json.loads((base.parent/'shell-18.json').read_text())
strict={Fraction(row['strict']) for row in ref['results'].values()}
assert strict=={Fraction(19,128)} and mass==.75 and atom==.375
for k,m,v,color,style in [(4,mass,atom,red,'-'),(8,3/8,float(strict.pop()),teal,'--')]:
    a.plot([0,k],[m,m],ls=style,color=color,lw=3)
    a.plot([k,9],[0,0],ls=style,color=color,lw=3)
    a.plot([k,k],[m,0],ls=':',color=color,lw=1.25)
    a.scatter([k,k],[m,0],s=68,edgecolor=color,facecolor='white',lw=2,zorder=5)
    a.scatter([k],[v],s=90,color=color,edgecolor='white',lw=1.2,zorder=6)
a.set(xlim=(0,9),ylim=(-.05,.83),xticks=[1,2,3,4,5,6,7,8,9],yticks=[0,.1875,.375,.5625,.75])
a.yaxis.set_major_formatter(PercentFormatter(1,decimals=2))
a.set_yticklabels(['0','18.75%','37.5%','56.25%','75%'])
a.set_xlabel('Window coefficient  d   in   d √t',labelpad=12)
a.annotate('3/8 for both',xy=(4,.375),xytext=(4.65,.525),color=ink,fontsize=11,
           arrowprops=dict(arrowstyle='-',color=gray))
a.text(7.55,.115,'19/128',color=teal,ha='right',fontsize=11)
phases=list(csv.DictReader((base/'phase.csv').open()))
for k,color,style in [(6,red,'-'),(18,teal,'--')]:
    pts=[(int(x['phase'])/int(x['J']),float(Fraction(x['live_over_n']))/(int(x['J'])/2)**.5)
         for x in phases if len(x['word'])==k]
    b.plot(*zip(*pts),ls=style,color=color,lw=3,clip_on=False)
b.set(xlim=(0,1),ylim=(1.8,4.2),xticks=[0,.25,.5,.75,1],yticks=[2,2.5,3,3.5,4])
b.set_xticklabels(['0','¼','½','¾','1'])
b.set_xlabel('Fraction of a revolution',labelpad=12)
b.set_ylabel('Live sites / √t',labelpad=8)
fig.legend([Line2D([],[],color=red,lw=3),Line2D([],[],color=teal,lw=3,ls='--')],
           ['LLRRRL   ·   Lutfalla rectangle','18-letter Atlas expansion'],
           loc='lower left',frameon=False,bbox_to_anchor=(.056,.044),ncols=2,handlelength=3)
fig.text(.969,.073,'Filled dots give strict tails at the atoms.',color=gray,ha='right',size=11)
fig.savefig('comparison.png',dpi=150)
