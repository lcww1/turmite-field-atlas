import DSteps

/-! Close each route at separation zero and distinguish its cyclic order. -/
namespace Diagonal.Choice.Detour

def Sealed (f : Policy) (c l : Nat) (a : Fin 2) (w : Code) :=
  w.length=l+12 ∧ At f (entrance a) 0 (c+147) w

theorem Stock.seal {f : Policy} (ext : Extends f) {c l n : Nat}
    (s : Stock f 0 c l n) (a : Fin 2) : Pack (2*n) (Sealed f c l a) := by
  apply Pack.mix (by decide) (Route f 0 c l a) (s a) (fun i t => t ++ code (top i))
  · intro i t p
    refine ⟨by rw [List.length_append,p.1,size_code (top_ok _)],?_⟩
    apply p.2 0
    intro h x
    exact build_back ext 0 i h x 0
  · intro i j u v p q e
    have w := List.append_inj e (p.1.trans q.1.symm)
    exact ⟨top_inj _ _ w.2,w.1⟩

theorem Stock.complete {f : Policy} (ext : Extends f) {c l n : Nat}
    (s : Stock f 0 c l n) (p : Bool) :
    Pack (4*(2*n)) (fun w => w.length=prefixDepth p-1+(l+12)+1 ∧
      Physical f (256+offset p+c) w) := by
  apply Pack.mix (by decide) (fun i => Sealed f c l (bit (i : Fin 4)))
    (fun i => s.seal ext (bit i)) (fun i t => symbol row0::(code (first p i) ++ t))
  · intro i t u
    refine ⟨by rw [List.length_cons,List.length_append,size_code (first_ok _ _),u.1],?_⟩
    let F : Frame := ⟨0,0,0⟩
    have legal : F.left ≤ F.right := Int.le_refl _
    have q := first_ok p i
    have upper : Marked f (1+((first p i).length:Int)+F.base)
        (F.ports (fixed (Frame.adjustPorts ⟨prefixDepth p,prefixX p,prefixX p⟩ (entrance (bit i)))))
        (c+147) t := by
      rw [Frame.collapse (F:=F) rfl,Frame.shift_ports,q.2.2]
      have dep : 1+((prefixDepth p-1:Nat):Int)+F.base=prefixDepth p := by cases p <;> decide
      rw [dep]
      simpa [F,Frame.plus,atGap] using u.2 (prefixDepth p) (prefixX p)
    have lower := mark_block ext legal q.1 upper
    rw [q.2.1] at lower
    have fin := finish_floor ext ground_ok ground_port ground_line lower
    rw [show 3+(prefixCost p+(c+147))=256+offset p+c by unfold prefixCost; omega] at fin
    exact fin
  · intro i j u v _ _ e
    have w := List.append_inj (List.cons.inj e).2
      ((size_code (first_ok _ _)).trans (size_code (first_ok _ _)).symm)
    exact ⟨first_inj _ _ _ w.1,w.2⟩

theorem orders {m p l count : Nat} {f : Policy} (hm : 0<m)
    (periodic : ∀ i, f i=f (i%m))
    (b : Pack count (fun c => c.length=l ∧ Physical f p c)) :
    Many f m p count := by
  obtain ⟨c,h,inj⟩ := b
  let tr i := Classical.choose (h i).2
  have ok i : Canonical f p (tr i) ∧ Seen (tr i) 0 (c i) :=
    Classical.choose_spec (h i).2
  refine ⟨fun i => turns (tr i),fun i => (ok i).1.toWitness.order hm periodic,?_⟩
  intro i j eq
  have same := canonical_unique (ok i).1 (ok j).1 eq
  have u := (ok i).2
  rw [same] at u
  exact inj _ _ (u.equal (ok j).2 ((h i).1.trans (h j).1.symm))

def extra (o : Bool) := if o then 32 else 0
def ways (o : Bool) (k : Nat) := 8*N (some o) (3*k)

theorem four_series {m : Nat} {f : Policy} (hm : 0<m) (ext : Extends f)
    (periodic : ∀ i, f i=f (i%m)) (p o : Bool) (k : Nat) :
    Many f m (296 + offset p + extra o + 64*k) (ways o k) := by
  have w := build ext (some o) (3*k)
  unfold Built at w
  rw [show (3*k)%3=0 by omega] at w
  have ok := orders hm periodic (w.complete ext p)
  rw [show 256+offset p+fee (some o) (3*k)=296+offset p+extra o+64*k by
        unfold fee units extra; cases o <;> simp <;> omega,
      show 4*(2*N (some o) (3*k))=ways o k by unfold ways; omega] at ok
  exact ok

def moreWays (k : Nat) := 8*N none (3*k)

theorem more_series {m : Nat} {f : Policy} (hm : 0<m) (ext : Extends f)
    (periodic : ∀ i, f i=f (i%m)) (p : Bool) (k : Nat) :
    Many f m (388 + offset p + 64*k) (moreWays k) := by
  have w := build ext none (3*k)
  unfold Built at w
  rw [show (3*k)%3=0 by omega] at w
  have ok := orders hm periodic (w.complete ext p)
  rw [show 256+offset p+fee none (3*k)=388+offset p+64*k by
        unfold fee units; simp; omega,
      show 4*(2*N none (3*k))=moreWays k by unfold moreWays; omega] at ok
  exact ok

end Diagonal.Choice.Detour
#print axioms Diagonal.Choice.Detour.more_series
#print axioms Diagonal.Choice.Detour.four_series

