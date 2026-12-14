import TkChanges
/-!
Count the complete sequence of strict threshold crossings after entry.
Outside the one block counted below a change of sign is impossible.
-/
namespace Blank12.Transition
open StripMotion StripGeometry StripMotion.Twelve
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000


theorem t0 : changes band.v 157 s0 ((-40)+(0):Int)=0 := by decide +kernel

theorem t1 : changes band.v 16 s1 ((-40)+(-1):Int)=0 := by decide +kernel

theorem t2 : changes band.v 329 s2 ((-40)+(-1):Int)=0 := by decide +kernel

theorem t3 : changes band.v 16 s3 ((-40)+(2):Int)=0 := by decide +kernel

theorem t4 : changes band.v 485 s4 ((-40)+(2):Int)=0 := by decide +kernel

theorem t5 : changes band.v 16 s5 ((-40)+(9):Int)=0 := by decide +kernel

theorem t6 : changes band.v 197 s6 ((-40)+(9):Int)=0 := by decide +kernel

theorem t7 : changes band.v 16 s7 ((-40)+(16):Int)=0 := by decide +kernel

theorem t8 : changes band.v 333 s8 ((-40)+(16):Int)=0 := by decide +kernel

theorem t9 : changes band.v 16 s9 ((-40)+(31):Int)=0 := by decide +kernel

theorem t10 : changes band.v 170 s10 ((-40)+(31):Int)=0 := by decide +kernel

theorem t11 : changes band.v 1 point0 ((-40)+(37):Int)=1 := by decide +kernel

theorem t12 : changes band.v 170 point1 ((-40)+(40):Int)=43 := by decide +kernel

theorem t13 : changes band.v 16 s11 ((-40)+(38):Int)=4 := by decide +kernel

theorem t14 : changes band.v 489 s12 ((-40)+(38):Int)=95 := by decide +kernel

theorem t15 : changes band.v 16 s13 ((-40)+(41):Int)=2 := by decide +kernel

theorem t16 : changes band.v 129 s14 ((-40)+(41):Int)=7 := by decide +kernel

theorem t17 : changes band.v 1 point2 ((-40)+(36):Int)=0 := by decide +kernel

theorem t18 : changes band.v 71 point3 ((-40)+(39):Int)=1 := by decide +kernel

theorem t19 : changes band.v 16 s15 ((-40)+(44):Int)=0 := by decide +kernel

theorem t20 : changes band.v 168 s16 ((-40)+(44):Int)=0 := by decide +kernel

def duration (j : Nat) := ((((157+(j+1)*16)+(329+((j+1)*16+485)))+(((j+1)*16+197)+((j+1)*16+(333+(j+1)*16))))+(((170+1)+(170+((j+1)*16+489)))+(((j+1)*16+(129+1))+(71+((j+1)*16+168)))))
def quantity (j : Nat) := ((((0+(j+1)*0)+(0+((j+1)*0+0)))+(((j+1)*0+0)+((j+1)*0+(0+(j+1)*0))))+(((0+1)+(43+((j+1)*4+95)))+(((j+1)*2+(7+0))+(1+((j+1)*0+0)))))

theorem total : Tally ((-40)+0) ((-40)+52) NW s0 NW s17 duration quantity :=
  (Tally.seq (Tally.seq (Tally.seq (Tally.seq (tally (base:=-40) p0 t0) (tally (base:=-40) p1 t1)) (Tally.seq (tally (base:=-40) p2 t2) (Tally.seq (tally (base:=-40) p3 t3) (tally (base:=-40) p4 t4)))) (Tally.seq (Tally.seq (tally (base:=-40) p5 t5) (tally (base:=-40) p6 t6)) (Tally.seq (tally (base:=-40) p7 t7) (Tally.seq (tally (base:=-40) p8 t8) (tally (base:=-40) p9 t9))))) (Tally.seq (Tally.seq (Tally.seq (tally (base:=-40) p10 t10) (tally (base:=-40) p11 t11)) (Tally.seq (tally (base:=-40) p12 t12) (Tally.seq (tally (base:=-40) p13 t13) (tally (base:=-40) p14 t14)))) (Tally.seq (Tally.seq (tally (base:=-40) p15 t15) (Tally.seq (tally (base:=-40) p16 t16) (tally (base:=-40) p17 t17))) (Tally.seq (tally (base:=-40) p18 t18) (Tally.seq (tally (base:=-40) p19 t19) (tally (base:=-40) p20 t20))))))

theorem block_count (h : Input) :
    crossingCount (core index) (core (index+1)-core index)=2025375 := by
  have v:=(total index _ (h.aligned index)).2.2
  have p : prior (core index)=(-40)+0 := by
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

theorem northern (h : Input) (y : Nat) (large : 40≤y) :
    clock y < 4*area (clock y) ↔ 675120≤y := by
  rw [(h.at_height y large).visited]
  unfold clock sites
  rw [show 16*y*y=16*(y*y) by grind,show 4*y*y=4*(y*y) by grind]
  have y2 : 40*y≤y*y:=Nat.mul_le_mul_right _ large
  omega

end Blank12.Transition
#print axioms Blank12.Transition.block_count
#print axioms Blank12.Transition.only_here
#print axioms Blank12.Transition.northern
