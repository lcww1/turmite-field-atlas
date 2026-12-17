"""Generate reductions using only successful proof modules. Run in job root."""
from pathlib import Path
import sys,csv
stages=list(map(int,sys.argv[1:]))
assert stages and stages==[61,38,55,48,42][:len(stages)]
p='TurmiteLean.Highways.SingleRight'
f=Path('result/lean')/p.replace('.','/')
tag='After'+'x'.join(map(str,stages))
low=sorted(int(d['n']) for d in csv.DictReader(open('result/tools/remaining-low.csv')) if int(d['n']) not in stages)
imports='\n'.join(f'import {p}.Checked{i}' for i in stages)
additional='  rcases h with '+'|'.join(['rfl']*len(stages))+'\n' if len(stages)>1 else '  subst n\n'
additional+='\n'.join(f'  {"· " if len(stages)>1 else ""}exact ⟨_,_,Checked{i}.least⟩' for i in stages)
text=f'''import {p}.NineProgress
{imports}

namespace {p}.Blank.{tag}
open Compression
set_option maxRecDepth 60000
set_option maxHeartbeats 30000000

def batch : List Nat := {stages}
def outstanding := AfterNine.outstanding.filter fun n => !(batch.contains n)
def low := AfterNine.low.filter fun n => !(batch.contains n)

theorem size : outstanding.length = {571-len(stages)} := by
  unfold outstanding
  rw [AfterNine.full_spec]
  decide +kernel
theorem low_spec : low = {low} := by
  unfold low
  rw [AfterNine.low_spec]
  decide +kernel
theorem low_count : low.length = {len(low)} := by rw [low_spec]; rfl

theorem additional (n : Nat) (h : n ∈ batch) : HasPeriod (n-2) (56*n-52) := by
  simp [batch] at h
{additional}

theorem finite_iff :
    (∀ n, 7 ≤ n → HasPeriod (n-2) (predicted n)) ↔
    (∀ n ∈ outstanding, HasPeriod (n-2) (56*n-52)) :=
  AfterNine.finite_iff.trans (Frontier.restrict (all := AfterNine.outstanding) additional)

theorem first_iff :
    (¬ StandardPath 65 ∧ ∀ n, 7 ≤ n → n < 65 → StandardPath n) ↔
    (∀ n ∈ low, StandardPath n) :=
  AfterNine.first_iff.trans (Frontier.restrict (all := AfterNine.low) (done := batch)
    (P := StandardPath) fun n h => translates (additional n h))

theorem least_first_iff :
    (¬ StandardPath 65 ∧ ∀ n, 7 ≤ n → n < 65 → HasPeriod (n-2) (56*n-52)) ↔
    (∀ n ∈ low, HasPeriod (n-2) (56*n-52)) :=
  AfterNine.least_first_iff.trans (Frontier.restrict (all := AfterNine.low) additional)

end {p}.Blank.{tag}
'''
(f/(tag+'.lean')).write_text(text)
audit=Path('result/tools')/('Audit'+tag+'.lean')
audit.write_text('import '+p+'.'+tag+'\nopen '+p+'.Blank\n'+''.join(f'#print axioms Checked{i}.least\n' for i in stages)+''.join(f'#print axioms {tag}.{x}\n' for x in ['size','low_spec','finite_iff','first_iff','least_first_iff']))
print(tag)
