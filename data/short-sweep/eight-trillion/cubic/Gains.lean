import Metered
/-!
Split the original ninth segment at its first visit to the next row.
All 980 reference steps are rechecked, including the upper bound on
the height before each checkpoint.
-/
namespace Cubic.Measurement
open StripMotion StripGeometry StripMotion.East
set_option maxRecDepth 100000
set_option maxHeartbeats 24000000

def half : Packed := ⟨⟨(-9,11),(0,1)⟩,
  0x48048048048048168001d6ed6ed6ed6ed72a0007f6db6db6db6c066000ae00000000000000b402b8000000000000095001e000000000000033000780000000000000cc00ae000000000000035402b80000000000000d5001e000000000000033000780000000000000cc00ae000000000000035402b80000000000000d5001e000000000000033000780000000000000cc00ae000000000000035402b80000000000000d5001e000000000000033000780000000000000cc00afdb6db6db6db6dbc202b6d6ed6dbb5bb5bb08012480480012012012000000000000000000000⟩

theorem seg0 : Tape.check band (.fixed NW) 11 s0 s1 45 7=true :=
  by decide +kernel
theorem seg1 : Tape.check band (.horizontal true true) 11 s1 s2 24 4=true :=
  by decide +kernel
theorem seg2 : Tape.check band (.fixed ⟨true,true⟩) 11 s2 s3 61 11=true :=
  by decide +kernel
theorem seg3 : Tape.check band (.vertical true false) 11 s3 s4 24 4=true :=
  by decide +kernel
theorem seg4 : Tape.check band (.fixed SE) 11 s4 s5 129 23=true :=
  by decide +kernel
theorem seg5 : Tape.check band (.horizontal false false) 11 s5 s6 24 4=true :=
  by decide +kernel
theorem seg6 : Tape.check band (.fixed ⟨false,false⟩) 11 s6 s7 73 13=true :=
  by decide +kernel
theorem seg7 : Tape.check band (.vertical false true) 11 s7 s8 24 4=true :=
  by decide +kernel
theorem seg8 : Tape.check band (.fixed NW) 11 s8 half 50 12=true :=
  by decide +kernel
theorem seg9 : Tape.check band (.fixed NW) 12 half s9 67 11=true :=
  by decide +kernel
theorem seg10 : Tape.check band (.horizontal true true) 12 s9 s10 24 4=true :=
  by decide +kernel
theorem seg11 : Tape.check band (.fixed ⟨true,true⟩) 12 s10 s11 81 15=true :=
  by decide +kernel
theorem seg12 : Tape.check band (.vertical true false) 12 s11 s12 24 4=true :=
  by decide +kernel
theorem seg13 : Tape.check band (.fixed SE) 12 s12 s13 133 23=true :=
  by decide +kernel
theorem seg14 : Tape.check band (.horizontal false false) 12 s13 s14 24 4=true :=
  by decide +kernel
theorem seg15 : Tape.check band (.fixed ⟨false,false⟩) 12 s14 s15 93 17=true :=
  by decide +kernel
theorem seg16 : Tape.check band (.vertical false true) 12 s15 s16 24 4=true :=
  by decide +kernel
theorem seg17 : Tape.check band (.fixed NW) 12 s16 s17 56 12=true :=
  by decide +kernel
def firstTime (j : Nat) := 45+(j+1)*24+61+(j+1)*24+129+(j+1)*24+73+(j+1)*24+50
def firstGain (j : Nat) := 7+(j+1)*4+11+(j+1)*4+23+(j+1)*4+13+(j+1)*4+12
theorem first {w : Word} (ok : Compatible w) :
    Meter layout band.P w.cyclic 11 NW (s0.inflate panel)
      NW (half.inflate panel) firstTime firstGain :=
  (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Tape.checked ok seg0) (Tape.checked ok seg1)) (Tape.checked ok seg2)) (Tape.checked ok seg3)) (Tape.checked ok seg4)) (Tape.checked ok seg5)) (Tape.checked ok seg6)) (Tape.checked ok seg7)) (Tape.checked ok seg8))

def secondTime (j : Nat) := 67+(j+1)*24+81+(j+1)*24+133+(j+1)*24+93+(j+1)*24+56
def secondGain (j : Nat) := 11+(j+1)*4+15+(j+1)*4+23+(j+1)*4+17+(j+1)*4+12
theorem second {w : Word} (ok : Compatible w) :
    Meter layout band.P w.cyclic 12 NW (half.inflate panel)
      NW (s17.inflate panel) secondTime secondGain :=
  (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Meter.seq (Tape.checked ok seg9) (Tape.checked ok seg10)) (Tape.checked ok seg11)) (Tape.checked ok seg12)) (Tape.checked ok seg13)) (Tape.checked ok seg14)) (Tape.checked ok seg15)) (Tape.checked ok seg16)) (Tape.checked ok seg17))

end Cubic.Measurement
#print axioms Cubic.Measurement.first
#print axioms Cubic.Measurement.second
