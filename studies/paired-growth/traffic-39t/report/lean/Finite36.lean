import Cycles32
import Gates36
import Itinerary36

/- Arbitrary finite edits do not need to be reachable from the blank
   board. Unchanged turns can also have different digits. -/
namespace Finite36
open West Flow Paint Survival Cycles32 Gates36
variable {a b : Board} {u v : Pose}

theorem hull {f : Pose → Pose} (h : Covered f) (l : List Pose) :
    ∃ s, l ⊆ s ∧ Closed f s := by
  induction l with
  | nil => exact ⟨[],by simp,by simp [Closed]⟩
  | cons p l ih =>
    obtain ⟨r,m,c⟩ := h p
    obtain ⟨s,d,e⟩ := ih
    refine ⟨r++s,List.cons_subset.mpr ⟨List.mem_append.mpr (.inl m),?_⟩,Cycles32.union c e⟩
    intro y hy
    exact List.mem_append.mpr (.inr (d hy))

theorem finiteEdit (h : Covered (G a)) (xs : List Pose)
    (agree : ∀ z, z ∉ xs → G b z=G a z) : Covered (G b) := by
  intro p
  obtain ⟨s,m,c⟩ := hull h (p::xs.map (G b))
  refine ⟨s,m List.mem_cons_self,?_⟩
  intro z hz
  by_cases ok : z ∈ xs
  · exact m (List.mem_cons.mpr (.inr (List.mem_map.mpr ⟨_,ok,rfl⟩)))
  · rw [agree z ok];exact c _ hz

theorem allCycles (xs : List Pose)
    (support : ∀ z, legal z → z ∉ xs → val b z = 0) : Cyclic (G b) := by
  refine cyclicOfCover (finiteEdit blank xs ?_)
  intro z h
  by_cases ok : legal z
  · simp only [onLegal _ ok,F,support _ ok h];rfl
  · simp [G,ok]

theorem exchange (lu : legal u) (lv : legal v) (atSite : same u v) (ne : u≠v)
    (flipAt : ¬(left (val b u) ↔ left (val a u)))
    (awayFrom : ∀ z, legal z → ¬same u z → (left (val b z) ↔ left (val a z))) :
    Swap (G a) (G b) u v := by
  have rev : same v u := ⟨atSite.1.symm,atSite.2.symm⟩
  constructor
  · rw [onLegal _ lu,onLegal _ lv]
    exact Paint.swap lu lv atSite ne (by rwa [atCell (b:=a) rev])
  · rw [onLegal _ lv,onLegal _ lu]
    exact Paint.swap lv lu rev ne.symm (by rwa [atCell (b:=b) rev])
  · intro z zu zv
    by_cases lz : legal z
    · rw [onLegal _ lz,onLegal _ lz]
      exact Paint.keep z (awayFrom z lz (fun h => zv (triple lu lz lv h atSite zu.symm ne)))
    · simp [G,lz]

#print axioms allCycles
#print axioms exchange
end Finite36
