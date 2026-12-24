import FirstCentreCut
/- A family of frozen circuits disjoint from home. The footprint may be
   shared by different circuits. Membership always refers to an incoming pose.
   There is no upper bound on the time until a first change. -/
namespace Nested
open West Flow Paint Axis Passage
abbrev Region := Pose → Prop
variable {a b : Board} {U V A : Region} {p q : Pose} {i n : Nat}

structure Closed (a : Board) (U : Region) : Prop where
  home : ¬ U H
  valid : ∀ p, U p → legal p
  back : ∀ p, U p → ∃ q, U q ∧ F a q = p

def join (U V : Region) : Region := fun p => U p ∨ V p
theorem unite (g : Closed a U) (h : Closed a V) : Closed a (join U V) := by
  refine ⟨fun e => e.elim g.home h.home,fun z e => e.elim (g.valid z) (h.valid z),?_⟩
  intro z e
  rcases e with l|r
  · obtain ⟨w,k,t⟩ := g.back z l
    exact ⟨w,.inl k,t⟩
  · obtain ⟨w,k,t⟩ := h.back z r
    exact ⟨w,.inr k,t⟩

def holds (a : Board) (U : Region) (b : Board) :=
  ∀ q, U q → (left (val b q) ↔ left (val a q))
def site (U : Region) (p : Pose) := ∃ q, U q ∧ same q p
def instant (d : Nat) := d=0 ∨ d=4
def atMove (a : Board) (n : Nat) := walk (a,H) n
def still (a : Board) (U : Region) (n : Nat) :=
  ∀ j≤n, holds a U (atMove a j).1
def first (a : Board) (U : Region) (n : Nat) :=
  still a U n ∧ ¬holds a U (atMove a (n+1)).1

theorem real (r : Reach a H) (n : Nat) : Reach (atMove a n).1 (atMove a n).2 := by
  induction n with
  | zero => exact r
  | succ n ih => exact .step ih

theorem outside (r : Reach a H) (g : Closed a U) (s : still a U n) :
    ¬U (atMove a n).2 := by
  induction n with
  | zero => exact g.home
  | succ n ih =>
    intro enter
    obtain ⟨q,mem,eq⟩ := g.back _ enter
    have sameStep : F (atMove a n).1 q = F (atMove a n).1 (atMove a n).2 :=
      (keep q (s n (by omega) q mem)).trans eq
    have e := inject _ (g.valid _ mem) (colours (real r n)).1 sameStep
    exact ih (fun j h => s j (by omega)) (e ▸ mem)

-- The search can allow both turns, or supply a tighter closure.
structure Upper (U A : Region) : Prop where
  home : A H
  step : ∀ p, A p → 0≤p.2.1 → ∀ d, 0≤(nextPose p d).2.1 →
    ¬U (nextPose p d) → A (nextPose p d)

theorem upper (r : Reach a H) (g : Closed a U) (h : Upper U A)
    (s : still a U n) (up : 0 ≤ (atMove a n).2.2.1) : A (atMove a n).2 := by
  induction n with
  | zero => exact h.home
  | succ n ih =>
    by_cases e : 0 ≤ (atMove a n).2.2.1
    · exact h.step _ (ih (fun j w => s j (by omega)) e) e _ up (outside r g s)
    · have ret := onlyHome (real r n) (by omega) up
      change A (F (atMove a n).1 (atMove a n).2)
      rw [ret]
      exact h.home

theorem breaks (r : Reach b p) (intact : holds a U b) :
    ¬holds a U (update b p) ↔ site U p ∧ instant (val b p) := by
  have bound : val b p<10 := smallDigits r _ _
  constructor
  · intro fail
    apply Classical.byContradiction
    intro no
    apply fail
    intro z u
    have h := intact z u
    by_cases e : same z p
    · have d : ¬instant (val b p) := fun v => no ⟨⟨z,u,e⟩,v⟩
      rw [atCell e] at h ⊢
      rw [change]
      unfold instant at d
      unfold left at *
      omega
    · rw [away b e]
      exact h
  · rintro ⟨⟨z,u,e⟩,d⟩ next
    have old := intact z u
    have now := next z u
    rw [atCell e] at old now
    rw [change] at now
    unfold instant at d
    unfold left at *
    omega

theorem port (r : Reach a H) (g : Closed a U) (f : first a U n) :
    ¬U (atMove a n).2 ∧ site U (atMove a n).2 ∧
    instant (val (atMove a n).1 (atMove a n).2) :=
  ⟨outside r g f.1,(breaks (real r n) (f.1 n (Nat.le_refl _))).mp f.2⟩

-- If the footprint is reflected then the first change must be above the axis.
def paired (U : Region) := ∀ q, U q → ∃ v, U v ∧ v.1=q.1 ∧ v.2.1= -1-q.2.1
theorem above (r : Reach a H) (mirror : paired U) (f : first a U n) :
    0 ≤ (atMove a n).2.2.1 := by
  obtain ⟨m,b,l,pos,eq,tr⟩ := FirstCentreCut.restart a n
  have h : Reach b H := by
    have e := real r m
    unfold atMove at e
    rw [pos] at e
    exact e
  by_cases low : (atMove a n).2.2.1 < 0
  · obtain ⟨i,le,d⟩ := Earlier.reflectedWrite h tr low
    have prev := f.1 (m+i) (by omega)
    unfold atMove at prev
    rw [FirstCentreCut.shift,pos] at prev
    exfalso
    apply f.2
    intro q member
    change left (val (update (atMove a n).1 (atMove a n).2) q) ↔ _
    by_cases hit : same q (atMove a n).2
    · obtain ⟨v,vm,x,y⟩ := mirror q member
      have ok := prev v vm
      have sym := atHomeSymmetric r
      unfold val at ok ⊢
      rw [x,y,hit.1,hit.2] at ok
      unfold atMove at ok
      rw [d,sym] at ok
      rw [hit.1,hit.2]
      exact ok
    · rw [away _ hit]
      exact f.1 n (Nat.le_refl _) q member
  · omega

