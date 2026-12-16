import Markers

/-!
The finite grid from the end of the reference block already bounds all
later reads. On the relevant half-plane no count exceeds nine. Advance
the pose within a translated piece and use the same ordinal there.
-/
namespace StripMotion.Triangle
open StripGeometry

def zone (p : Cell) := 142≤p.1
def limited (s : State Nat) := ∀ z, zone z → s.tape z ≤ 9

def testCap (s : Point) (x : Nat) :=
  Check 0 480 (fun y=>decide (decode s.u (x,(y:Int)-248)≤9))
def BandCap (s : Point) (l r : Nat) : Prop :=
  ∀ i,l≤i → i<r → testCap s i=true

namespace BandCap
variable {s : Point} {l m r : Nat}

theorem checked (ok : Check l r (testCap s)=true) : BandCap s l r :=
  fun _ hx hy=>tested ok hx hy
theorem join (a : BandCap s l m) (b : BandCap s m r) : BandCap s l r := by
  intro x lo hi
  by_cases h : x<m
  · exact a _ lo h
  · exact b _ (by omega) hi

theorem all (ok : BandCap s 142 252) : limited (inflate s) := by
  rintro ⟨x,y⟩ h
  change 142 ≤ x at h
  by_cases inside : field.Inside (x,y)
  · simp only [Panel.Inside,field] at inside
    have e:=ok x.toNat (by omega) (by omega)
    have b:=tested e (k:=(y+248).toNat) (by omega) (by omega)
    simpa only [inflate,show (x.toNat:Int)=x by omega,show ((y+248).toNat:Int)-248=y by omega,
                decide_eq_true_eq] using b
  · simp [inflate,decode,inside]
end BandCap

theorem increasing (s : State Nat) (i : Nat) (z : Cell) :
    s.tape z≤(run w s i).tape z := by
  induction i generalizing s with
  | zero => exact Nat.le_refl _
  | succ i ih =>
    rw [run]
    apply Nat.le_trans _ (ih _)
    unfold step w raw write
    simp only
    split <;> subst_vars <;> omega

def lowRead (s : State Nat) := s.tape s.head.loc < 9

theorem beforeEnd {s : State Nat} {i d : Nat} (h : i<d)
    (inside : zone (run w s i).head.loc) (final : limited (run w s d)) :
    lowRead (run w s i) := by
  have bound:=final _ inside
  rw [show d=i+1+(d-i-1) by omega,run_add,run_add] at bound
  have q:=Nat.le_trans (increasing _ _ _) bound
  change (step w (run w s i)).tape (run w s i).head.loc≤9 at q
  simp [step,w,raw,write] at q
  unfold lowRead w
  omega

theorem lowCopy {n : Nat} {c : Cut} {q : Part} {s u : State Nat} {d : Nat}
    (pass : Within w (tile c q) s d)
    (link : q.fits s.head (run w s d).head)
    (limitedAtEnd : limited (run w s d))
    (init : Aligned c n q.fromCorner s u)
    (i : Nat) (hi : i<(q.last n+1)*d) :
    lowRead (run w u i) := by
  have hd : 0<d := by
    by_cases b : d=0
    · simp [b] at hi
    · omega
  have ok : i/d≤q.last n := by
    have h := (Nat.div_lt_iff_lt_mul hd).mpr hi
    omega
  obtain ⟨part,pose,_⟩:= firstTiles pass init link ok
  have sync:=synced part ok pose
  have hj:=Nat.mod_lt i hd
  have v:=sync.move (show Within w (tile c q) s (i%d) from fun j h=>pass _ (by omega))
  have good:=pass (i%d) hj
  have inZone : zone (run w s (i%d)).head.loc := by
    have hz:=good.1
    unfold usable at hz
    unfold zone
    omega
  have read:=beforeEnd hj inZone limitedAtEnd
  have rel:=v.2 _ good
  have eq:=congrArg Pose.loc v.1
  rw [show i=i/d*d+i%d by exact (Nat.div_add_mod' i d).symm,run_add]
  unfold lowRead at *
  rw [eq]
  simp only [Pose.shift,rel]
  exact read

def Interval (s t : Point) (f j y z : Nat) : Prop :=
  limited (inflate t) → limited (inflate s) ∧ ∀ n i,
   tick n f j≤i → i<tick n y z → lowRead (run w blankWalk i)

namespace Interval

theorem follow {p q : Part} {a : Walls} {c : Cut} {s t : Point} {f j g k d b : Nat}
    (station : Station c p s f j g k) (same : p=q.fromCorner)
    (seg : Crossing a c q s t d b) :
    Interval s t f j (f+d) (j+q.last 1*d) := by
  subst p
  intro cap
  rw [←seg.landed] at cap
  constructor
  · exact fun z hz=>Nat.le_trans (increasing _ _ _) (cap _ hz)
  intro n i lo hi
  rw [stationTime] at hi
  have linear : d+q.last 1*d*n=(q.last n+1)*d := by
    cases q <;> simp only [Part.last] <;> grind
  rw [linear] at hi
  have now:=lowCopy seg.pass seg.fit cap (station n).sync (i-tick n f j) (by omega)
  rw [←run_add,Nat.add_sub_of_le lo] at now
  exact now

theorem join {s t u : Point} {f j b k y z : Nat} (a : Interval s t f j b k)
    (e : Interval t u b k y z) : Interval s u f j y z := by
  intro valid
  obtain ⟨v,later⟩:=e valid
  obtain ⟨old,early⟩:=a v
  refine ⟨old,?_⟩
  intro n i lo hi
  by_cases till : i<tick n b k
  · exact early n i lo till
  · exact later n i (by omega) hi

theorem all {s t : Point} (pass : Interval s t 0 0 19344 480) (cap : limited (inflate t)) :
    ∀ i, clock 0≤i → lowRead (run w blankWalk i) := by
  intro i hi
  obtain ⟨k,lo,up⟩ := clock_index hi
  rw [nextTime] at up
  apply (pass cap).2 k i _ up
  simpa [tick] using lo
end Interval
end StripMotion.Triangle
