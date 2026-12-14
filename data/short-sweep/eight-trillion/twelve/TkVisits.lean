import TkCensus
import Metered
/-!
Departure counts agree with the multiplicities of physically visited
sites. The area is the number of distinct positions including the
terminal arrival.
-/
namespace Blank12
open StripMotion StripGeometry
open Cubic (newAt discoveries discoveries_add cardinality)

def departed (t : Nat) := discoveries rule.cyclic blank t
def area (t : Nat) := departed t+newAt (actual t)

theorem advance (t : Nat) : actual (t+1)=step (raw rule.cyclic) (actual t) :=
  run_add _ _ _ 1

theorem extra (t : Nat) : departed (t+1)=area t := by
  unfold area departed actual
  rw [discoveries_add,discoveries,discoveries,Nat.add_zero]

theorem onTape (t : Nat) (z : Cell) :
    (actual (t+1)).tape z=(actual t).tape z+if z=(actual t).head.loc then 1 else 0 := by
  rw [advance]
  simp only [step,raw,write]
  split <;> simp_all

def trail (t : Nat) := (List.range t).map (fun i=>(physical i).head.loc)

theorem previous (t : Nat) (z : Cell) : (actual t).tape z=(trail t).count z := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [onTape,ih]
    simp only [trail,List.range_succ,List.map_append,List.map_cons,List.map_nil,
      List.count_append,List.count_cons,List.count_nil,Nat.zero_add,beq_iff_eq,heads]
    simp [eq_comm]

theorem seen (t : Nat) (z : Cell) :
    0<(actual t).tape z ↔ ∃ i,i<t ∧ (physical i).head.loc=z := by
  rw [previous]
  have q : z∈trail t ↔ ∃ i,i<t ∧ (physical i).head.loc=z := by
    simp [trail,List.mem_map]
  rw [←q]
  by_cases h:z∈trail t
  · have count : (trail t).count z≠0:=fun e=>(List.count_eq_zero.mp e) h
    exact iff_of_true (by omega) h
  · simp [h,List.count_eq_zero.mpr h]

theorem support (t : Nat) : ∃ l : List Cell,l.Nodup ∧ l.length=departed t ∧
    ∀ z,z∈l ↔ 0<(actual t).tape z := by
  induction t with
  | zero => exact ⟨[],by simp,rfl,by simp [actual,blank,run]⟩
  | succ t ih =>
    obtain ⟨l,h,d,m⟩:=ih
    rw [extra]
    unfold area newAt
    split
    · rename_i virgin
      refine ⟨(actual t).head.loc::l,List.nodup_cons.mpr ⟨?_,h⟩,by simp [d],?_⟩
      · simp [m,virgin]
      · intro z
        rw [onTape,List.mem_cons,m]
        split <;> simp_all
    · rename_i notnew
      refine ⟨l,h,by simp [d],?_⟩
      intro z
      rw [onTape,m]
      split <;> simp_all
      omega

theorem distinct (t : Nat) :
    ∃ l : List Cell,l.Nodup ∧ l.length=area t ∧
      ∀ z,z∈l ↔ ∃ i,i≤t ∧ (physical i).head.loc=z := by
  obtain ⟨l,u,c,m⟩:=support (t+1)
  refine ⟨l,u,c.trans (extra t),?_⟩
  intro z
  rw [m,seen]
  simp only [Nat.lt_succ_iff]

theorem monotonic {t r : Nat} (le : t≤r) : area t≤area r := by
  obtain ⟨l,u,c,m⟩:=distinct t
  obtain ⟨p,_,d,y⟩:=distinct r
  rw [←c,←d]
  apply u.length_le_of_subset
  intro z hz
  obtain ⟨i,g,e⟩:=(m z).mp hz
  exact (y z).mpr ⟨i,Nat.le_trans g le,e⟩

theorem checked {t : Nat} {p : Code} (h : Image (actual t) p) :
    departed t=(slots p).length := by
  obtain ⟨l,u,c,m⟩:=support t
  rw [←c]
  exact cardinality u (unique p) (fun z=>by rw [m,slot_count h])

end Blank12
#print axioms Blank12.distinct
#print axioms Blank12.previous
