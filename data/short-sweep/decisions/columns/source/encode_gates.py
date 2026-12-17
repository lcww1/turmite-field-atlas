"""Encode the frozen six-phase word for the independent scale 15 replay."""
import sys,json
for p in json.load(sys.stdin):
 for name in ('begin','climb','top','bottom'):
  print(p[name])

