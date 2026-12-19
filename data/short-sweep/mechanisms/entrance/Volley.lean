import Std

/-! An inlet obstruction for every reference n = m+2.
The local model admits arbitrary excursions outside the three cells U B V,
with no south entries into V or U and no east entries into G before the
first westbound G. U north and B west are the two free inputs. -/
namespace Volley

def Prefix (r : Nat → Bool) (m : Nat) :=
  ∀ j, j < 2*m+2 → r j = decide (j = m)

/-- U count, B count and number of earlier F entries. V and G have not
been visited. An outside B west turning right or a U north turning
right followed by B east turning left would fire toward fresh V. -/
inductive Before (r : Nat → Bool) : Nat → Nat → Nat → Prop where
| blank : Before r 0 0 0
| skipB {u b f} : Before r u b f → r b = false → Before r u (b+1) f
| intoF {u b f} : Before r u b f → r u = false → Before r (u+1) b (f+1)
| through {u b f} : Before r u b f → r u = true → r b = true →
    Before r (u+1) (b+1) f

variable {r : Nat → Bool} {m u b f : Nat}

theorem ranks (pre : Prefix r m) (s : Before r u b f) (few : f < m) :
    u = f ∧ b ≤ m := by
  induction s with
  | blank => omega
  | @skipB u b f _ h ih =>
    obtain ⟨e,l⟩ := ih few
    rw [pre b (by omega)] at h
    simp at h
    omega
  | intoF _ _ ih => have := ih (by omega); omega
  | @through u b f _ h _ ih =>
    obtain ⟨e,l⟩ := ih few
    rw [pre u (by omega)] at h
    simp at h
    omega

inductive Head where
  | preB | v | g | u | b | f | out
deriving DecidableEq

structure Local where
  p : Head
  U : Nat
  B : Nat
  V : Nat
  G : Nat

/-- Heading at preB is west. At V G U B the headings are north, west,
south, east. Stop on touching F or on any other exit. -/
def step (r : Nat → Bool) (s : Local) : Local :=
  match s.p with
  | .preB => {s with B:=s.B+1, p:=if r s.B then .v else .out}
  | .v => {s with V:=s.V+1, p:=if r s.V then .out else .g}
  | .g => {s with G:=s.G+1, p:=if r s.G then .out else .u}
  | .u => {s with U:=s.U+1, p:=if r s.U then .f else .b}
  | .b => {s with B:=s.B+1, p:=if r s.B then .out else .v}
  | _ => s

def run (r : Nat → Bool) (s : Local) : Nat → Local
  | 0 => s
  | k+1 => step r (run r s k)

def state (m f k : Nat) : Local := ⟨.g,f+k,m+1+k,k+1,k⟩

theorem volley (pre : Prefix r m) (s : Before r u b f) (lo : 1 ≤ f) (hi : f < m)
    (fire : r b = true ∨ r u = true ∧ r b = false) :
    u = f ∧ b = m ∧
    (∀ k ≤ m-f, run r ⟨.preB,u,b,0,0⟩ (2+4*k) = state m f k) ∧
    (run r ⟨.preB,u,b,0,0⟩ (4+4*(m-f))).p = .f := by
  obtain ⟨e,l⟩ := ranks pre s hi
  rw [pre b (by omega),pre u (by omega)] at fire
  simp at fire
  have eq : b = m := by omega
  refine ⟨e,eq,?_⟩
  subst u; subst b
  have g (k : Nat) (hk : k ≤ m-f) :
      run r ⟨.preB,f,m,0,0⟩ (2+4*k) = state m f k := by
    induction k with
    | zero =>
      have z : r 0 = false := by rw [pre 0 (by omega)];simp;omega
      have a : r m = true := by rw [pre m (by omega)];simp
      simp [run,state,step,z,a]
    | succ k ih =>
      have lk (j : Nat) (h : j < m) : r j = false := by
        rw [pre j (by omega)];simp;omega
      have b1 : r (m+1+k) = false := by
        rw [pre _ (by omega)];simp;omega
      rw [show 2+4*(k+1) = 2+4*k+1+1+1+1 by omega,run,run,run,run,ih (by omega)]
      simp [step,state,lk k (by omega),lk (f+k) (by omega),b1,lk (k+1) (by omega)]
      all_goals simp [Nat.add_assoc]
  refine ⟨g,?_⟩
  have q : r (m-f) = false := by rw [pre _ (by omega)];simp;omega
  have z : r (f+(m-f)) = true := by rw [pre _ (by omega)];simp;omega
  rw [show 4+4*(m-f) = 2+4*(m-f)+1+1 by omega,run,run,g _ (by omega)]
  simp [step,state,q,z]

#print axioms volley
end Volley
