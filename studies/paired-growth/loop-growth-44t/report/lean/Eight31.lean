import Square31

/- The second approach to (44,0,S). Seven cells, eight headings.
   The unexamined exterior may be arbitrary. -/
namespace Eight31
open West Paint Survival
def c : Pose := (44,0,2)
def u : Pose := (43,0,3)
def v : Pose := (43,1,0)
def w : Pose := (44,1,1)
def x : Pose := (44,2,0)
def y : Pose := (45,2,1)
def z : Pose := (45,1,2)
def r : Pose := (44,1,3)
def circuit (p : Pose) := p=c ∨ p=u ∨ p=v ∨ p=w ∨ p=x ∨ p=y ∨ p=z ∨ p=r

theorem isolated (a : Board) (hc : ¬left (a 44 0)) (hu : ¬left (a 43 0))
    (hv : ¬left (a 43 1)) (hw : left (a 44 1)) (hx : ¬left (a 44 2))
    (hy : ¬left (a 45 2)) (hz : ¬left (a 45 1)) : ¬Reaches (F a) c H := by
  have R : ∀ p, ¬left (val a p) → F a p = nextPose p 0 :=
    fun p h => Paint.keep p (iff_of_false h (by decide))
  have L : ∀ p, left (val a p) → F a p = nextPose p 1 :=
    fun p h => Paint.keep p (iff_of_true h (by decide))
  have step : ∀ p, circuit p → circuit (F a p) := by
    intro p h
    rcases h with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
    · rw [R c hc]; exact .inr (.inl rfl)
    · rw [R u hu]; exact .inr (.inr (.inl rfl))
    · rw [R v hv]; exact .inr (.inr (.inr (.inl rfl)))
    · rw [L w hw]; exact .inr (.inr (.inr (.inr (.inl rfl))))
    · rw [R x hx]; exact .inr (.inr (.inr (.inr (.inr (.inl rfl)))))
    · rw [R y hy]; exact .inr (.inr (.inr (.inr (.inr (.inr (.inl rfl))))))
    · rw [R z hz]; exact .inr (.inr (.inr (.inr (.inr (.inr (.inr rfl))))))
    · rw [L r hw]; exact .inl rfl
  have off : ¬circuit H := by unfold circuit H c u v w x y z r; decide
  exact fun path => off (Survival.stays step path (.inl rfl))

theorem finalRead (b : Board) (hc : ¬left (b 44 0)) (hu : ¬left (b 43 0))
    (hv : ¬left (b 43 1)) (hw : left (b 44 1)) (hx : ¬left (b 44 2))
    (hy : ¬left (b 45 2)) (hz : b 45 1 = 4) :
    F b z = (46,1,1) ∧ ¬Reaches (F (update b z)) c H := by
  constructor
  · change nextPose z (b 45 1) = _
    rw [hz]; rfl
  · apply isolated (update b z) hc hu hv hw hx hy
    change ¬left ((b 45 1 + 1)%10)
    rw [hz]; decide
#print axioms finalRead
end Eight31
