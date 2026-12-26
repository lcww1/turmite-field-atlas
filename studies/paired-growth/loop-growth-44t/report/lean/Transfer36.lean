import Six36
/- A logical consequence of four protected ports. It holds at any
   instant on arbitrary backgrounds satisfying the stated separations. -/
namespace Transfer36
open Survival Gates36 Contacts36
variable {X : Type} {f g up down both : X → X} {a b u v x y h : X}

theorem inv (s : Swap f g u v) : Swap g f u v :=
  ⟨s.right.symm,s.left.symm,fun z e k => (s.away z e k).symm⟩

theorem touch (s : Swap f g u v) (path : Reaches f h a) (missing : ¬Reaches g h a) :
    Reaches g h u ∨ Reaches g h v := by
  obtain ⟨l,t⟩ := path
  induction t with
  | nil => exact False.elim (missing (here _ _))
  | @step p q ps _ ih =>
    by_cases i : p=u
    · subst p;exact .inl (here _ _)
    by_cases j : p=v
    · subst p;exact .inr (here _ _)
    have step : Reaches g p (f p) := by rw [← s.away p i j]; exact along _ _
    exact (ih (fun r => missing (link step r))).imp (link step) (link step)

theorem same {i j k : X} (c : Cyclic f) (p : Reaches f i k) (q : Reaches f j k) :
    Reaches f i j := link p (reverse c q)

theorem atMostTwo (c : Cyclic f) (d : Cyclic g) (s : Swap f g u v)
    (ha : Reaches f h a) (hb : Reaches f h b) (apart : ¬Reaches g a b)
    (miss : ¬Reaches g h b) : Reaches g h a := by
  apply Classical.byContradiction
  intro no
  have sep := touch s (link (reverse c ha) hb) apart
  have rev := touch s (reverse c hb) (fun r => miss (reverse d r))
  have start := touch s ha no
  rcases start with p|p <;> rcases sep with q|q <;> rcases rev with r|r <;>
    first | exact no (same d p q) | exact miss (same d p r) | exact apart (same d q r)

theorem single (c : Cyclic f) (s : Swap f g u v)
    (ab : ¬Reaches f a b) (ua : Reaches f u a) (vb : Reaches f v b)
    (miss : ¬Reaches f h a) :
    (Reaches g h a ↔ Reaches f h b) ∧ (Reaches g h b ↔ Reaches f h b) := by
  have merged := merge c s ab ua vb
  have sep : ¬ Reaches f u v := fun e => ab (link (reverse c ua) (link e vb))
  have pos (r : Reaches f h b) : Reaches g h a := by
    have hv := transport c s sep (link r (reverse c vb))
    exact link hv (link (cross c s.sym sep) (transport c s sep ua))
  have back (r : Reaches g h b) : Reaches f h b := by
    apply Classical.byContradiction
    intro no
    rcases touch (inv s) r no with m|m
    · exact miss (link m ua)
    · exact no (link m vb)
  exact ⟨⟨fun r => back (link r merged),pos⟩,⟨back,fun r => link (pos r) merged⟩⟩

/-- The gate bits are true for right turns. When the LL home link
    is present the other three settings route it to both, both, C.
    When absent all four settings miss both targets. -/
theorem transfer (c : Cyclic f) (cu : Cyclic up) (cb : Cyclic both)
    (s : Swap f up u v) (t : Swap f down x y) (z : Swap up both x y)
    (off : ¬Reaches f a b) (on : ¬Reaches both a b)
    (ua : Reaches f u a) (vb : Reaches f v b)
    (xa : Reaches f x a) (yb : Reaches f y b)
    (cm : ¬Reaches f h a) (wm : ¬Reaches both h b)
    (i j : Bool) :
    let w := if i then (if j then both else up) else (if j then down else f)
    (Reaches w h a ↔ Reaches f h b ∧ (i=true ∨ j=true)) ∧
    (Reaches w h b ↔ Reaches f h b ∧ (i=false ∨ j=false)) := by
  have su := single c s off ua vb cm
  have sd := single c t off xa yb cm
  have rr : Reaches both h a ↔ Reaches f h b := by
    constructor
    · intro p
      apply Classical.byContradiction
      intro r
      have missA : ¬Reaches up h a := fun k => r (su.1.mp k)
      rcases touch (inv z) p missA with m|m
      · have xa' : Reaches up x a :=
          transport c s (fun e => off (link (reverse c ua) (link e vb))) xa
        exact missA (link m xa')
      · have yb' : Reaches up y b :=
          transport c s (fun e => off (link (reverse c ua) (link e vb))) yb
        exact r (su.2.mp (link m yb'))
    · exact fun p => atMostTwo cu cb z (su.1.mpr p) (su.2.mpr p) on wm
  cases i <;> cases j <;> simp [cm,wm,rr,su.1,su.2,sd.1,sd.2]

#print axioms transfer
end Transfer36
