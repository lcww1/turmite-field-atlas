import Support
/-! Count distinct cells using first departures plus a possibly new terminal head. -/
namespace Cubic
open StripMotion StripGeometry

def newAt (a : State Nat) : Nat := if a.tape a.head.loc=0 then 1 else 0
def discoveries (v : Table) (a : State Nat) : Nat → Nat
  | 0 => 0
  | n+1 => newAt a+discoveries v (step (raw v) a) n

theorem discoveries_add (v : Table) (a : State Nat) (t j : Nat) :
    discoveries v a (t+j)=discoveries v a t+discoveries v (run (raw v) a t) j := by
  induction t generalizing a with
  | zero => simp [discoveries,run]
  | succ t ih => rw [Nat.succ_add,discoveries,discoveries,run,ih,Nat.add_assoc]

def departed (n t : Nat) := discoveries (turns n) blank t
def area (n t : Nat) := departed n t+newAt (actual n t)
def seen (n t : Nat) (z : Cell) := ∃ i,i≤t ∧ (actual n i).head.loc=z
def past (n t : Nat) (z : Cell) := ∃ i,i<t ∧ (actual n i).head.loc=z

theorem departed_succ (n t : Nat) :
    departed n (t+1)=departed n t+newAt (actual n t) := by
  unfold departed actual walk
  rw [discoveries_add,discoveries,discoveries,Nat.add_zero]

theorem actual_succ (n t : Nat) :
    actual n (t+1)=step (raw (turns n)) (actual n t) :=
  run_add (raw (turns n)) blank t 1

theorem used_step (n t : Nat) (z : Cell) :
    0<(actual n (t+1)).tape z ↔ z=(actual n t).head.loc ∨ 0<(actual n t).tape z := by
  rw [actual_succ]
  simp only [step,raw,write]
  split <;> simp_all

theorem positive_iff (n t : Nat) (z : Cell) : 0<(actual n t).tape z ↔ past n t z := by
  induction t with
  | zero => simp [actual,walk,run,blank,past]
  | succ t ih =>
    rw [used_step,ih]
    constructor
    · rintro (e|⟨i,b,c⟩)
      · exact ⟨t,by omega,e.symm⟩
      · exact ⟨i,by omega,c⟩
    · rintro ⟨i,e,k⟩
      by_cases i=t
      · subst i;exact Or.inl k.symm
      · exact Or.inr ⟨i,by omega,k⟩

theorem seen_iff (n t : Nat) (z : Cell) :
    seen n t z ↔ 0<(actual n t).tape z ∨ (actual n t).head.loc=z := by
  rw [positive_iff]
  constructor
  · rintro ⟨i,e,k⟩
    by_cases i=t
    · subst i;exact Or.inr k
    · exact Or.inl ⟨i,by omega,k⟩
  · rintro (⟨i,e,k⟩|k)
    · exact ⟨i,by omega,k⟩
    · exact ⟨t,Nat.le_refl _,k⟩

theorem departed_list (n t : Nat) :
    ∃ l : List Cell,l.Nodup ∧ l.length=departed n t ∧
      ∀ z,z∈l ↔ 0<(actual n t).tape z := by
  induction t with
  | zero => exact ⟨[],by simp,rfl,by simp [actual,walk,run,blank]⟩
  | succ t ih =>
    obtain ⟨l,h,size,e⟩:=ih
    rw [departed_succ]
    unfold newAt
    split
    · rename_i virgin
      refine ⟨(actual n t).head.loc::l,List.nodup_cons.mpr ⟨?_,h⟩,by simp [size],?_⟩
      · simp [e,virgin]
      · intro z
        rw [used_step,List.mem_cons,e]
    · rename_i nonzero
      refine ⟨l,h,by simp [size],?_⟩
      intro z
      rw [used_step,e]
      by_cases z=(actual n t).head.loc
      · subst z
        omega
      · simp_all

