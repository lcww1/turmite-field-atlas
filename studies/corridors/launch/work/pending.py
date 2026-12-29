from tab import load
a,e=load()
with open("pending","w") as file:
 for t in sorted(a.keys()-e.keys()):print(t,*a[t][:3],file=file)
print(len(a),len(e),len(a)-len(e))
