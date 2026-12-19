import GateBridge

/-! A single old-colour divergence at the scale-15 break. All clocks are
absolute, before turning. quiet a b z excludes the two endpoints.
The six event poses and skipped-visit checks come from independent replay. -/
namespace Gate.Conflict
open StripGeometry StripMotion

def west : Cell := (-1,0)
def east : Cell := (1,0)
def north : Cell := (0,1)
def south : Cell := (0,-1)
def atPose (t : Nat) (z d : Cell) := (actual t).head = ⟨z,d⟩
def colour (t : Nat) (z : Cell) := (actual t).tape z
def quiet (a b : Nat) (z : Cell) :=
  ∀ i : Nat, a < i → i < b → (actual i).head.loc ≠ z

theorem nextState (t : Nat) : actual (t+1) = step rule (actual t) := by
  unfold actual
  rw [run_add]
  rfl

theorem saved {a b : Nat} {z d : Cell} (pose : atPose a z d) (lt : a < b)
    (clear : quiet a b z) : colour b z = (colour a z + 1) % 19 := by
  let r := b-(a+1)
  have eq : a+1+r=b := by unfold r; omega
  have skip : Within rule (fun w => w ≠ z) (actual (a+1)) r := by
    intro j hj
    change (run rule (run rule initial (a+1)) j).head.loc ≠ z
    rw [←run_add]
    exact clear _ (by omega) (by omega)
  have p := skip.unchanged (z:=z) (fun h => h rfl)
  have s : colour b z = (actual (a+1)).tape z := by
    rw [←eq]
    unfold colour actual
    rw [run_add]
    exact p
  unfold atPose at pose
  rw [s,nextState]
  simp [step,write,pose,rule,Word.physical,word,colour]

theorem heading {t : Nat} {z d : Cell} {c : Nat}
    (pose : atPose t z d) (read : colour t z = c) :
    (actual (t+1)).head.dir = turn (word.bit c) d := by
  unfold atPose at pose
  unfold colour at read
  rw [nextState]
  simp [step,pose,rule,Word.physical,read]

/-- With a westward 4 at both entries, one witness revisits z,
while its counterpart touches a different site w with old colour 4.
The intervening eastward turns agree. The following westward turns split. -/
theorem splitTurn {a b c a' b' c' : Nat} {z z' w : Cell}
    (s0 : atPose a z west) (s1 : atPose b z east) (s2 : atPose c z west)
    (l0 : atPose a' z' west) (l1 : atPose b' w east) (l2 : atPose c' z' west)
    (ab : a < b) (bc : b < c) (ab' : a' < b') (bc' : b' < c')
    (readS : colour a z = 4) (readL : colour a' z' = 4) (other : colour b' w = 4)
    (first : quiet a b z) (second : quiet b c z) (third : quiet a' c' z') :
    w ≠ z' ∧ colour b z = 5 ∧
    (actual (b+1)).head.dir = south ∧ (actual (b'+1)).head.dir = south ∧
    colour c z = 6 ∧ colour c' z' = 5 ∧
    (actual (c+1)).head.dir = south ∧ (actual (c'+1)).head.dir = north := by
  have neq := third b' ab' bc'
  unfold atPose at l1
  rw [l1] at neq
  have r1 : colour b z = 5 := by rw [saved s0 ab first,readS]
  have r2 : colour c z = 6 := by rw [saved s1 bc second,r1]
  have r3 : colour c' z' = 5 := by rw [saved l0 (by omega) third,readL]
  exact ⟨neq,r1,heading s1 r1,heading l1 other,r2,r3,heading s2 r2,heading l2 r3⟩

def z : Cell := (66804,11939)
def big : Cell := (115956,61091)
def shifted : Cell := (115956,11939)

structure Replay : Prop where
  smallA : atPose 76655846255 z west
  smallB : atPose 76655880555 z east
  smallC : atPose 76657817799 z west
  largeA : atPose 182552398547 big west
  largeB : atPose 182552531151 shifted east
  largeC : atPose 182555156523 big west
  s4 : colour 76655846255 z = 4
  l4 : colour 182552398547 big = 4
  l4alt : colour 182552531151 shifted = 4
  gap1 : quiet 76655846255 76655880555 z
  gap2 : quiet 76655880555 76657817799 z
  gap3 : quiet 182552398547 182555156523 big

theorem observed (r : Replay) :
    shifted ≠ big ∧ colour 76655880555 z = 5 ∧
    (actual (76655880555+1)).head.dir = south ∧ (actual (182552531151+1)).head.dir = south ∧
    colour 76657817799 z = 6 ∧ colour 182555156523 big = 5 ∧
    (actual (76657817799+1)).head.dir = south ∧ (actual (182555156523+1)).head.dir = north :=
  splitTurn r.smallA r.smallB r.smallC r.largeA r.largeB r.largeC
    (by decide) (by decide) (by decide) (by decide)
    r.s4 r.l4 r.l4alt r.gap1 r.gap2 r.gap3

#print axioms saved
#print axioms splitTurn
#print axioms observed
end Gate.Conflict
