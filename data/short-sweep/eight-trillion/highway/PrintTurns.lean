import Family
open Strip

/-- The independent Python construction reads these finite examples.
This cross-check plays no role in the proof of the family. -/
def main : IO Unit := do
  for k in [0,1,2,3,4,8,16,64] do
    let w := String.ofList ((route k).map fun e => if e.2 then 'R' else 'L')
    IO.println s!"{k} {w}"
