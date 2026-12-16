import GCyclic

/-!
# Physical turn orders at one least period

An order is the sequence of actual left and right decisions, starting at
clock zero. Distinctness is tested after *every* cyclic re-cut. This forgets
positions, translations and rotations of the drawing.
-/
namespace SweepLong

def decisions (f : Policy) (w : Walk) : Nat → List Bool
  | 0 => []
  | k+1 => f (read w)::decisions f (step f w) k

theorem decisions_match {s : Trace} {f : Policy} {a b : Pose} {g : Grid}
    (path : joins a s b=true) (ok : playable f g 0 s) :
    decisions f ⟨a,g⟩ s.length = turns s := by
  induction s generalizing a g with
  | nil => rfl
  | cons e s ih =>
    rcases e with ⟨v,d⟩
    simp only [joins,Bool.and_eq_true,beq_iff_eq] at path
    obtain ⟨rfl,hp⟩ := path
    have hd := ok v.h v.x
    rw [projection,ite_eq_left (show v.atSite=(v.h,v.x) from rfl),accepts] at hd
    have spin := beq_iff_eq.mp (Bool.and_eq_true_iff.mp hd).1
    have after := advance_ok ok
    have start : f (read ⟨v,g⟩) = d := by simpa [read,Pose.atSite] using spin
    simp only [Pose.shift,Int.add_zero] at after
    rw [List.length_cons,decisions,start,after.1,ih hp after.2]
    rfl

theorem decisions_agree {n : Nat} {f : Policy}
    (periodic : ∀ i, f i = f (i%n)) {a b : Walk} (same : agrees n a b) (k : Nat) :
    decisions f a k = decisions f b k := by
  induction k generalizing a b with
  | zero => rfl
  | succ k ih =>
    have d : agrees n (step f a) (step f b) := congruent periodic same 1
    have eq : read a % n = read b % n := by
      unfold read
      rw [same.1]
      exact same.2 _
    rw [decisions,decisions,periodic (read a),eq,←periodic,ih d]

def Order (f : Policy) (n p : Nat) (word : List Bool) :=
  ∃ g, FiniteStart g ∧ (∀ z, g z<n) ∧ Highway f g p ∧
    decisions f ⟨origin,g⟩ p=word ∧
    (∀ t, read (run f ⟨origin,g⟩ (t+p)) % n = read (run f ⟨origin,g⟩ t) % n) ∧
    ∀ T d dh dx, d>0 → Travels f ⟨origin,g⟩ T d dh dx → p ≤ d

def Many (f : Policy) (m p count : Nat) :=
  ∃ code : Fin count → List Bool, (∀ i, Order f m p (code i)) ∧
     ∀ i j, Cyclic (code i) (code j) → i=j

theorem Witness.order {n p : Nat} {f : Policy} {s : Trace} (w : Witness f p s)
    (hn : 0<n) (periodic : ∀ i, f i = f (i%n)) : Order f n p (turns s) := by
  let a := initial s
  let g : Grid := fun z => a z % n
  have mod0 : agrees n ⟨origin,g⟩ (launch s) := ⟨rfl,fun z => Nat.mod_mod _ n⟩
  have cmp (t : Nat) := congruent (n:=n) periodic mod0 t
  have e (t : Nat) := (cmp t).1
  have r (t : Nat) : read (run f ⟨origin,g⟩ t) % n = read (run f (launch s) t) % n := by
    unfold read
    rw [e t]
    exact (cmp t).2 _
  have h := w.live
  refine ⟨g,?_,fun z => Nat.mod_lt _ hn,⟨h.2.1,?_⟩,?_,?_,?_⟩
  · obtain ⟨b,hb⟩ := h.1
    refine ⟨b,?_⟩
    intro z x ne
    apply hb
    intro h₀
    apply ne
    simp [g,a,h₀]
  · intro t
    rw [e,e]
    exact h.2.2 t
  · rw [decisions_agree periodic mod0,←w.count]
    exact decisions_match w.path (next_tape (init_ok _) w.plays)
  · intro t
    rw [r,r,w.reads_repeat]
  · intro T d dh dx hd hT
    apply w.least T d dh dx hd
    intro t ht
    simpa only [e] using hT t ht

end SweepLong
