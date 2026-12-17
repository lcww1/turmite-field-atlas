import BlockClock
/-! Conditional transport of the supplied length-20, width-78 schedule.
The exterior coordinate map is the 20-sector polygon certificate with repeated
adjacent entries merged. This file proves size descent in all cases. The
per-sector visit comparisons and finite replay are checked outside Lean. -/
namespace Control
open StripGeometry StripMotion VisitReduction

def palette : Palette := ⟨20, by decide, fun i => i == 2 || i == 4 || i == 5 || i == 9⟩

def translate (z : Cell) : Cell :=
  let x:=z.1
  let y:=z.2
  if x ≤ y ∧ -x ≤ y then
    if x ≤ 0 then (x,y-1)
    else if 208*y ≤ 256*x then (x-78,y-78)
    else if 188*y ≤ 256*x then (x-1326,y-1794)
    else if 160*y ≤ 256*x then (x-52,y-78)
    else (x-78,y-78)
  else if y ≤ x ∧ -y ≤ x then
    if y < 0 then (x-78,y+78)
    else (x-78,y-78)
  else if x ≤ -y ∧ -x ≤ -y then
    if x < 0 then (x,y+1) else (x-78,y+78)
  else (x+1,y)

set_option maxHeartbeats 1000000 in
theorem smaller (z : Cell) (large : 3950 < radius z) :
    Smaller (translate z) z := by
  rcases z with ⟨x,y⟩
  simp only [translate,Smaller,radius,total] at *
  repeat' split
  all_goals dsimp only; omega

def tick (n : Nat) := 608405+297788*n+68484*n*n

theorem next (n : Nat) :
    tick (n+1) = tick n + (366272+136968*n) := by
  unfold tick
  grind

/-- Through block 99 (inclusive) for the bounded square. -/
structure Schedule where
  p : Path
  r : Reads
  start : p 0 = ⟨(0,0),(0,-1)⟩
  follows : Follows p r palette
  marks : ∀ n, (p (tick n)).loc.1 = 191 + n*78
  finite : ∀ z, radius z ≤ 3950 → ∀ t, t < tick 100 → (p t).loc = z →
      r t = (history p r z t).length % palette.size
  full : ∀ z, radius z ≤ 3950 → ClosedAt p z (tick 100)
  slide : ∀ z, 3950 < radius z → ∃ i j, ClosedAt p z i ∧
      history p r z i = history p r (translate z) j

theorem compare (s : Schedule) (n : Nat) :
    run palette.rule (onBlank s.p) n = predicted s.p s.r palette n := by
  apply from_complete_ledgers _ s.follows s.finite s.full
  intro z h
  obtain ⟨i,j,c,e⟩:=s.slide z h
  exact ⟨translate z,i,j,smaller z h,c,e⟩

def startGrid : State Nat := ⟨⟨(0,0),(0,-1)⟩,fun _=>0⟩
theorem blank (s : Schedule) : onBlank s.p = startGrid := by
  unfold onBlank
  rw [s.start]
  rfl

theorem marked (s : Schedule) (n : Nat) :
    (run palette.rule startGrid (tick n)).head.loc.1 = 191 + n*78 := by
  rw [←blank s,compare s]
  exact s.marks n

theorem excluded (s : Schedule) (p N : Nat) (hp : 0 < p) (drift : Cell) :
    ¬ ∀ t, N ≤ t → (run palette.rule startGrid (t+p)).head.loc =
      add (run palette.rule startGrid t).head.loc drift := by
  obtain _|p:=p
  · omega
  intro h
  apply no_period (x:=fun t=>(run palette.rule startGrid t).head.loc.1)
    (b:=191) (R:=78) (F:=366272) (J:=136968)
    (by decide) (by decide) (by decide) next (marked s) p N drift.1
  exact fun t ht => congrArg Prod.fst (h t ht)

#print axioms smaller
#print axioms compare
#print axioms excluded
end Control

