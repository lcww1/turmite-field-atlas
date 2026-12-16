import Transfer

/-!
The prepared area counts head positions only. A painted cell at time
zero is not automatically a visit. Deleting a finite prefix can remove
at most its number of positions, even if the path later visits them again.
-/
namespace StripMotion.Triangle.Prepared
open StripGeometry

def Cover (s : State Nat) (v : Word) (t : Nat) (z : Cell) :=
  ∃ i,i≤t ∧ journey s v i=z

theorem counts (s : State Nat) (v : Word) (t : Nat) :
    ∃ n, HasSize (Cover s v t) n := by
  classical
  induction t with
  | zero =>
    refine ⟨1,[journey s v 0],by simp,rfl,?_⟩
    intro z
    simp [Cover,eq_comm]
  | succ t ih =>
    obtain ⟨k,l,nd,length,eq⟩:=ih
    have e (z : Cell) :
        Cover s v (t+1) z ↔ z=journey s v (t+1) ∨ z∈l := by
      rw [eq]
      constructor
      · rintro ⟨i,le,rfl⟩
        by_cases last : i=t+1
        · left;rw [last]
        · exact Or.inr ⟨i,by omega,rfl⟩
      · rintro (rfl|⟨i,lt,rfl⟩)
        · exact ⟨_,Nat.le_refl _,rfl⟩
        · exact ⟨i,by omega,rfl⟩
    by_cases old : journey s v (t+1)∈l
    · refine ⟨k,l,nd,length,?_⟩
      intro z
      rw [e]
      constructor
      · exact Or.inr
      · rintro (rfl|h)
        · exact old
        · exact h
    · refine ⟨k+1,journey s v (t+1)::l,List.nodup_cons.mpr ⟨old,nd⟩,by simp [length],?_⟩
      intro z
      rw [e,List.mem_cons]

variable {s t : State Nat} {v : Word}

theorem compare (sh : shadow s v) {j area : Nat} (sz : HasSize (Cover s v j) area) :
    let old:=Area literal (clock 0+j)
    area ≤ old ∧ old ≤ area + clock 0 := by
  obtain ⟨a,nd,al,am⟩:=sz
  obtain ⟨b,nb,bl,bm⟩:=area_cardinality literal (clock 0+j)
  constructor
  · have sub : a ⊆ b.map image := by
      intro z hz
      obtain ⟨i,le,rfl⟩:=(am z).mp hz
      exact List.mem_map.mpr ⟨_,(bm _).mpr ⟨clock 0+i,by omega,rfl⟩,(sh i).symm⟩
    have e:=nd.length_le_of_subset sub
    rw [List.length_map,al,bl] at e
    exact e
  · have sub : b ⊆ a.map back ++ (List.range (clock 0)).map (pathOf literal) := by
      intro z hz
      obtain ⟨i,le,rfl⟩:=(bm z).mp hz
      apply List.mem_append.mpr
      by_cases early : i<clock 0
      · exact Or.inr (List.mem_map.mpr ⟨i,List.mem_range.mpr early,rfl⟩)
      left
      refine List.mem_map.mpr ⟨journey s v (i-clock 0),
        (am _).mpr ⟨_,by omega,rfl⟩,?_⟩
      rw [sh,Nat.add_sub_of_le (by omega),undo]
    have e:=nb.length_le_of_subset sub
    rw [List.length_append,List.length_map,List.length_map,List.length_range,al,bl] at e
    exact e

def Rate (s : State Nat) (v : Word) : Prop :=
  ∀ m : Nat, ∃ T : Nat, 0<T ∧ ∀ j a, T≤j → HasSize (Cover s v j) a →
    m*(20*a-3*j)≤j ∧ m*(3*j-20*a)≤j

theorem rate (ev : Evidence s t) (sh : shadow s v) : Rate s v := by
  intro m
  let d:=4000*m+1
  refine ⟨clock d-clock 0,?_,?_⟩
  · unfold clock d;omega
  intro j a after sz
  obtain ⟨k,lo,hi⟩:=clock_index (Nat.le_add_right (clock 0) j)
  have large : d≤k := by
    by_cases h : d≤k
    · exact h
    have := monotone (show k+1≤d by omega)
    omega
  have b:=error ev.toCertificate lo hi
  have v:=compare sh sz
  dsimp only at v
  have bound : m*(4000*(2600+k))≤j := by
    rw [←Nat.mul_assoc,Nat.mul_comm m 4000]
    apply Nat.le_trans (Nat.mul_le_mul_right (2600+k) (show 4000*m≤k by unfold d at large;omega))
    rw [Nat.mul_add,Nat.mul_comm k 2600]
    unfold clock at lo
    omega
  have t0 : clock 0=500195 := by decide
  constructor
  · apply Nat.le_trans _ bound
    apply Nat.mul_le_mul_left
    omega
  · apply Nat.le_trans _ bound
    apply Nat.mul_le_mul_left
    omega

theorem firstTouch (ev : Evidence s t) (changed : s.tape (142,-61)≠t.tape (142,-61)) :
    ∃ i,i<19344 ∧ pathOf literal (clock 0+i)=(142,-61) := by
  classical
  by_cases yes : ∃ i,i<19344 ∧ pathOf literal (clock 0+i)=(142,-61)
  · exact yes
  have away : Within w (fun z=>z≠(142,-61)) s 19344 := by
    intro i hi eq
    apply yes
    refine ⟨i,hi,?_⟩
    rw [←physical,run_add,ev.approach,eq]
  have g:=away.unchanged (z:=(142,-61)) (fun f=>f rfl)
  have active : usable (142,-61) := by decide
  have lands : Lands std 0 (142,-61) (142,-61) :=
    (Lands.inner (z:=(142,-61)) (n:=0) (c:=std) (by decide)).change (by decide) rfl
  have start:=Triangle.initial ev.toCertificate
  rw [ev.approach] at start
  have eq:=(ev.through 0 s start).1.2.1 _ active _ lands
  dsimp only at eq
  rw [Nat.mul_zero,Nat.add_zero] at eq
  exact False.elim (changed (g.symm.trans eq))
end StripMotion.Triangle.Prepared
