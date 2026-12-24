import West
/- Bounded memory with explicit overflow rejection. Each entry holds the
   current digit of one cell. No shortcut or reflection is used. -/
namespace Replay
open West
def inside (p : Pose) : Prop :=
  -64≤p.1 ∧ p.1<64 ∧ -64≤p.2.1 ∧ p.2.1<64
instance (p : Pose) : Decidable (inside p) := by unfold inside;infer_instance
def index (p : Pose) := (p.2.1+64).toNat*128 + (p.1+64).toNat
def blank : Array Nat := Array.replicate 16384 0
def clock : Nat := 388971120
def first : Nat := 388970720

-- The first twelve consecutive long trips must close exactly at fuel exhaustion.
-- len is the current unfinished trip length. last counts preceding long trips.
def scan : Nat → Pose → Array Nat → Nat → Nat → Bool
  | 0,p,_,len,last => p==(0,0,0) && len==0 && last==12
  | n+1,p,a,len,last =>
    if last≥12 then false else
    if inside p then
      let j := index p
      let c := a.getD j 0
      let q := nextPose p c
      let b := a.setIfInBounds j ((c+1)%10)
      if q=(0,0,0) then
        scan n q b 0 (if 4<len+1 then last+1 else 0)
      else scan n q b (len+1) last
    else false
end Replay
