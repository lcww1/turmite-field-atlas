"""Optional numerical derivation of the fixed classifier.
NumPy is optional because predictions themselves use frozen integer weights.
"""
from pathlib import Path
import ast,sys,numpy as np
assert __debug__
a=np.loadtxt(Path(sys.argv[1])/'packed.csv.gz',dtype=np.int64,skiprows=1,delimiter=',')
d=np.diff(a[:,1],prepend=0)
mat=[];answers=[]
for k,l,h in ((13,4426,9304),(14,9304,17711)):
 D=3*2**(k-1);z=90+D+np.arange(l,h)
 target=d[z+D]-d[z];assert set(target)=={16*D,20*D}
 mat.append(np.column_stack([np.ones(len(z)),*[a[z+t,20:32]/z[:,None]for t in range(-2,3)]]))
 answers.append(target==20*D)
M=np.vstack(mat);Y=np.concatenate(answers)
weights,residuals,rank,values=np.linalg.lstsq(M,Y,rcond=1e-3)
frozen=next(x for x in Path(__file__).with_name('forecast.py').read_text().splitlines() if x.startswith('coef='))
source=ast.literal_eval(frozen.partition('=')[2]);assert np.rint(weights*1000000).astype(np.int64).tolist()==source
print('Reconstructed the 61 coefficients from',len(Y),'earlier samples. Numerical rank',rank)
print('Resubstitution matches',np.count_nonzero((M@weights>0.4)==Y))
