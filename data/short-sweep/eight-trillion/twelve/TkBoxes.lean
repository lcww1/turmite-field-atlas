import TkLaps
/-!
Bounding rectangles count all heads from time zero, terminal included.
An interval with every departure in the current rectangle may enlarge
it only at its endpoint.
-/
namespace Blank12
open StripGeometry StripMotion

structure Box where
  west : Int
  east : Int
  south : Int
  north : Int
deriving DecidableEq

def Box.has (b : Box) (z : Cell) :=
  b.west≤z.1 ∧ z.1≤b.east ∧ b.south≤z.2 ∧ z.2≤b.north

instance (b : Box) (z) : Decidable (b.has z) := by unfold Box.has;infer_instance

def Box.grow (b : Box) (j : Nat) : Box :=
  ⟨b.west-2*j,b.east+2*j,b.south-2*j,b.north+2*j⟩

def Box.includeOne (b : Box) (z : Cell) : Box :=
  ⟨min b.west z.1,max b.east z.1,min b.south z.2,max b.north z.2⟩

def position (t : Nat) := (actual t).head.loc

structure Exact (t : Nat) (b : Box) : Prop where
  covers : ∀ i,i≤t→b.has (position i)
  west : ∃ i,i≤t ∧ (position i).1=b.west
  east : ∃ i,i≤t ∧ (position i).1=b.east
  south : ∃ i,i≤t ∧ (position i).2=b.south
  north : ∃ i,i≤t ∧ (position i).2=b.north

theorem position_physical (t : Nat) : position t=(physical t).head.loc := by
  simp [heads,position]

namespace Exact
variable {t n u : Nat} {b : Box}

theorem along (e : Exact t b) (pass : Within (raw rule.cyclic) b.has (actual t) n)
    (lo : t≤u) (hi : u<t+n) : Exact u b := by
  obtain ⟨i,il,iw⟩:=e.west
  obtain ⟨j,jl,je⟩:=e.east
  obtain ⟨k,kl,ks⟩:=e.south
  obtain ⟨l,ll,ln⟩:=e.north
  refine ⟨?_,⟨i,by omega,iw⟩,⟨j,by omega,je⟩,⟨k,by omega,ks⟩,⟨l,by omega,ln⟩⟩
  intro q h
  by_cases y:q≤t
  · exact e.covers q y
  · have ok:=pass (q-t) (by omega)
    rw [←actual_add,Nat.add_sub_of_le (by omega)] at ok
    exact ok

theorem through (e : Exact t b) (pass : Within (raw rule.cyclic) b.has (actual t) n) :
    Exact (t+n) (b.includeOne (position (t+n))) := by
  constructor
  · intro i le
    by_cases h:i=t+n
    · subst i
      simp only [Box.includeOne,Box.has]
      omega
    · have covered : b.has (position i) := by
        by_cases q:i≤t
        · exact e.covers _ q
        · exact (e.along pass (u:=i) (by omega) (by omega)).covers i (Nat.le_refl _)
      unfold Box.has at covered
      simp only [Box.includeOne,Box.has]
      omega
  · obtain ⟨i,p,h⟩:=e.west
    simp only [Box.includeOne]
    by_cases b.west≤(position (t+n)).1
    · exact ⟨i,by omega,by omega⟩
    · exact ⟨t+n,by omega,by omega⟩
  · obtain ⟨i,p,h⟩:=e.east
    simp only [Box.includeOne]
    by_cases b.east≥(position (t+n)).1
    · exact ⟨i,by omega,by omega⟩
    · exact ⟨t+n,by omega,by omega⟩
  · obtain ⟨i,p,h⟩:=e.south
    simp only [Box.includeOne]
    by_cases b.south≤(position (t+n)).2
    · exact ⟨i,by omega,by omega⟩
    · exact ⟨t+n,by omega,by omega⟩
  · obtain ⟨i,p,h⟩:=e.north
    simp only [Box.includeOne]
    by_cases b.north≥(position (t+n)).2
    · exact ⟨i,by omega,by omega⟩
    · exact ⟨t+n,by omega,by omega⟩

theorem unique (e : Exact t b) {c : Box} (q : Exact t c) : b=c := by
  have le {s u : Box} (h : Exact t s) (g : Exact t u) :
      u.west≤s.west ∧ s.east≤u.east ∧ u.south≤s.south ∧ s.north≤u.north := by
    obtain ⟨i,il,iw⟩:=h.west
    obtain ⟨j,jl,je⟩:=h.east
    obtain ⟨k,kl,ks⟩:=h.south
    obtain ⟨l,ll,ln⟩:=h.north
    rw [←iw,←je,←ks,←ln]
    exact ⟨(g.covers i il).1,(g.covers j jl).2.1,(g.covers k kl).2.2.1,
      (g.covers l ll).2.2.2⟩
  have g:=le e q
  have h:=le q e
  cases b
  cases c
  simp only [Box.mk.injEq] at *
  omega
end Exact

def box0 : Box := ⟨-45,44,-44,44⟩
def box1 : Box := ⟨-45,45,-44,44⟩
def box2 : Box := ⟨-45,45,-45,44⟩
def box3 : Box := ⟨-46,45,-45,44⟩
def box4 : Box := ⟨-46,45,-45,45⟩
def box5 : Box := ⟨-46,46,-45,45⟩
def box6 : Box := ⟨-46,46,-46,45⟩
def box7 : Box := ⟨-47,46,-46,45⟩
def box8 : Box := ⟨-47,46,-46,46⟩

theorem box0Clear :
    frame.cells.all (fun z=>decide (box0.has z) ||
      decide (digit Tables.edge.1 (frame.slot z)=0))=true := by
  set_option maxRecDepth 100000 in
  set_option maxHeartbeats 80000000 in
  decide +kernel

theorem initialBox (h : Input) : Exact arrival box0 := by
  have image:=endpoint h.e (by decide) (valid Checks.edgeSafe).1
  have film (z : Cell) (g : 0<decode Tables.edge.1 z) :
      ∃ i,i≤arrival ∧ position i=z := by
    rw [←image.2.2,seen] at g
    obtain ⟨i,lt,eq⟩:=g
    exact ⟨i,by omega,by rw [position_physical,eq]⟩
  obtain ⟨a,at0,aw⟩:=film (-45,-41) (by decide +kernel)
  obtain ⟨b,bt0,be⟩:=film (44,-43) (by decide +kernel)
  obtain ⟨c,ct0,cs⟩:=film (-44,-44) (by decide +kernel)
  have tip : position arrival=(-40,44) := by rw [position,h.base44.pose];rfl
  refine ⟨?_,⟨a,at0,by rw [aw];rfl⟩,⟨b,bt0,by rw [be];rfl⟩,
    ⟨c,ct0,by rw [cs];rfl⟩,⟨arrival,Nat.le_refl _,by rw [tip];rfl⟩⟩
  intro i lt
  by_cases e:i=arrival
  · rw [e,tip];decide
  have nz:0<(actual arrival).tape (position i) :=
    (seen _ _).mpr ⟨i,by omega,(position_physical i).symm⟩
  rw [image.2.2] at nz
  unfold decode at nz
  split at nz
  · rename_i ok
    have info:=List.all_eq_true.mp box0Clear _ (frame.covers ok)
    simp only [Bool.or_eq_true,decide_eq_true_eq] at info
    exact info.resolve_right (by omega)
  · omega

end Blank12
#print axioms Blank12.initialBox
