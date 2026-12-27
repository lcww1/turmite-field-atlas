import PairBounds
/- Only the home cell and its immediate eastern neighbour are tracked.
   Count actual visits, with the two incoming directions distinguished. -/
namespace PairBounds
open West Flow Paint Axis
variable {a b : Board} {p q z : Pose} {l : List Pose}
def S : Pose := (0,0,2)
def E : Pose := (1,0,1)
def W : Pose := (1,0,3)
def visits (l : List Pose) (p q : Pose) := (if p∈l then 1 else 0 : Nat) + (if q∈l then 1 else 0 : Nat)

theorem counting (r : Reach a H) (tr : Trip a b z l)
    (v : legal p) (w : legal q) (eq : same p q) (ne : p≠q) :
    val b p = (val a p + visits l p q)%10 := by
  induction tr with
  | beginTrip =>
    have d : val a p<10 := smallDigits r _ _
    simp [visits,Nat.mod_eq_of_lt d]
  | @next b u l prev ok ih =>
    have fresh := (List.nodup_cons.mp (simpleTrip r (.next prev ok))).1
    have good := (colours (Earlier.realAt r prev)).1
    by_cases seen : same p u
    · rw [atCell seen, change, ← atCell (b:=b) seen, ih]
      have add : visits (u::l) p q = visits l p q + 1 := by
        by_cases e : p=u
        · subst u
          simp [visits,ne.symm,fresh];omega
        have e' := triple v w good eq seen ne e
        subst u
        simp [visits,ne,fresh]
      rw [add];omega
    · have a1 : p≠u := fun h => seen (h ▸ (show same p p from ⟨rfl,rfl⟩))
      have a2 : q≠u := fun h => seen (h ▸ eq)
      rw [away b seen,ih]
      simp [visits,a1,a2]

theorem doubled (r : Reach a H) (tr : Trip a b z l) (s : same p q)
    (ne : p≠q) (two : visits l p q = 2) : val a p%2=1 := by
  obtain ⟨i,u⟩ := atHome r
  have g := track u tr
  have both : p∈l ∧ q∈l := by unfold visits at two;split at two <;> split at two <;> simp_all
  obtain ⟨v,x⟩ := g.earlier p both.1
  obtain ⟨w,y⟩ := g.earlier q both.2
  exact (u.2.1 p q v w s ne).mp (x.trans y.symm)

theorem began (tr : Trip a b z l) (nonempty : l≠[]) : H∈l := by
  induction tr with
  | beginTrip => contradiction
  | @next b p l tr _ ih =>
    by_cases h : l=[]
    · rw [← (show p=H from by cases tr <;> simp_all)]
      exact List.mem_cons_self
    exact List.mem_cons_of_mem _ (ih h)

theorem successor (r : Reach a H) (tr : Trip a b z l) (m : p∈l) :
    F a p=z ∨ F a p∈l := by
  induction tr with
  | beginTrip => simp at m
  | @next b u l tr more ih =>
    rcases List.mem_cons.mp m with e|inside
    · subst u;exact Or.inl (frozenStep r tr more).symm
    · exact Or.inr (List.mem_cons.mpr (ih inside))

theorem choices (r : Reach a H) (tr : Trip a b H l) (nonempty : l≠[]) :
    permits (val a H) (val a E) (visits l H S) (visits l E W) := by
  have hh := began tr nonempty
  refine ⟨by simp [visits,hh],doubled r tr (by exact ⟨rfl,rfl⟩) (by decide),
    doubled r tr (by exact ⟨rfl,rfl⟩) (by decide),?_,?_⟩
  · intro turn
    have back : E∈l → S∈l := by
      intro ee
      obtain ⟨i,t⟩ := atHome r
      have g := track t tr
      obtain ⟨u,mem,eq⟩ := g.previous E (List.mem_cons_of_mem _ ee) (by decide)
      have fromS : F a S=E := by
        change nextPose S (val a H)=E
        simp [nextPose,S,E,turn]
      have src := inject a (g.earlier _ mem).1 (show legal S from by unfold legal S;decide) (eq.trans fromS.symm)
      exact src ▸ mem
    unfold visits
    rw [ite_eq_left hh]
    by_cases hit : E∈l
    · rw [ite_eq_left hit,ite_eq_left (back hit)];split <;> omega
    rw [ite_eq_right hit];split <;> split <;> omega
  · intro turn
    have fromH : F a H=E := by simp [F,val,nextPose,H,E,show ¬(1≤a 0 0 ∧ a 0 0≤4) from turn]
    have m := successor r tr hh
    rw [fromH] at m
    have e := m.resolve_left (by decide)
    simp [visits,e]
end PairBounds
