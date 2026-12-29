import Bridge

namespace Launch
open Diagonal
set_option maxRecDepth 6000
set_option maxHeartbeats 4000000

def gap : List Cell := [(-3,0),(-2,0),(-2,-1),(-3,-1),(-3,-2),(-4,-2),(-4,-1),(-3,-1),(-3,0),(-2,0)]
def extra : List Cell := [(-3,-2),(-4,-2),(-4,-1)]
def connector (z : Cell) : Nat :=
  if z=(-3,0) then 3 else if z=(-2,0) ∨ z=(-2,-1) then 5 else
  if z=(-3,-1) then 1 else 0

theorem appendWalk {g f : Tape} {p q : Pose} {n : Nat}
    (h : walk g p n = (f,q)) (m : Nat) : walk g p (n+m) = walk f q m := by
  induction n generalizing g p with
  | zero =>
    simp [walk] at h
    simp [h.1,h.2]
  | succ n ih =>
    rw [Nat.succ_add,walk]
    exact ih h

theorem shortReturn {g : Tape} (v : valid g) (a : Initial g) (b : ∀ z ∈ extra, g z=0) :
    walk g beginAt 53 = (finish (finish g prep) gap,port) ∧
    Protected (finish (finish g prep) gap) := by
  obtain ⟨route,ok⟩ := prepare a
  have pos : ∀ z ∈ gap, z ∈ extra ∨ z ∈ prep := by decide +kernel
  have eq : ∀ z ∈ gap, ((if z ∈ extra then 0 else start z) + prep.count z)%7 = connector z := by decide +kernel
  have h : ∀ z ∈ gap, finish g prep z = connector z := by
    intro z hz
    rw [counted v,←eq z hz]
    by_cases i : z ∈ extra
    · simp only [i,ite_true,b z i]
    · simp only [i,ite_false,a z (List.mem_append_left _ ((pos z hz).resolve_left i))]
  have cert : check port connector leave gap = true := by decide +kernel
  have path := verify h cert
  rw [show gap.length=10 by rfl] at path
  refine ⟨(appendWalk route 10).trans path,?_⟩
  have sep : ∀ z ∈ entry, z ∉ gap := by decide +kernel
  intro z hz
  rw [untouched gap _ z (sep z hz),ok z hz]

theorem direct {g : Tape} (v : valid g) (a : Initial g) (b : ∀ z ∈ extra, g z=0) :
    ∃ f, walk g beginAt 92 = (f,input) ∧ Ready f ∧
      ∀ i, ∀ z ∈ edge, shift f i z = shift g i z := by
  obtain ⟨route,p⟩ := shortReturn v a b
  obtain ⟨endRoute,ready⟩ := enter p
  refine ⟨_,(appendWalk route 39).trans endRoute,ready,?_⟩
  intro i z hz
  have inside : ∀ w ∈ gap, w.1<0 ∧ w.2<5 := by decide +kernel
  have outside : ∀ w ∈ edge, w.1=0 ∨ w.2=5 := by decide +kernel
  have no : diag i z ∉ gap := by
    intro bad
    have c := inside _ bad
    have d := outside _ hz
    unfold diag at c
    omega
  rw [(separate _ i z hz).1]
  exact (untouched gap (finish g prep) (diag i z) no).trans (separate g i z hz).2

#print axioms direct
end Launch
