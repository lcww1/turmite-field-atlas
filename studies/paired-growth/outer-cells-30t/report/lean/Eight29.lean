import Race29
/- Classify eight-step frozen circuits with no repeated pose in the
   source list. The finite check covers all four starting headings.
   Coordinates are relative to the starting cell. -/
namespace Eight29
open West Flow Paint Axis Survival Race29 Separation28

abbrev Event := Pose × Bool
def xy (e : Event) := (e.1.1,e.1.2.1)
def fly (p : Pose) : List Bool → Pose × List Event
 | [] => (p,[])
 | t::ts =>
   let a := fly (nextPose p (if t then 1 else 0)) ts
   (a.1,(p,t)::a.2)

def uniform (l : List Event) := l.all fun u =>
  l.all fun v => xy u != xy v || u.2 == v.2

def once (l : List Event) (u : Event) :=
  (l.filter (fun v => xy u == xy v)).length == 1

def outline (l : List Event) : Bool :=
  let outer := l.filter (once l)
  let joint := l.filter (fun u => !(once l u))
  (l.map xy).eraseDups.length == 7 && outer.length == 6 &&
  match joint with
  | [u,v] => xy u == xy v && (u.1.2.2 + 2)%4 == v.1.2.2 &&
      outer.all (fun w => w.2 != u.2)
  | _ => false

def valid (p : Pose) (w : List Bool) : Bool :=
  let (q,l) := fly p w
  q == p && (l.map Prod.fst).eraseDups.length == 8 && uniform l

def check8 (k : Nat) (w : List Bool) :=
  let p : Pose := (0,0,k)
  !(valid p w) || outline (fly p w).2

set_option maxRecDepth 10000 in
set_option maxHeartbeats 5000000 in
theorem finite : ∀ k∈[0,1,2,3], ∀ a b c d e f g h : Bool,
    check8 k [a,b,c,d,e,f,g,h] = true := by
  decide +kernel

theorem eight (k : Nat) (dir : k<4) (w : List Bool) (len : w.length=8)
    (ok : valid (0,0,k) w = true) : outline (fly (0,0,k) w).2 = true := by
  have h : k ∈ [0,1,2,3] := by simp;omega
  have rule := finite k h
  rcases w with _|⟨a,_|⟨b,_|⟨c,_|⟨d,_|⟨e,_|⟨f,_|⟨g,_|⟨u,t⟩⟩⟩⟩⟩⟩⟩⟩ <;> simp at len
  subst t
  simpa [check8,ok] using rule a b c d e f g u

/-- If the circuit contains both legal poses at a cell, neither heading
    at that cell can be used in the trip. This holds for any length. -/
theorem jointLocked {a b : Board} {p u v : Pose} {xs l : List Pose}
    (r : Reach a H) (tr : Trip a b H l)
    (path : Detached a p xs) (ok : legal p) (hu : u∈xs) (hv : v∈xs)
    (cell : same u v) (diff : u≠v) :
    (∀ w∈l, ¬same u w) ∧ val b u=val a u := by
  have avoid : ∀ x∈xs, x∉l := by
    intro x hx inL
    obtain ⟨_,⟨_,post⟩⟩ := subpath path.path hx
    exact absent r tr path (along r tr post inL)
  have x := legalOn path.path hu ok
  have y := legalOn path.path hv ok
  constructor
  · intro w seen sameSite
    obtain ⟨_,labels⟩ := atHome r
    have good := ((track labels tr).earlier _ seen).1
    have miss : u≠w := fun h => avoid _ hu (h.symm ▸ seen)
    exact avoid _ hv ((Paint.triple x y good cell sameSite diff miss).symm ▸ seen)
  · have count := PairBounds.counting r tr x y cell diff
    have bound : val a u < 10 := smallDigits r _ _
    simpa [PairBounds.visits,avoid _ hu,avoid _ hv,Nat.mod_eq_of_lt bound] using count

#print axioms eight
#print axioms jointLocked
end Eight29
