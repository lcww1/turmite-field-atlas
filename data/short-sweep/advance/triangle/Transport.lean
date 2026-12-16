import Geometry
/-!
Every active reference site has one or several images. Distinct sites
have disjoint images and no image touches the central wedge. Sweep a
single part in the specified order and record the first departures.
-/
namespace StripMotion.Triangle
open StripGeometry

def Matches (c : Cut) (n : Nat) (s t : State Nat) : Prop :=
  (∀ z, usable z → ∀ p, Lands c n z p → t.tape p=s.tape z) ∧
  (∀ p, gap n p → t.tape p=4)

def Aligned (c : Cut) (n : Nat) (q : Part) (s t : State Nat) : Prop :=
  t.head=s.head.shift (q.delta n 0) ∧ Matches c n s t

def Piece (c : Cut) (q : Part) (s t : State Nat) (duration gain : Nat → Nat) (r : Part) : Prop :=
  ∀ n u, Aligned c n q s u → Aligned c n r t (run w u (duration n)) ∧
    fresh w u (duration n) = gain n

theorem Piece.join {c : Cut} {q r f : Part} {s t u : State Nat}
    {a b d e : Nat → Nat} (x : Piece c q s t a b r) (y : Piece c r t u d e f) :
    Piece c q s u (fun n => a n+d n) (fun n => b n+e n) f := by
  intro n v h
  obtain ⟨mid,k⟩ := x n v h
  obtain ⟨last,l⟩ := y n _ mid
  rw [run_add,fresh_append,k,l]
  exact ⟨last,rfl⟩

namespace Part

def fromCorner : Part → Part
  | vert => low
  | down => high
  | back => inner
  | q => q
def toCorner : Part → Part
  | vert => high
  | down => inner
  | back => low
  | q => q

def joinStep : Part → Cell
  | vert => (0,12)
  | down => (-2,-6)
  | back => (2,-6)
  | _ => (0,0)

def fits (q : Part) (h k : Pose) := q.last 1 = 0 ∨ k = h.shift q.joinStep
instance (q : Part) (h k : Pose) : Decidable (q.fits h k) := by unfold fits; infer_instance

theorem endpoints (q : Part) (n : Nat) :
    q.fromCorner.delta n 0=q.delta n 0 ∧ q.toCorner.delta n 0=q.delta n (q.last n) := by
  cases q <;> constructor <;> apply Prod.ext <;>
    simp only [fromCorner,toCorner,delta,last] <;> omega

theorem follows {q : Part} {h k : Pose} {n i : Nat} (e : q.fits h k) (hi : i<q.last n) :
    k.shift (q.delta n i)=h.shift (q.delta n (i+1)) := by
  rcases e with e|rfl
  · cases q <;> simp only [last] at e hi <;> omega
  · simp only [Pose.shift]
    congr 1
    cases q <;> simp only [last] at hi <;> apply Prod.ext <;> simp only [add,delta,joinStep] <;> omega
end Part

section
variable (c : Cut) (q : Part) (n : Nat) (s u : State Nat) (d : Nat)

def tile (c : Cut) (q : Part) (z : Cell) := usable z ∧ q.has c z
instance (z : Cell) : Decidable (tile c q z) := by unfold tile; infer_instance

def done (k : Nat) (z p : Cell) := q.has c z ∧ ∃ i, i<k ∧ p=add z (q.delta n i)

def partialMap (k : Nat) : Prop :=
  (∀ z, usable z → ∀ p, Lands c n z p →
    (done c q n k z p → (run w u (k*d)).tape p=(run w s d).tape z) ∧
    (¬done c q n k z p → (run w u (k*d)).tape p=s.tape z)) ∧
  (∀ p, gap n p → (run w u (k*d)).tape p=4)

variable {c q n s u d} {k : Nat}
theorem synced (part : partialMap c q n s u d k) (hk : k≤q.last n)
    (pose : (run w u (k*d)).head=s.head.shift (q.delta n k)) :
    Same (tile c q) (q.delta n k) s (run w u (k*d)) := by
  refine ⟨pose,?_⟩
  intro z hz
  apply (part.1 z hz.1 _ (placed hz.2 k hk)).2
  rintro ⟨_,j,hj,eq⟩
  have := Part.unique hk (by omega : j≤q.last n) (cancel_add.mp eq)
  omega

