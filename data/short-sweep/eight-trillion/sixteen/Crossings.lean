import Changes
/-!
Count the complete sequence of strict threshold crossings after entry.
Outside the one block counted below a change of sign is impossible.
-/
namespace Blank16.Transition
open StripMotion StripGeometry StripMotion.Sixteen
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000


theorem t0 : changes band.v 117 s0 ((-32)+(0):Int)=0 := by decide +kernel

theorem t1 : changes band.v 16 s1 ((-32)+(7):Int)=0 := by decide +kernel

theorem t2 : changes band.v 223 s2 ((-32)+(7):Int)=0 := by decide +kernel

theorem t3 : changes band.v 16 s3 ((-32)+(20):Int)=0 := by decide +kernel

theorem t4 : changes band.v 249 s4 ((-32)+(20):Int)=0 := by decide +kernel

theorem t5 : changes band.v 16 s5 ((-32)+(23):Int)=0 := by decide +kernel

theorem t6 : changes band.v 273 s6 ((-32)+(23):Int)=0 := by decide +kernel

theorem t7 : changes band.v 16 s7 ((-32)+(2):Int)=0 := by decide +kernel

theorem t8 : changes band.v 155 s8 ((-32)+(2):Int)=0 := by decide +kernel

theorem t9 : changes band.v 16 s9 ((-32)+(3):Int)=0 := by decide +kernel

theorem t10 : changes band.v 227 s10 ((-32)+(3):Int)=0 := by decide +kernel

theorem t11 : changes band.v 16 s11 ((-32)+(12):Int)=0 := by decide +kernel

theorem t12 : changes band.v 261 s12 ((-32)+(12):Int)=0 := by decide +kernel

theorem t13 : changes band.v 16 s13 ((-32)+(19):Int)=0 := by decide +kernel

theorem t14 : changes band.v 118 s14 ((-32)+(19):Int)=0 := by decide +kernel

theorem t15 : changes band.v 1 point0 ((-32)+(29):Int)=1 := by decide +kernel

theorem t16 : changes band.v 9 point1 ((-32)+(32):Int)=3 := by decide +kernel

theorem t17 : changes band.v 1 point2 ((-32)+(31):Int)=0 := by decide +kernel

theorem t18 : changes band.v 204 point3 ((-32)+(30):Int)=1 := by decide +kernel

theorem t19 : changes band.v 16 s15 ((-32)+(50):Int)=0 := by decide +kernel

theorem t20 : changes band.v 46 s16 ((-32)+(50):Int)=0 := by decide +kernel

def duration (j : Nat) := ((((117+(j+1)*16)+(223+((j+1)*16+249)))+(((j+1)*16+273)+((j+1)*16+(155+(j+1)*16))))+(((227+(j+1)*16)+(261+((j+1)*16+118)))+((1+(9+1))+(204+((j+1)*16+46)))))
def quantity (j : Nat) := ((((0+(j+1)*0)+(0+((j+1)*0+0)))+(((j+1)*0+0)+((j+1)*0+(0+(j+1)*0))))+(((0+(j+1)*0)+(0+((j+1)*0+0)))+((1+(3+0))+(1+((j+1)*0+0)))))

theorem total : Tally ((-32)+0) ((-32)+52) NW s0 NW s17 duration quantity :=
  (Tally.seq (Tally.seq (Tally.seq (Tally.seq (tally (base:=-32) p0 t0) (tally (base:=-32) p1 t1)) (Tally.seq (tally (base:=-32) p2 t2) (Tally.seq (tally (base:=-32) p3 t3) (tally (base:=-32) p4 t4)))) (Tally.seq (Tally.seq (tally (base:=-32) p5 t5) (tally (base:=-32) p6 t6)) (Tally.seq (tally (base:=-32) p7 t7) (Tally.seq (tally (base:=-32) p8 t8) (tally (base:=-32) p9 t9))))) (Tally.seq (Tally.seq (Tally.seq (tally (base:=-32) p10 t10) (tally (base:=-32) p11 t11)) (Tally.seq (tally (base:=-32) p12 t12) (Tally.seq (tally (base:=-32) p13 t13) (tally (base:=-32) p14 t14)))) (Tally.seq (Tally.seq (tally (base:=-32) p15 t15) (Tally.seq (tally (base:=-32) p16 t16) (tally (base:=-32) p17 t17))) (Tally.seq (tally (base:=-32) p18 t18) (Tally.seq (tally (base:=-32) p19 t19) (tally (base:=-32) p20 t20))))))

theorem block_count (h : Input) :
    crossingCount (core index) (core (index+1)-core index)=5 := by
  have v:=(total index _ (h.aligned index)).2.2
  have p : prior (core index)=(-32)+0 := by
    unfold prior core
    rw [(h.both index).1.count]
    decide +kernel
  rw [count_eq (by decide +kernel),p]
  exact v

theorem only_here (h : Input) (t : Nat) (later : arrival<t) (switch : switchAt t=true) :
    core index≤t ∧ t<core (index+1) ∧ threshold≤t ∧ t≤finalLow+1 := by
  have u:=order index
  rw [first,last] at u
  by_cases early : t<threshold
  · have a:=starts h (t-1) (by omega) (by omega)
    have b:=starts h t (by omega) early
    simp [switchAt,show ¬4*area (t-1)>t-1 by omega,show ¬4*area t>t by omega] at switch
  by_cases late : finalLow+1<t
  · have a:=ends h (t-1) (by omega)
    have b:=ends h t (by omega)
    simp [switchAt,show 4*area (t-1)>t-1 by omega,show 4*area t>t by omega] at switch
  have lastInside:finalLow+1<core (index+1):=by decide +kernel
  omega

theorem northern (h : Input) (y : Nat) (large : 30≤y) :
    clock y < 4*area (clock y) ↔ 4778510≤y := by
  rw [(h.at_height y large).visited]
  unfold clock sites
  rw [show 16*y*y=16*(y*y) by grind,show 4*y*y=4*(y*y) by grind]
  have y2 : 30*y≤y*y:=Nat.mul_le_mul_right _ large
  omega

end Blank16.Transition
#print axioms Blank16.Transition.block_count
#print axioms Blank16.Transition.only_here
#print axioms Blank16.Transition.northern
