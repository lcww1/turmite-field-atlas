import Schedule
/-!
A common physical checkpoint. The code stores all 220 exterior counts,
including sites which the future block will never consult. Every
interior site has been visited but its count is left unrestricted.
-/
namespace Cubic
open StripGeometry StripMotion
set_option maxRecDepth 100000
set_option maxHeartbeats 80000000

def outsideCode : Nat :=
  0x240240240240b6d000056b76b76b76b7bd400015fb6db6db6db7cc00000f7000000000019680003d8000000000032a000576000000000026600015d80000000000d980000f6000000000036a80003d80000000000daa000576000000000036600015d80000000000d980000f6000000000036a80003d80000000000daa000576000000000036600015d80000000000d980000f6000000000036a80003df6db6db6db6faa00057edb6db6db6db78400136ddaddb6b76b761000000090092402402400000000000000000000000000000000000000000

def rim : Board Nat := panel.decode outsideCode
def old (z : Cell) : Prop := ¬outside z ∨ 0<rim z
instance (z : Cell) : Decidable (old z) := by unfold old;infer_instance

theorem off_panel {z : Cell} (h : ¬panel.Inside z) : outside z := by
  unfold outside Plan.Exterior
  simp only [East.layout]
  simp only [panel,Panel.Inside,East.frame] at h
  omega

theorem rim_empty {z : Cell} (h : ¬panel.Inside z) : rim z=0 := by
  simp [rim,Panel.decode,h]

structure Reached (a : State Nat) : Prop where
  head : a.head=topPose
  outside_eq : ∀ z,outside z → a.tape z=rim z
  used : ∀ z,0<a.tape z ↔ old z

def done (n t c : Nat) := ∃ a,Trip (turns n) blank t a c ∧ Reached a

def gate (s : Scene) : Bool :=
  decide (s.pose=topPose) && panel.cells.all fun z =>
    if outside z then decide (s.grid.read z=Line.fix (rim z))
    else decide (0<(s.grid.read z).c)

theorem gate_sound {s : Scene} {n u v : Nat} {a : State Nat}
    (OK : gate s=true) (here : s.has n u v 0 a) : Reached a := by
  simp only [gate,Bool.and_eq_true,decide_eq_true_eq,List.all_eq_true] at OK
  have ex (z : Cell) (hz : outside z) : a.tape z=rim z := by
    obtain ⟨d,q,g⟩:=here.2 z
    rw [g (Or.inl hz)] at q
    by_cases h : panel.Inside z
    · have e:=OK.2 z (panel.covers h)
      simp only [hz,ite_true,decide_eq_true_eq] at e
      simpa [e] using q
    · simpa [Grid.off _ h,rim_empty h] using q
  refine ⟨here.1.trans OK.1,ex,?_⟩
  intro z
  by_cases hz : outside z
  · simp [old,ex z hz,hz]
  · have h : panel.Inside z := by
      by_cases y:panel.Inside z
      · exact y
      · exact False.elim (hz (off_panel y))
    have e:=OK.2 z (panel.covers h)
    simp only [hz,ite_false,decide_eq_true_eq] at e
    obtain ⟨d,q,_⟩:=here.2 z
    have lower:=(s.grid.read z).lower u v
    exact ⟨fun _=>Or.inl hz,fun _=> by omega⟩

theorem finite {n t c : Nat} {s : Scene}
    (ok : gate s=true)
    (proof : Across (Line.fix n) ⟨beginPose,Grid.zero⟩ s ⟨t,0,0,0,0,0⟩ (Line.fix c)) :
    done n t c := by
  obtain ⟨a,q,h⟩:=proof 0 0 blank ⟨rfl,Matches.blank _ _ _⟩
  exact ⟨a,q,gate_sound ok h⟩

theorem rim_works : panel.cells.all (fun z=> !East.band.keep z ||
    decide (rim z=(East.s0.inflate panel).tape z))=true := by decide +kernel

theorem Reached.ready {a : State Nat} {w : Word} (h : Reached a)
    (ok : East.Compatible w) : (East.witness ok).Ready 0 0 a := by
  refine ⟨⟨?_,?_⟩,?_⟩
  · rw [h.head]
    rfl
  · intro z hz y hy
    rw [East.layout.stretch_zero] at hy
    subst y
    have b:=East.band.bounded hz
    have agree:=List.all_eq_true.mp rim_works z (panel.covers b.1)
    change East.band.keep z=true at hz
    simp only [hz,Bool.not_true,Bool.false_or,decide_eq_true_eq] at agree
    exact (h.outside_eq z b.2.1).trans agree
  · intro z hz
    have e:=East.layout.beyond_zero.mp hz
    have off : ¬panel.Inside z := by
      change East.layout.Exterior 6 z at e
      simp only [Plan.Exterior,East.layout] at e
      simp only [panel,Panel.Inside,East.frame]
      omega
    exact (h.outside_eq z (off_panel off)).trans (rim_empty off)

end Cubic
#print axioms Cubic.finite
#print axioms Cubic.Reached.ready
