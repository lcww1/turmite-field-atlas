"""Draw the actual three local tile tests. Supply a copy of output/."""
from resetcheck import P,M,C,make,word,root
import matplotlib
matplotlib.use('Agg')
from matplotlib import pyplot as plt
from matplotlib.patches import Rectangle
from matplotlib.lines import Line2D
ink='#123344';slate='#47616A';blue='#1261A0';orange='#BE4519';green='#007866';grid='#CFDDE0'
fig=plt.figure(figsize=(12.5,7.3))
fig.text(.055,.948,'One marked tile adds sixteen moves',color=ink,fontsize=21,weight='bold',va='top')
fig.text(.055,.881,'In the proposed stack the head goes down, returns from below, then climbs and turns back.',color=slate,fontsize=12,va='top')
fig.text(.055,.837,'Numbers give the required colours at the upper gate. A dot leaves the initial colour unrestricted.',color=slate,fontsize=12,va='top')
handles=[Line2D([0],[0],color=c,lw=2.3,label=t) for t,c in [('First descent',blue), ('Ascent and turnaround',orange), ('Final descent',green)]]
fig.legend(handles=handles,ncol=3,loc='upper left',bbox_to_anchor=(.047,.794),frameon=False,fontsize=11)
for i,(name,rows) in enumerate(zip(['Plain pair','Marker','Cap'],[P,M,C])):
 left=.05+i*.315
 n=len(rows)
 fig.text(left+.13,.70,name,color=ink,fontsize=15,weight='bold',ha='center')
 ax=fig.add_axes([left,.175,.26,.48])
 ax.set_xlim(-.7,5.7);ax.set_ylim(-1.18,8.9);ax.axis('off');ax.set_aspect('equal')
 y0=(8-n)//2
 for u in range(5):
  ax.text(u+.5,y0-.90,'x−'+str(8-u),fontsize=9,color=slate,ha='center',va='center')
 for v,row in enumerate(rows):
  for u,a in enumerate(row):
   ax.add_patch(Rectangle((u,v+y0),1,1,fc='#E6F0F1' if a else '#F7F9FA',ec=grid,zorder=0))
   ax.text(u+.5,v+y0+.5,str(a) if a else '·',color=ink if a else '#8FA8A9',fontsize=12,ha='center',va='center',zorder=6,weight='bold',
    bbox=dict(boxstyle='circle,pad=0.14',facecolor='#FFFFFF'if a else 'none',edgecolor='none',alpha=.96))
 a=make(rows);dur=[]
 for j,(h,u,v,col) in enumerate([(2,-6,n-1,blue),(0,-5,0,orange),(2,-4,n-1,green)]):
  dx=[-.15,.06,.13][j]
  ys=[v+y0+.5+(1 if h==2 else -1)];xs=[u+8.5+dx]
  while 0<=v<n:
   xs.append(u+8.5+dx);ys.append(v+y0+.5+dx)
   c=a[u,v];a[u,v]=c%19+1
   h=(h+(1 if word[c%19]=='R'else -1))%4
   u+=[0,1,0,-1][h];v+=[1,0,-1,0][h]
  dur.append(len(xs)-1)
  ax.plot(xs,ys,lw=2.2,alpha=.78,color=col,zorder=4)
  ax.annotate('',xy=(u+8.5+dx,v+y0+.5),xytext=(xs[-1],ys[-1]),
    arrowprops=dict(color=col,arrowstyle='-|>',lw=1.95,shrinkA=0,shrinkB=0))
  if i==2 and j==1:break
 label=' + '.join(map(str,dur))+' = '+str(sum(dur))+' moves'
 fig.text(left+.13,.127,label,color=ink,fontsize=13,weight='bold',ha='center')
 fig.text(left+.13,.088,['Two pairs cost 24 moves','Same height as two pairs','Turns the ascent into a descent'][i],color=slate,fontsize=11,ha='center')
fig.text(.055,.025,'Lines are offset to distinguish passes. Tiles occupy disjoint rows in a stack. Actual moves stay on the square lattice.',color=slate,fontsize=10)
fig.savefig(root/'tiles.png',dpi=145)