def candidate (U A : Region) (p : Pose) :=
  legal p ∧ 0≤p.2.1 ∧ A p ∧ ¬U p ∧ site U p

theorem candidateAt (r : Reach a H) (g : Closed a U) (m : paired U)
    (h : Upper U A) (f : first a U n) : candidate U A (atMove a n).2 := by
  have up := above r m f
  obtain ⟨out,mem,_⟩ := port r g f
  exact ⟨(colours (real r n)).1,up,upper r g h f.1 up,out,mem⟩

-- A support can protect an initially live pose even if its projected
-- companion circuit is destroyed much earlier than the original one.
theorem support (r : Reach a H) (g : Closed a V) (hv : V p)
    (hit : (atMove a n).2=p) :
    ∃ j<n, first a V j := by
  have failure : ∃ j≤n, ¬holds a V (atMove a j).1 := by
    apply Classical.byContradiction
    intro bad
    have all : still a V n := fun j le => Classical.byContradiction fun e => bad ⟨j,le,e⟩
    exact outside r g all (hit.symm ▸ hv)
  clear hit
  induction n with
  | zero =>
    obtain ⟨i,le,k⟩ := failure
    have : i=0 := by omega
    subst i
    exact False.elim (k (fun _ _ => Iff.rfl))
  | succ n ih =>
    by_cases prev : still a V n
    · obtain ⟨i,le,k⟩ := failure
      have : i=n+1 := by
        by_cases low : i≤n
        · exact False.elim (k (prev i low))
        · omega
      subst i
      exact ⟨n,by omega,prev,k⟩
    · have ex : ∃ j≤n, ¬holds a V (atMove a j).1 := by
        apply Classical.byContradiction
        intro w
        exact prev (fun j le => Classical.byContradiction fun k => w ⟨j,le,k⟩)
      obtain ⟨j,l,c⟩ := ih ex
      exact ⟨j,by omega,c⟩

theorem different (r : Reach a H) (g : Closed a U)
    (s : still a U n) (legalP : legal p) (out : ¬U p) (mem : site U p)
    (diff : val (atMove a n).1 p ≠ val a p) : ∃ i<n, (atMove a i).2=p := by
  induction n with
  | zero => exact False.elim (diff rfl)
  | succ n ih =>
    have prev : still a U n := fun i le => s i (by omega)
    by_cases x : same p (atMove a n).2
    · obtain ⟨q,member,y⟩ := mem
      have u : same q (atMove a n).2 := ⟨y.1.trans x.1,y.2.trans x.2⟩
      have ne : q≠p := fun e => out (e ▸ member)
      have ne2 : q≠(atMove a n).2 := fun e => outside r g prev (e ▸ member)
      exact ⟨n,by omega,(triple (g.valid q member) legalP (colours (real r n)).1 y u ne ne2).symm⟩
    · change val (update (atMove a n).1 (atMove a n).2) p ≠ val a p at diff
      rw [away _ x] at diff
      obtain ⟨i,lt,k⟩ := ih prev diff
      exact ⟨i,by omega,k⟩

theorem inPrefix {c : Board} {l : List Pose} (tr : Trip b c p l)
    (j : Nat) (lt : j<l.length) : (walk (b,H) j).2 ∈ l := by
  induction tr with
  | beginTrip => simp at lt
  | @next d v k tr _ ih =>
    rw [List.length_cons] at lt
    by_cases eq : j=k.length
    · rw [eq,Earlier.physical tr]
      exact List.mem_cons_self ..
    · exact List.mem_cons_of_mem _ (ih (by omega))

-- The first switching write at any accessible port has to be preceded
-- by a write to the very same heading on a different trip.
theorem twoTrips (r : Reach a H) (g : Closed a U) (mir : paired U)
    (h : Upper U A) (away : ¬site U H)
    (noneReady : ∀ p, candidate U A p → ¬instant (val a p))
    (f : first a U n) :
    ∃ i m, i<m ∧ m<n ∧ (atMove a i).2=(atMove a n).2 ∧ (atMove a m).2=H := by
  obtain ⟨m,b,l,pos,eq,tr⟩ := FirstCentreCut.restart a n
  have reach : Reach b H := by
    have v := real r m
    unfold atMove at v
    rw [pos] at v
    exact v
  have c := candidateAt r g mir h f
  obtain ⟨out,mem,d⟩ := port r g f
  have ne : (atMove a n).2≠H := fun e => away (e ▸ mem)
  have diff : val (atMove a n).1 (atMove a n).2 ≠ val a (atMove a n).2 :=
    fun e => noneReady _ c (e ▸ d)
  obtain ⟨i,lt,old⟩ := different r g f.1 c.1 out mem diff
  have before : i<m := by
    by_cases prior : i<m
    · exact prior
    have atOld := inPrefix tr (i-m) (by omega)
    rw [←pos,←FirstCentreCut.shift,show m+(i-m)=i by omega] at atOld
    obtain ⟨_,link⟩ := atHome reach
    have fresh := (track link tr).fresh.resolve_right ne
    unfold atMove at old
    exact False.elim (fresh (old ▸ atOld))
  have atHomeM : (atMove a m).2=H := by unfold atMove;rw [pos]
  exact ⟨i,m,before,by have : m≠n := fun e => ne (e ▸ atHomeM);omega,old,atHomeM⟩
#print axioms unite
#print axioms candidateAt
#print axioms support
#print axioms twoTrips
end Nested