theorem more (pass : Within w (tile c q) s d) (part : partialMap c q n s u d k)
    (hk : k≤q.last n) (sync : Same (tile c q) (q.delta n k) s (run w u (k*d))) :
    partialMap c q n s u d (k+1) := by
  unfold partialMap
  rw [Nat.succ_mul,run_add]
  constructor
  · intro z hz p hp
    by_cases hit : q.has c z ∧ p=add z (q.delta n k)
    · have ok : done c q n (k+1) z p := ⟨hit.1,k,by omega,hit.2⟩
      refine ⟨fun _ => ?_,fun bad => False.elim (bad ok)⟩
      rw [hit.2]
      exact (sync.move pass).2 z ⟨hz,hit.1⟩
    · have eq : done c q n (k+1) z p ↔ done c q n k z p := by
        constructor
        · rintro ⟨a,i,hi,e⟩
          have ne : i≠k := by intro h;subst i;exact hit ⟨a,e⟩
          exact ⟨a,i,by omega,e⟩
        · rintro ⟨a,i,hi,e⟩
          exact ⟨a,i,by omega,e⟩
      have away : ¬ (∃ x, tile c q x ∧ p=add x (q.delta n k)) := by
        rintro ⟨x,hx,rfl⟩
        have same := unique_source hp (placed hx.2 k hk)
        subst x
        exact hit ⟨hx.2,rfl⟩
      rw [(sync.passage pass).unchanged away, eq]
      exact part.1 z hz p hp
  · intro p hp
    refine ((sync.passage pass).unchanged ?_).trans (part.2 p hp)
    rintro ⟨x,hx,rfl⟩
    exact outside hx.1 (placed hx.2 k hk) hp

theorem firstTiles (pass : Within w (tile c q) s d)
    (init : Aligned c n q.fromCorner s u) (link : q.fits s.head (run w s d).head)
    (hk : k ≤ q.last n) :
    partialMap c q n s u d k ∧ (run w u (k*d)).head=s.head.shift (q.delta n k) ∧
      fresh w u (k*d)=k*fresh w s d := by
  induction k with
  | zero =>
    have h:=init.1
    rw [(q.endpoints n).1] at h
    refine ⟨⟨?_,by simpa [run] using init.2.2⟩,by simpa [run] using h,by simp [fresh]⟩
    intro z hz p hp
    simpa [done,run] using init.2.1 z hz p hp
  | succ j ih =>
    obtain ⟨part,pose,cost⟩ := ih (by omega)
    have sync := synced part (by omega) pose
    refine ⟨more pass part (by omega) sync,?_⟩
    rw [Nat.succ_mul,run_add,fresh_append,cost,sync.gain pass,Nat.succ_mul]
    exact ⟨(sync.move pass).1.trans (Part.follows link hk),rfl⟩

theorem travel (pass : Within w (tile c q) s d) (link : q.fits s.head (run w s d).head) :
    Piece c q.fromCorner s (run w s d)
      (fun n => (q.last n+1)*d) (fun n => (q.last n+1)*fresh w s d) q.toCorner := by
  intro n u start
  dsimp only
  obtain ⟨part,pose,cost⟩:= firstTiles pass start link (Nat.le_refl _)
  have sync := synced part (Nat.le_refl _) pose
  have maps := more pass part (Nat.le_refl _) sync
  refine ⟨⟨?_,⟨?_,maps.2⟩⟩,?_⟩
  · rw [Nat.succ_mul,run_add,(q.endpoints n).2]
    exact (sync.move pass).1
  · intro z hz p hp
    have a:=maps.1 z hz p hp
    by_cases b : q.has c z
    · obtain ⟨i,hi,e⟩ := copies b hp
      exact a.1 ⟨b,i,by omega,e⟩
    · rw [pass.unchanged (show ¬tile c q z from fun h=>b h.2)]
      exact a.2 (fun h=>b h.1)
  · rw [Nat.succ_mul,fresh_append,cost,sync.gain pass,Nat.succ_mul]
end
end StripMotion.Triangle
