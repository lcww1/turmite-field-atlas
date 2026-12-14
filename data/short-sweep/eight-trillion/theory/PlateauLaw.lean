import PlateauCert
/-!
# The 52-site plateau and the exact departure breaking the return block

All clocks count completed physical moves. The support includes the head.
The two proofs below give both the full count recurrence and its first
failure. No assertion about later settling or about square growth is needed.
-/
namespace GapThree.Plateau
open Heading
set_option maxHeartbeats 500000
set_option maxRecDepth 12000

theorem change (p : Nat) (hp : p=1 ∨ p=2) (z : Cell) :
    (after p).trace.count z = (start p).trace.count z + delta p z := by
  by_cases hz : z ∈ (after p).trace ++ (start p).trace ++ centre ++ rim
  · exact (change_checked p hp).2.2.2 z (List.mem_eraseDups.mpr hz)
  · simp only [List.mem_append,not_or] at hz
    rw [List.count_eq_zero_of_not_mem hz.1.1.1, List.count_eq_zero_of_not_mem hz.1.1.2,
        delta, ite_eq_right hz.1.2, ite_eq_right hz.2]

theorem reset {p k j : Nat} {s : State} (hp : p=1 ∨ p=2)
    (fit : Fits p k j s (after p)) : Fits p k (j+1) s (start p) := by
  have h := change_checked p hp
  refine ⟨fit.1.trans h.1, fit.2.1.trans h.2.1, ?_⟩
  intro z
  rw [fit.2.2, change p hp, h.2.2.1]
  simp only [delta,augmented,Nat.add_mul,Nat.one_mul]
  split
  · omega
  · split <;> omega

def anchor (n p j : Nat) := 8*n + 80 + 72*p + j*(4*n + 36)

theorem blocks {p k j : Nat} (hp : p=1 ∨ p=2) (hj : j ≤ k/3) :
    Fits p k j (walk (cyclic p (scale p+k)) (anchor (scale p+k) p j)) (start p) := by
  have hc := counts p hp
  induction j with
  | zero =>
    have fit : Fits p k 0 blank {} := by
      refine ⟨rfl,rfl,?_⟩
      intro z
      simp [blank, augmented]
    have e : anchor (scale p+k) p 0 = 0 + duration k (entryList p) := by
      rw [duration_linear, hc.1,hc.2.1,anchor]
      omega
    rw [e]
    exact sound hp (show Budget k 0 none from rfl) _ 0 {} fit (entry_checked p hp)
  | succ j ih =>
    have h : Budget k j (some 3) := by change 3*j+3 ≤ k; omega
    have e : anchor (scale p+k) p (j+1) =
        anchor (scale p+k) p j + duration k (repeatBlock p) := by
      rw [duration_linear,hc.2.2.1,hc.2.2.2,anchor,anchor,Nat.add_mul j,Nat.one_mul]
      omega
    rw [e]
    exact reset hp (sound hp h _ _ (start p) (ih (by omega)) (repeat_checked p hp))

def breakTime (n p : Nat) :=
  anchor n p ((n-scale p)/3) + 4*n + 9 + 4*((n-scale p)%3)

theorem last_fit (p k : Nat) (hp : p=1 ∨ p=2) :
    Fits p k (k/3) (walk (cyclic p (scale p+k)) (breakTime (scale p+k) p))
    (beforeBreak p (k%3)) := by
  have h := last_checked p (k%3) hp (by omega)
  have e : breakTime (scale p+k) p =
      anchor (scale p+k) p (k/3) + duration k (lastPart p (k%3)) := by
    rw [duration_linear,h.2.1,h.2.2.1,breakTime,Nat.add_sub_cancel_left]
    omega
  rw [e]
  exact sound hp (show Budget k (k/3) (some (k%3)) from show 3*(k/3)+k%3 ≤ k by omega)
    _ _ _ (blocks hp (by omega)) h.1


/-- Membership of the visited set includes the terminal head. -/
def Seen (s : State) (z : Cell) : Prop := z = s.pos ∨ z ∈ s.visits

theorem monotone (f : Decisions) (z : Cell) {a b : Nat} (hle : a ≤ b) :
    Seen (walk f a) z → Seen (walk f b) z := by
  induction b with
  | zero =>
    rw [show a=0 by omega]
    exact id
  | succ b ih =>
    intro h
    by_cases ht : a ≤ b
    · right
      exact List.mem_cons.mpr (ih ht h)
    · rwa [show b+1=a by omega]

theorem entry_mem {p k : Nat} (hp : p=1 ∨ p=2) (z : Cell) (hz : z ∈ support p) :
    Seen (walk (cyclic p (scale p+k)) (anchor (scale p+k) p 0)) z := by
  right
  apply List.count_pos_iff.mp
  rw [(blocks (k:=k) (j:=0) hp (by omega)).2.2]
  exact Nat.add_pos_left (List.count_pos_iff.mpr (List.mem_eraseDups.mp hz)) _

