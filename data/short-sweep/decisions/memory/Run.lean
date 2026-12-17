import TurmiteLean.Highways.Memory.Compute

/-! Plain-text driver. One record per line, separated by single spaces.
id literal-word heading dx dy turns
Headings 0,1,2,3 are N,E,S,W. Each record starts at a translated origin.
-/

open TurmiteLean TurmiteLean.Highways.Memory.Keys

def heading : Nat → Option Side
  | 0 => some .north
  | 1 => some .east
  | 2 => some .south
  | 3 => some .west
  | _ => none

def input (line : String) : IO Unit := do
  let [label,word,h,dx,dy,turns] := line.trimAscii.toString.splitOn " " |
    throw (IO.userError "Need id, word, heading, drift x and y, and turns")
  let some dx := dx.toInt? | throw (IO.userError "Invalid drift")
  let some dy := dy.toInt? | throw (IO.userError "Invalid drift")
  let some initial := h.toNat?.bind heading | throw (IO.userError "Bad heading")
  let mut hd := initial
  let mut point : Cell := (0,0)
  let mut seen : Array Cell := #[]
  for c in turns.toList do
    let r ← match c with
      | 'L' => pure Rotor.left
      | 'R' => pure Rotor.right
      | _ => throw (IO.userError "Bad turn")
    seen := seen.push point
    hd := Parity.turn r hd
    point := neighbour point hd
  unless hd == initial && point == (dx,dy) && point != (0,0) do
    throw (IO.userError "Bad endpoint")
  unless word.length > 0 && word.toList.all (fun c => c == 'L' || c == 'R') do
    throw (IO.userError "Bad word")
  let tape := seen
  let z := fun i : Fin tape.size => tape[i]
  let d := threshold z (dx,dy) word.length
  let b := TurmiteLean.Highways.Memory.horizon tape.size (dx,dy)
  IO.println s!"{label},{word},{tape.size},{dx},{dy},{d},{b}"

def main (args : List String) : IO Unit := do
  let [path] := args | throw (IO.userError "Pass one input filename")
  IO.println "id,word,period,dx,dy,D,U"
  for line in (← IO.FS.lines path) do input line
