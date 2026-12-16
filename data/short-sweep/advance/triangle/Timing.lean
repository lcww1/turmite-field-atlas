import Growth

/-! Cost and duration of an elementary passage are affine in the block index. -/
namespace StripMotion.Triangle
open StripGeometry

def Route (c : Cut) (p : Part) (s t : Point) (f j a b : Nat) (q : Part) :=
    Piece c p (inflate s) (inflate t) (fun n=>f+j*n) (fun n=>a+b*n) q

theorem Route.check (c : Cut) (q : Part) (s t : Point) (d b : Nat)
    (ok : replay (fun z=>decide (tile c q z)) d s.i s.d s.u s.gain = some t)
    (ready : q.fits (inflate s).head (inflate t).head)
    (cost : t.gain=s.gain+b) :
    Route c q.fromCorner s t d (q.last 1*d) b (q.last 1*b) q.toCorner := by
  intro n u h
  have linear (i : Nat) : (q.last n+1)*i=i+q.last 1*i*n := by
    cases q <;> simp only [Part.last,Nat.add_mul,Nat.one_mul,Nat.zero_mul]
    all_goals grind
  have leg:=verified c q s t d b ok ready cost n u h
  dsimp only at leg ⊢
  rw [linear,linear] at leg
  exact leg

theorem Route.join {c : Cut} {p q r : Part} {s t u : Point}
    {a b d e f g j k : Nat} (h : Route c p s t a b d e q) (l : Route c q t u f g j k r) :
    Route c p s u (a+f) (b+g) (d+j) (e+k) r := by
  intro n v start
  have eq:= Piece.join h l n v start
  dsimp only at eq ⊢
  rw [show a+f+(b+g)*n=a+b*n+(f+g*n) by rw [Nat.add_mul];omega,
    show d+j+(e+k)*n=d+e*n+(j+k*n) by rw [Nat.add_mul];omega]
  exact eq

theorem Route.standard {c : Cut} {s t : Point} {f j a b : Nat}
    (h : Route c .low s t f j a b .low)
    (enter : Periodic (inflate s)) (leave : Periodic (inflate t)) :
    Route std .low s t f j a b .low := by
  intro n u start
  obtain ⟨⟨pose,aligned⟩,gain⟩:=h n u ⟨start.1,recut enter start.2⟩
  exact ⟨⟨pose,recut leave aligned⟩,gain⟩
end StripMotion.Triangle