theorem position_list (n t : Nat) :
    ∃ l : List Cell,l.Nodup ∧ l.length=area n t ∧ ∀ z,z∈l ↔ seen n t z := by
  obtain ⟨l,h,size,e⟩:=departed_list n (t+1)
  refine ⟨l,h,size.trans (departed_succ n t),?_⟩
  intro z
  rw [e,seen_iff,used_step,or_comm,eq_comm (a:=z)]

theorem physical_area (n t : Nat) (h : 10≤n) :
    ∃ l : List Cell,l.Nodup ∧ l.length=area n t ∧
      ∀ z,z∈l ↔ ∃ i,i≤t ∧ (physical n h i).head.loc=z := by
  obtain ⟨l,u,d,m⟩:=position_list n t
  exact ⟨l,u,d,fun z=>by simp only [heads]; exact m z⟩

theorem cardinality {l r : List Cell} (u : l.Nodup) (v : r.Nodup)
    (m : ∀ z,z∈l ↔ z∈r) : l.length=r.length := by
  exact Nat.le_antisymm (u.length_le_of_subset fun {z}=> (m z).mp)
    (v.length_le_of_subset fun {z}=> (m z).mpr)

theorem history {n t c : Nat} (d : done n t c) : Reached (actual n t) := by
  obtain ⟨b,e,h⟩:=d
  unfold actual walk
  rw [e.path]; exact h

theorem old_count {n t c : Nat} (d : done n t c) : departed n t=402 := by
  obtain ⟨l,u,m,e⟩:=departed_list n t
  rw [←m,←size402]
  exact cardinality u unique (fun z=>by rw [e,(history d).used,listed])

theorem new_head {n t c : Nat} (d : done n t c) : area n t=403 := by
  simp [area,newAt,old_count d,(history d).head,(history d).outside_eq _ head_ext,clear]

theorem area_le {n s t : Nat} (st : s≤t) : area n s≤area n t := by
  obtain ⟨l,u,a,m⟩:=position_list n s
  obtain ⟨r,_,b,k⟩:=position_list n t
  rw [←a,←b]
  apply u.length_le_of_subset
  intro z g
  obtain ⟨i,q,h⟩:=(m z).mp g
  exact (k z).mpr ⟨i,Nat.le_trans q st,h⟩



theorem later_walk (n t j : Nat) :
    actual n (t+j)=walk n (actual n t) j := run_add _ _ _ _

theorem transfer_heads {n m t r c b : Nat} (hn : 10≤n) (hm : 10≤m)
    (p : done n t c) (q : done m r b) (i : Nat) :
    (actual n (t+i)).head=(actual m (r+i)).head := by
  rw [later_walk,later_walk]
  exact (future hn hm (history p) (history q) i).1

theorem transfer_support {n m t r c b : Nat} (hn : 10≤n) (hm : 10≤m)
    (p : done n t c) (q : done m r b) (i : Nat) (z : Cell) :
    seen n (t+i) z ↔ seen m (r+i) z := by
  rw [seen_iff,seen_iff,transfer_heads hn hm p q]
  apply or_congr _ Iff.rfl
  rw [later_walk,later_walk]
  by_cases ext : outside z
  · rw [(future hn hm (history p) (history q) i).2 z ext]
  · have u:=(history p).used z
    have v:=(history q).used z
    have old : Cubic.old z:=Or.inl ext
    have pre:=Nat.lt_of_lt_of_le (u.mpr old) (later (turns n) _ z i)
    have post:=Nat.lt_of_lt_of_le (v.mpr old) (later (turns m) _ z i)
    exact iff_of_true pre post

theorem transfer_area {n m t r c b : Nat} (hn : 10≤n) (hm : 10≤m)
    (p : done n t c) (q : done m r b) (i : Nat) :
    area n (t+i)=area m (r+i) := by
  obtain ⟨l,f,a,u⟩:=position_list n (t+i)
  obtain ⟨s,g,d,v⟩:=position_list m (r+i)
  rw [←a,←d]
  exact cardinality f g (fun z=>by rw [u,v,transfer_support hn hm p q])

end Cubic
#print axioms Cubic.physical_area
#print axioms Cubic.new_head
#print axioms Cubic.transfer_area
