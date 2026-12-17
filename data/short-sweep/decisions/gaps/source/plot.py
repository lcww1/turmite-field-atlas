"""Make the publication figure from the checked long-gap costs and complete bands."""
import csv,sys
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Patch
from matplotlib.ticker import ScalarFormatter, FixedLocator
src=Path(sys.argv[1]); dst=Path(sys.argv[2])
def table(name):
    with (src/name).open() as f:return list(csv.DictReader(f))
costs=table('costs.csv');milestones=table('milestones.csv')
bands=[q for q in table('bands.csv') if int(q['lower'])>=128 and int(q['complete'])]
N=int(milestones[-1]['M'])
ink='#162f40';grey='#526672';rule='#d7e0e4';blue='#135ea5';red='#b3472f'
palette=['#85a8cf','#175b8e','#17937f','#d77b40']
plt.rcParams.update({'font.size':11,'font.family':'DejaVu Sans','axes.labelcolor':ink,
    'text.color':ink,'xtick.color':grey,'ytick.color':grey,'axes.edgecolor':rule,
    'axes.spines.top':False,'axes.spines.right':False,'axes.titlelocation':'left'})
fig=plt.figure(figsize=(14.8,7.2))
fig.text(.052,.921,"How much do long discovery gaps cost on blank LLRR?",fontsize=22,fontweight='bold')
fig.text(.052,.865,f"Through 250 billion moves   ·   {N:,} complete gaps   ·   {len(costs):,} longer than their opening area. The last open gap is excluded.",fontsize=12.3,color=grey)
ax=fig.add_axes([.069,.237,.4,.457]); bx=fig.add_axes([.565,.237,.405,.457])
fig.text(.052,.775,"A    Cumulative charge",fontsize=15,fontweight='bold')
fig.text(.538,.775,"B    Contributions by opening area",fontsize=15,fontweight='bold')
# S_M is constant between charge events. Draw the exact integer-record values
# at both endpoints and a log-uniform sample of the intervening staircase.
x=[];y=[];prev=0;amount=0
for c in costs+[{'area':N+1,'running_fee':0}]:
    m=int(c['area'])
    if prev and m>prev+1:
        nstep=min(20,m-1-prev)
        for j in np.unique(np.rint(np.geomspace(prev+1,m-1,nstep)).astype(int)):
            x.append(j); y.append(amount/j**2)
    if m>N:break
    amount=int(c['running_fee'])
    x.append(m); y.append(amount/m**2)
    prev=m
ax.set_xscale('log');ax.set_yscale('log')
ax.set_xlim(2,2.4e7);ax.set_ylim(.018,3.4)
ax.grid(axis='y',color=rule,linewidth=.75);ax.set_axisbelow(True)
ax.plot(x,y,lw=1.45,color=blue)
ax.axhline(2,ls='--',lw=1.4,color=red)
ax.text(1.5e7,2.18,'Sufficient ceiling  2',color=red,ha='right',fontsize=10.5)
ax.scatter([4,N],[1.5,amount/N**2],s=37,color=blue,zorder=3)
ax.annotate('1.50 at 4 cells',(4,1.5),xytext=(22,.99),color=blue,fontsize=10,
            arrowprops={'arrowstyle':'-','color':blue})
ax.annotate(f'{amount/N**2:.4f} at {N:,} cells',(N,amount/N**2),xytext=(1.4e7,.028),ha='right',fontsize=10,color=blue,
            arrowprops={'arrowstyle':'-','color':blue})
ax.set_yticks([.02,.05,.1,.2,.5,1,2],labels=['0.02','0.05','0.1','0.2','0.5','1','2'])
ax.yaxis.set_minor_locator(FixedLocator([]))
ax.set_xticks([10,100,1000,10000,100000,1000000,10000000])
ax.set_xlabel('Completed gaps M',labelpad=10)
ax.set_ylabel('Sum of long-gap charges / M²',labelpad=8)
j=np.arange(len(bands));bot=np.zeros(len(bands))
for item,c in zip(['width','east','row','outward'],palette):
    chunks=np.array([int(q[item])/int(q['lower'])**2 for q in bands])
    bx.bar(j,chunks,bottom=bot,color=c,width=.75)
    bot+=chunks
bx.set_axisbelow(True);bx.grid(axis='y',color=rule,linewidth=.75)
bx.set_xticks(j,[r'$2^{'+str(int(q['lower']).bit_length()-1)+'}$' for q in bands],fontsize=9.1)
bx.set_xlim(-.7,len(bands)-.3);bx.set_ylim(0,1.70)
bx.axhline(1.5,ls='--',lw=1.4,color=red)
bx.text(len(bands)-1,1.535,'Sufficient ceiling  1.5',color=red,ha='right',fontsize=10.5)
bx.set_ylabel('Charge in band / N²',labelpad=8)
bx.set_xlabel('First opening area N in each complete band [N, 2N)',labelpad=10)
bx.legend(handles=[Patch(facecolor=c,label=l) for c,l in zip(palette,['Width','East at x = 0','Return row','Outward surplus'])],
    bbox_to_anchor=(0,1.002),loc='lower left',borderaxespad=0,frameon=False,ncol=4,fontsize=9,handlelength=1.35,columnspacing=1.16,handletextpad=.45)
fig.text(.052,.082,'The charge uses the footprint width and final directional counts in each gap. The ceilings are sufficient for a quadratic bound on the discovery clock.',fontsize=11.5,color=ink)
fig.text(.052,.041,'These ratios describe a finite replay. A proof for every future gap remains open. Panel B starts at 128 cells and omits the unfinished final band.',fontsize=10.7,color=grey)
fig.savefig(dst,dpi=150,facecolor='white')

