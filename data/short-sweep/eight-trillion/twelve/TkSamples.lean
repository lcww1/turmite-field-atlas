import TkPeek
/-! Check the sample clocks directly against the corresponding copy and
partial segment. The assertions cover the pose, old raw read and area. -/
namespace Blank12.SamplePoints
open StripMotion StripGeometry StripMotion.Twelve

set_option maxHeartbeats 2000000
set_option maxRecDepth 100000

theorem prefix0 : Part s0 NW (fun _=>0) (fun _=>0) := firstPart

theorem prefix1 : Part s1 NW
    (fun _=>0+157)
    (fun _=>0+39) :=
  prefix0.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg0)

theorem prefix2 : Part s2 ⟨true,true⟩
    (fun j=>0+157+(j+1)*16)
    (fun j=>0+39+(j+1)*4) :=
  prefix1.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg1)

theorem prefix3 : Part s3 ⟨true,true⟩
    (fun j=>0+157+(j+1)*16+329)
    (fun j=>0+39+(j+1)*4+83) :=
  prefix2.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg2)

theorem prefix4 : Part s4 SE
    (fun j=>0+157+(j+1)*16+329+(j+1)*16)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4) :=
  prefix3.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg3)

theorem prefix5 : Part s5 SE
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123) :=
  prefix4.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg4)

theorem prefix6 : Part s6 ⟨false,false⟩
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4) :=
  prefix5.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg5)

theorem prefix7 : Part s7 ⟨false,false⟩
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51) :=
  prefix6.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg6)

theorem prefix8 : Part s8 NW
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4) :=
  prefix7.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg7)

theorem prefix9 : Part Measurement.half NW
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44) :=
  prefix8.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg8)

theorem prefix10 : Part s9 NW
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162+171)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44+43) :=
  prefix9.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg9)

theorem prefix11 : Part s10 ⟨true,true⟩
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162+171+(j+1)*16)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44+43+(j+1)*4) :=
  prefix10.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg10)

theorem prefix12 : Part s11 ⟨true,true⟩
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162+171+(j+1)*16+341)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44+43+(j+1)*4+87) :=
  prefix11.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg11)

theorem prefix13 : Part s12 SE
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162+171+(j+1)*16+341+(j+1)*16)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44+43+(j+1)*4+87+(j+1)*4) :=
  prefix12.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg12)

theorem prefix14 : Part s13 SE
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162+171+(j+1)*16+341+(j+1)*16+489)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44+43+(j+1)*4+87+(j+1)*4+123) :=
  prefix13.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg13)

theorem prefix15 : Part s14 ⟨false,false⟩
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162+171+(j+1)*16+341+(j+1)*16+489+(j+1)*16)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44+43+(j+1)*4+87+(j+1)*4+123+(j+1)*4) :=
  prefix14.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg14)

theorem prefix16 : Part s15 ⟨false,false⟩
    (fun j=>0+157+(j+1)*16+329+(j+1)*16+485+(j+1)*16+197+(j+1)*16+162+171+(j+1)*16+341+(j+1)*16+489+(j+1)*16+201)
    (fun j=>0+39+(j+1)*4+83+(j+1)*4+123+(j+1)*4+51+(j+1)*4+44+43+(j+1)*4+87+(j+1)*4+123+(j+1)*4+51) :=
  prefix15.thenDo (Cubic.Tape.checked Blank12.compatible Measurement.seg15)

theorem q17582860 (h : Input) : Sample 17582860 7725 ⟨(-40,44),(0,1)⟩ 0 :=
  h.sample (j:=0) (l:=0) (r:=0) (p:=⟨(-40,44),(0,1)⟩) (a:=0)
    prefix0 Measurement.seg0 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q100000000 (h : Input) : Sample 100000000 20626483 ⟨(-2270,-988),(0,1)⟩ 2 :=
  h.sample (j:=1113) (l:=309) (r:=8) (p:=⟨(-44,2),(0,1)⟩) (a:=3)
    prefix7 Measurement.seg7 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q134217728 (h : Input) : Sample 134217728 29183714 ⟨(-572,2700),(0,-1)⟩ 2 :=
  h.sample (j:=1328) (l:=521) (r:=7) (p:=⟨(0,44),(0,-1)⟩) (a:=3)
    prefix10 Measurement.seg10 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q1000000000 (h : Input) : Sample 1000000000 245662663 ⟨(-7838,-3756),(0,-1)⟩ 0 :=
  h.sample (j:=3896) (l:=1009) (r:=4) (p:=⟨(-46,0),(0,-1)⟩) (a:=2)
    prefix7 Measurement.seg7 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q10000000000 (h : Input) : Sample 10000000000 2495774084 ⟨(-24978,-2678),(0,1)⟩ 3 :=
  h.sample (j:=12467) (l:=5564) (r:=0) (p:=⟨(-44,0),(0,1)⟩) (a:=0)
    prefix7 Measurement.seg7 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q100000000000 (h : Input) : Sample 100000000000 24996125552 ⟨(-79050,-37778),(0,1)⟩ 3 :=
  h.sample (j:=39503) (l:=10307) (r:=0) (p:=⟨(-44,0),(0,1)⟩) (a:=0)
    prefix7 Measurement.seg7 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q1000000000000 (h : Input) : Sample 1000000000000 249997236713 ⟨(13272,-249998),(0,-1)⟩ 1 :=
  h.sample (j:=124977) (l:=59161) (r:=13) (p:=⟨(-38,-44),(0,-1)⟩) (a:=4)
    prefix5 Measurement.seg5 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q2000000000000 (h : Input) : Sample 2000000000000 499997909813 ⟨(-75260,-353552),(0,-1)⟩ 1 :=
  h.sample (j:=176754) (l:=107183) (r:=1) (p:=⟨(-36,-44),(0,-1)⟩) (a:=0)
    prefix5 Measurement.seg5 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q8000000000000 (h : Input) : Sample 8000000000000 2000000207916 ⟨(-707106,-322750),(0,1)⟩ 3 :=
  h.sample (j:=353531) (l:=96078) (r:=0) (p:=⟨(-44,0),(0,1)⟩) (a:=0)
    prefix7 Measurement.seg7 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def All :=
  Sample 17582860 7725 ⟨(-40,44),(0,1)⟩ 0 ∧
  Sample 100000000 20626483 ⟨(-2270,-988),(0,1)⟩ 2 ∧
  Sample 134217728 29183714 ⟨(-572,2700),(0,-1)⟩ 2 ∧
  Sample 1000000000 245662663 ⟨(-7838,-3756),(0,-1)⟩ 0 ∧
  Sample 10000000000 2495774084 ⟨(-24978,-2678),(0,1)⟩ 3 ∧
  Sample 100000000000 24996125552 ⟨(-79050,-37778),(0,1)⟩ 3 ∧
  Sample 1000000000000 249997236713 ⟨(13272,-249998),(0,-1)⟩ 1 ∧
  Sample 2000000000000 499997909813 ⟨(-75260,-353552),(0,-1)⟩ 1 ∧
  Sample 8000000000000 2000000207916 ⟨(-707106,-322750),(0,1)⟩ 3

theorem verified (h : Input) : All :=
  ⟨q17582860 h,
   q100000000 h,
   q134217728 h,
   q1000000000 h,
   q10000000000 h,
   q100000000000 h,
   q1000000000000 h,
   q2000000000000 h,
   q8000000000000 h⟩

end Blank12.SamplePoints
#print axioms Blank12.SamplePoints.verified
