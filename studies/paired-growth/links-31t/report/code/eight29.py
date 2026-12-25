"""Diagnostic fixed from the 27-28T counterexamples before the new separations."""
def decision(call,change,p,q):
    home=(0,0,0)
    if call and change==(1 if call==1 else 2):
        predicted = p if call==1 else q
        if len(predicted)==8 and home not in predicted and q[0] not in p:
            return -call
    return call
