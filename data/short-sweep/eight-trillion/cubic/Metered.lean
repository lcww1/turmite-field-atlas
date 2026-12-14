import Measure
/-! The finite rerun checks the height at every departure. -/
namespace Cubic
open StripMotion StripGeometry

def bump (c : Panel) (v : Table) (a : Packed) : Packed :=
  let z:=a.head.loc
  let d:=turn (v (Panel.digit a.code (c.slot z))) a.head.dir
  ⟨⟨add z d,d⟩,a.code+8^c.slot z⟩

def fresh (c : Panel) (v : Table) : Nat → Packed → Nat
  | 0,_ => 0
  | k+1,a => newAt (a.inflate c)+fresh c v k (bump c v a)

theorem fresh_sound {c : Panel} {v u : Table} {b : Nat} {accept : Cell → Bool}
    (low : b<7) (compatible : ∀ n,n≤b → u n = v n)
    {s t : Packed} {k : Nat}
    (ok : Packed.replay c v b accept k s=some t) :
    discoveries u (s.inflate c) k=fresh c v k s := by
  induction k generalizing s with
  | zero => rfl
  | succ k ih =>
    simp only [Packed.replay] at ok
    split at ok <;> try contradiction
    rename_i guard
    simp only [Bool.and_eq_true,decide_eq_true_eq] at guard
    obtain ⟨⟨_,inside⟩,limit⟩:=guard
    have hs : step (raw u) (s.inflate c) = (bump c v s).inflate c := by
      have old : c.decode s.code s.head.loc=Panel.digit s.code (c.slot s.head.loc) := by
        simp [Panel.decode,inside]
      simp only [step,Packed.inflate,raw,bump,old,compatible _ limit,
        c.decode_bump s.code inside (by omega)]
    rw [discoveries,fresh,hs]
    exact congrArg (newAt (s.inflate c)+·) (ih ok)

namespace Tape
def admits (b : Band) (q : Section) (i : Int) (z : Cell) :=
  b.valid q z && decide (z.2<i)

def check (b : Band) (q : Section) (i : Int) (s t : Packed) (k g : Nat) :=
  decide (Packed.replay b.frame b.v b.high (admits b q i) k s=some t) &&
  decide (q.Join b.plan s.head t.head) && decide (fresh b.frame b.v k s=g)

theorem checked {b : Band} {q : Section} {i : Int} {s t : Packed} {k g : Nat}
    {u : Table} (compatible : ∀ n,n≤b.high → u n=b.v n)
    (ok : check b q i s t k g=true) :
    Meter b.plan b.P u i q.first (s.inflate b.frame) q.last (t.inflate b.frame)
      (fun j=>(q.extra j j+1)*k) (fun j=>(q.extra j j+1)*g) := by
  simp only [check,Bool.and_eq_true,decide_eq_true_eq] at ok
  obtain ⟨⟨valid,join⟩,value⟩:=ok
  have ⟨step0,inside⟩:=Packed.sound b.low compatible valid
  have leg:=Meter.leg (p:=b.plan) (P:=b.P) (i:=i) (q:=q)
    (fun _ h=>(b.bounded h).2.1)
    (A:=fun z=>admits b q i z=true)
    (fun _ h=>by simp [admits,Band.valid] at h;exact h.1.1)
    (fun _ h=>by simp [admits,Band.valid] at h;exact h.1.2)
    (fun _ h=>by simp [admits] at h;exact h.2)
    inside (by rw [step0];exact join)
  rw [step0,fresh_sound b.low compatible valid,value] at leg
  exact leg

end Tape
end Cubic
#print axioms Cubic.Tape.checked
