"""Text input for monitor.cpp. Feed the locked pattern JSON on stdin."""
import json,sys
for p in json.load(sys.stdin):
 for k in ('begin','climb','top','bottom'): print(p[k])
 print(len(p['contact']))
 for row in p['contact']: print(*row)

for p in json.load(open(sys.argv[1])):
 for k in ('begin','climb','top','bottom'): print(p[k])