theorem last_mem {p k : Nat} (hp : p=1 ∨ p=2) (z : Cell)
    (hz : Seen (walk (cyclic p (scale p+k)) (breakTime (scale p+k) p)) z) :
    z ∈ support p := by
  have hs := (initial_set p hp).2.2.2.2.2
  have h := last_fit p k hp
  have last := (last_checked p (k%3) hp (by omega)).2.2.2
  rcases hz with e|mem
  · rw [e,h.1,last.1]
    exact hs _ (by decide)
  by_cases hh : z ∈ centre ++ rim
  · exact hs z hh
  simp only [List.mem_append,not_or] at hh
  have ct := List.count_pos_iff.mpr mem
  rw [h.2.2,augmented,ite_eq_right hh.1,ite_eq_right hh.2,Nat.add_zero] at ct
  exact last.2.2.2 z (List.mem_eraseDups.mpr (List.count_pos_iff.mp ct))

theorem first_change {p k : Nat} (hp : p=1 ∨ p=2) :
    let n := scale p+k
    let t := breakTime n p
    let s := walk (cyclic p n) t
    s.pos = (1,0) ∧ s.dir = east ∧ s.visits.count (1,0) = n-3+p ∧
    (walk (cyclic p n) (t+1)).pos = (1,-1) ∧ (walk (cyclic p n) (t+1)).dir = south := by
  have h := last_fit p k hp
  have last := (last_checked p (k%3) hp (by omega)).2.2.2
  have e := h.1.trans last.1
  have d := h.2.1.trans last.2.1
  have count := h.2.2 (1,0)
  rw [last.2.2.1,augmented,ite_eq_right (by decide),ite_eq_left (by decide)] at count
  have sc : scale p = p+12 := rfl
  rw [show scale p-3+p+k%3+3*(k/3) = scale p+k-3+p by omega] at count
  have right : cyclic p (scale p+k) (scale p+k-3+p) = true := by
    simp [cyclic,Nat.mod_eq_of_lt (show scale p+k-3+p < scale p+k by omega)]
  exact ⟨e,d,count,by simp only [walk,step,e,d,count,right]; decide,
    by simp only [walk,step,e,d,count,right]; decide⟩

/-- The support has exactly 52 sites throughout the indicated interval,
for either phase and every n ≥ p+12. At its final clock the prospective
sixth right turn occurs on (1,0) after only 0, 4 or 8 left turns. -/
theorem plateau {p n : Nat} (hp : p=1 ∨ p=2) (hn : p+12 ≤ n) :
    let f := rotate n (n-1-p)
    let t := breakTime n p
    (support p).Nodup ∧ (support p).length = 52 ∧
    (∀ u, anchor n p 0 ≤ u → u ≤ t → ∀ z, Seen (walk f u) z ↔ z ∈ support p) ∧
    (walk f t).pos = (1,0) ∧ (walk f t).dir = east ∧
    (walk f t).visits.count (1,0) = n-3+p ∧
    (walk f (t+1)).pos = (1,-1) ∧ (walk f (t+1)).dir = south := by
  rw [spelling (show 8 ≤ n by omega) hp]
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le (show scale p ≤ n from hn)
  have h := (initial_set p hp).2.2.2
  refine ⟨h.1,h.2.1,?_,first_change hp⟩
  intro u hu ht z
  exact ⟨fun hz => last_mem (k:=k) hp z (monotone _ _ ht hz),
    fun hz => monotone _ _ hu (entry_mem hp z hz)⟩


/-- Every clock from the entrance through n² further moves is still inside
the 52-site interval when n ≥ 32. No claim that the next move leaves it. -/
theorem quadratic {p n : Nat} (hp : p=1 ∨ p=2) (hn : 32 ≤ n) :
    anchor n p 0 + n*n ≤ breakTime n p := by
  let q := (n-scale p)/3
  have hs : scale p = p+12 := rfl
  have hq : n ≤ 3*q+16 := by unfold q; omega
  have hmul := Nat.mul_le_mul_right n hq
  rw [Nat.add_mul, Nat.mul_assoc] at hmul
  have h32 := Nat.mul_le_mul_right n hn
  change 8*n+80+72*p+0*(4*n+36) + n*n ≤
      8*n+80+72*p+q*(4*n+36)+4*n+9+4*((n-scale p)%3)
  rw [Nat.zero_mul,Nat.mul_add q,Nat.mul_left_comm q 4 n,Nat.mul_comm q 36]
  omega

theorem first_52 {p n : Nat} (hp : p=1 ∨ p=2) (hn : 32 ≤ n) :
    let f := rotate n (n-1-p)
    (support p).Nodup ∧ (support p).length = 52 ∧
    (∀ u ≤ breakTime n p, ∀ z, Seen (walk f u) z → z ∈ support p) ∧
    (∀ i ≤ n*n, ∀ z, Seen (walk f (anchor n p 0+i)) z ↔ z ∈ support p) := by
  have b := quadratic hp hn
  have h := plateau (n:=n) hp (by omega)
  refine ⟨h.1,h.2.1,?_,?_⟩
  · intro u hu z hz
    exact (h.2.2.1 (breakTime n p) (by omega) (by omega) z).mp (monotone _ _ hu hz)
  · intro i hi z
    exact h.2.2.1 _ (by omega) (by omega) z

end GapThree.Plateau
#print axioms GapThree.Plateau.blocks
#print axioms GapThree.Plateau.plateau
#print axioms GapThree.Plateau.first_52
