import Timing

/-!
The moving block has a bounded width in x and remains between the two
diagonal boundary lines. An independent inner containment will use the
six full columns at the start of the reference block.
-/
namespace StripMotion.Triangle
open StripGeometry

def frame (n : Nat) (p : Cell) :=
  142+4*(n:Int)≤p.1 ∧ p.1≤243+6*(n:Int) ∧
  -245-6*(n:Int)≤p.2 ∧ p.2≤217+6*(n:Int) ∧
  -42 ≤ p.1+p.2 ∧ p.2≤p.1-19
instance (n : Nat) (p : Cell) : Decidable (frame n p) := by unfold frame;infer_instance

theorem fit {q : Part} {n i : Nat} {z : Cell} (f : frame 0 z) (hi : i≤q.last n) :
    frame n (add z (q.delta n i)) := by
  cases q <;> simp only [frame,Part.last,Part.delta,add] at f hi ⊢ <;> omega

theorem safe {c : Cut} {q : Part} {s u : State Nat} {n d : Nat}
    (h : Aligned c n q.fromCorner s u)
    (pass : Within w (tile c q) s d) (size : Within w (frame 0) s d)
    (link : q.fits s.head (run w s d).head) {j : Nat} (hj : j≤q.last n+1) :
    Within w (frame n) u (j*d) := by
  induction j with
  | zero => simp [Within]
  | succ i ih =>
    obtain ⟨part,pose,_⟩:= firstTiles pass h link (show i≤q.last n by omega)
    have sync:=synced part (by omega) pose
    rw [Nat.succ_mul]
    apply (ih (by omega)).concat
    intro k hk
    have pre : Within w (tile c q) s k := fun a ha=>pass _ (by omega)
    rw [(sync.move pre).1]
    exact fit (q:=q) (i:=i) (size _ hk) (by omega)

structure Lane (c : Cut) (p : Part) (s t : Point) (f j a b : Nat) (q : Part) : Prop where
  route : Route c p s t f j a b q
  inside : ∀ n u, Aligned c n p (inflate s) u → Within w (frame n) u (f+j*n)

theorem Lane.check (c : Cut) (q : Part) (s t : Point) (d b : Nat)
    (ok : replay (fun z=>decide (tile c q z ∧ frame 0 z)) d s.i s.d s.u s.gain = some t)
    (ready : q.fits (inflate s).head (inflate t).head)
    (cost : t.gain=s.gain+b) :
    Lane c q.fromCorner s t d (q.last 1*d) b (q.last 1*b) q.toCorner := by
  obtain ⟨eq,g,within⟩:=valid ok
  change run w (inflate s) d = inflate t at eq
  change fresh w (inflate s) d + s.gain=t.gain at g
  change Within w (fun z=>decide (tile c q z ∧ frame 0 z)=true) (inflate s) d at within
  simp only [decide_eq_true_eq] at within
  have pass:=within.weaken (B:=tile c q) (fun _ b=>b.1)
  have size:=within.weaken (B:=frame 0) (fun _ b=>b.2)
  have linear (i n : Nat) : (q.last n+1)*i=i+q.last 1*i*n := by
    cases q <;> simp only [Part.last,Nat.add_mul,Nat.one_mul,Nat.zero_mul]
    all_goals grind
  constructor
  · intro n u h
    have leg:=travel pass (by rw [eq];exact ready) n u h
    dsimp only at leg ⊢
    rw [eq,show fresh w (inflate s) d=b by omega,linear,linear] at leg
    exact leg
  · intro n u h
    rw [←linear]
    exact safe h pass size (by rw [eq];exact ready) (Nat.le_refl _)

theorem Lane.join {c : Cut} {p q r : Part} {s t u : Point}
    {a b d e f g j k : Nat} (h : Lane c p s t a b d e q) (l : Lane c q t u f g j k r) :
    Lane c p s u (a+f) (b+g) (d+j) (e+k) r := by
  refine ⟨Route.join h.route l.route,?_⟩
  intro n v start
  rw [show a+f+(b+g)*n=a+b*n+(f+g*n) by rw [Nat.add_mul];omega]
  exact (h.inside n v start).concat (l.inside n _ (h.route n v start).1)

theorem Lane.standard {c : Cut} {s t : Point} {f j a b : Nat}
    (h : Lane c .low s t f j a b .low)
    (enter : Periodic (inflate s)) (leave : Periodic (inflate t)) :
    Lane std .low s t f j a b .low := by
  refine ⟨Route.standard h.route enter leave,?_⟩
  intro n u start
  exact h.inside n u ⟨start.1,recut enter start.2⟩
end StripMotion.Triangle
