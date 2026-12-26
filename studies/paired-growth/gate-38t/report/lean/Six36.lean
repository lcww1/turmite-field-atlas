import Finite36
namespace Six36
open Survival Contacts36
/- Six ports 0=C, 1=lower on C, 2=upper on C, 3=W, 4=lower on W,
   5=upper on W. The colour of a non-port is the next port in its
   separated piece. On ports the colour is the port itself. -/
variable {X I : Type} {g : X → X} {a : I → X} {r : I → I}

theorem labelled (c : Cyclic g) (l : X → I) (mark : ∀ i, l (a i)=i)
    (send : ∀ i, l (g (a i))=r i)
    (keep : ∀ x, (∀ j, a j≠x) → l (g x)=l x) (i j : I) :
    Reaches g (a i) (a j) ↔ Reaches r i j := by
  refine compress (fun s t e => by rw [← mark s,e,mark]) ?_
  intro k
  obtain ⟨xs,w⟩ := c (a k)
  have aux : ∀ {x ys y}, Path g x ys y → (∃ u, a u=y) →
      ∃ t, Path g x t (a (l x)) ∧ ∀ h, a h ∉ t := by
    intro x ys y p
    induction p with
    | nil =>
      rintro ⟨u,rfl⟩
      rw [mark]
      exact ⟨[],.nil _,by simp⟩
    | @step x y ps _ ih =>
      intro stop
      by_cases m : ∃ v, a v=x
      · obtain ⟨_,rfl⟩ := m
        rw [mark];exact ⟨[],.nil _,by simp⟩
      have away : ∀ h, a h≠x := fun h e => m ⟨h,e⟩
      obtain ⟨l0,p0,n⟩ := ih stop
      rw [keep x away] at p0
      exact ⟨_,.step p0,fun h e => (List.mem_cons.mp e).elim (away h) (n h)⟩
  rw [← send k]
  exact aux w ⟨k,rfl⟩

abbrev Port := Fin 6
def nxt (x : Port) : Port :=
  match x with
  | 0 => 1 | 1 => 2 | 2 => 0 | 3 => 4 | 4 => 5 | 5 => 3
def flip (s t x : Port) := if x=s then t else if x=t then s else x
def src (u d : Bool) (x : Port) : Port :=
  let y := if u then flip 2 5 x else x
  if d then flip 1 4 y else y
def wiring (p : Port → Port) (u d : Bool) (x : Port) := nxt (p (src u d x))
def orbit (f : Port → Port) (x : Port) : Nat → List Port
  | 0 => []
  | n+1 => x :: orbit f (f x) n
def result (f : Port → Port) : Bool := (orbit f 0 6).contains 3
def closed (f : Port → Port) : Bool :=
  (orbit f 0 6).all (fun i => (orbit f 0 6).contains (f i))

theorem member {f : Port → Port} {x y : Port} {n : Nat}
    (k : y ∈ orbit f x n) : Reaches f x y := by
  induction n generalizing x with
  | zero => contradiction
  | succ n ih =>
    rcases List.mem_cons.mp k with rfl|h
    · exact here _ _
    · obtain ⟨_,p⟩ := ih h;exact ⟨_,.step p⟩

theorem decode {f : Port → Port} (ok : closed f) :
    Reaches f 0 3 ↔ result f=true := by
  have staysIn : ∀ i, i ∈ orbit f 0 6 → f i ∈ orbit f 0 6 := by
    intro i e
    exact List.contains_iff_mem.mp (List.all_eq_true.mp ok i e)
  exact ⟨fun h => List.contains_iff_mem.mpr (stays staysIn h (List.mem_cons_self ..)),
         fun h => member (List.contains_iff_mem.mp h)⟩

theorem intact (u d : Bool) :
    Reaches (wiring id u d) 0 3 ↔ u≠d := by
  have ok : closed (wiring id u d) := by cases u <;> cases d <;> decide +kernel
  rw [decode ok]
  cases u <;> cases d <;> decide +kernel

def fails (p : Port → Port) (b : Bool × Bool) :=
  let f := wiring p b.1 b.2
  closed f && (result f == (b.1 == b.2))

set_option maxRecDepth 4096 in
set_option maxHeartbeats 4000000 in
theorem damaged (x y : Port) (ne : x≠y) :
    ∃ u d, ¬ (Reaches (wiring (flip x y) u d) 0 3 ↔ u≠d) := by
  have t : ((List.finRange 6).all fun a => (List.finRange 6).all fun b =>
      a==b || [(false,false),(false,true),(true,false),(true,true)].any (fails (flip a b))) = true :=
    by decide +kernel
  have s := List.all_eq_true.mp (List.all_eq_true.mp t x (by simp)) y (by simp)
  simp only [Bool.or_eq_true,beq_iff_eq] at s
  obtain ⟨⟨u,d⟩,_,e⟩ := List.any_eq_true.mp (s.resolve_left ne)
  simp only [fails,Bool.and_eq_true,beq_iff_eq] at e
  exact ⟨u,d,by rw [decode e.1,e.2];cases u <;> cases d <;> decide⟩

theorem forced {v : Port → X} (u d : Bool) (c : Cyclic g) (l : X → Port)
    (mark : ∀ i, l (v i)=i) (send : ∀ i, l (g (v i))=wiring id u d i)
    (hold : ∀ x, (∀ j, v j≠x) → l (g x)=l x) :
    Reaches g (v 0) (v 3) ↔ u≠d :=
  (labelled c l mark send hold _ _).trans (intact u d)

#print axioms forced
#print axioms damaged
end Six36
