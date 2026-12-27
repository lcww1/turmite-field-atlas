import Pass31

/- Liam Welsh. A local certificate of the one-move loss.
   The two eastern turns and two zeroes are the only field assumptions. -/
namespace Square31
open Paint West Survival
def U : Pose := (37,4,1)
def V : Pose := (37,3,2)
def A : Pose := (37,4,3)
def E : Pose := (38,3,1)
def N : Pose := (38,4,0)

def box (z : Pose) := z=A ∨ z=V ∨ z=E ∨ z=N

theorem closes {b : Board} (a : left (b 37 4)) (v : left (b 37 3))
    (e : left (b 38 3)) (n : left (b 38 4)) :
    F b A = V ∧ F b V = E ∧ F b E = N ∧ F b N = A := by
  have go : ∀ z, left (val b z) → F b z = nextPose z 1 :=
    fun z h => Paint.keep z (iff_of_true h (by decide))
  refine ⟨?_,?_,?_,?_⟩
  · rw [go A a]; rfl
  · rw [go V v]; rfl
  · rw [go E e]; rfl
  · rw [go N n]; rfl

theorem cut (b : Board) (u : b 37 4 = 0) (v : b 37 3 = 0)
    (e : left (b 38 3)) (n : left (b 38 4)) :
    F b U = V ∧ F (update b U) V = (36,3,3) ∧
    ¬Reaches (F (update (update b U) V)) A H := by
  have one : F b U = V := by change nextPose U (b 37 4) = _; rw [u]; rfl
  have two : F (update b U) V = (36,3,3) := by
    change nextPose V (b 37 3) = _
    rw [v]; rfl
  refine ⟨one,two,?_⟩
  have ha : left ((update (update b U) V) 37 4) := by
    change left ((b 37 4+1)%10)
    rw [u]; decide
  have hv : left ((update (update b U) V) 37 3) := by
    change left ((b 37 3+1)%10)
    rw [v]; decide
  obtain ⟨a,s,t,w⟩ := closes ha hv e n
  have closed : ∀ z, box z → box (F (update (update b U) V) z) := by
    intro z hz
    rcases hz with rfl|rfl|rfl|rfl <;> simp [box,a,s,t,w]
  intro path
  have impossible : ¬box H := by unfold box H A V E N; decide
  exact impossible (Survival.stays closed path (.inl rfl))
#print axioms cut
end Square31
