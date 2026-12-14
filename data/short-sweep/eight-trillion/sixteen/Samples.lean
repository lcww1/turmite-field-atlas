import Peek
/-! Check the sample clocks directly against the corresponding copy and
partial segment. The assertions cover the pose, old raw read and area. -/
namespace Blank16.SamplePoints
open StripMotion StripGeometry StripMotion.Sixteen

set_option maxHeartbeats 2000000
set_option maxRecDepth 100000

theorem prefix0 : Part s0 NW (fun _=>0) (fun _=>0) := firstPart

theorem prefix1 : Part s1 NW
    (fun _=>0+117)
    (fun _=>0+31) :=
  prefix0.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg0)

theorem prefix2 : Part s2 ⟨true,true⟩
    (fun j=>0+117+(j+1)*16)
    (fun j=>0+31+(j+1)*4) :=
  prefix1.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg1)

theorem prefix3 : Part s3 ⟨true,true⟩
    (fun j=>0+117+(j+1)*16+223)
    (fun j=>0+31+(j+1)*4+59) :=
  prefix2.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg2)

theorem prefix4 : Part s4 SE
    (fun j=>0+117+(j+1)*16+223+(j+1)*16)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4) :=
  prefix3.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg3)

theorem prefix5 : Part s5 SE
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63) :=
  prefix4.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg4)

theorem prefix6 : Part s6 ⟨false,false⟩
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4) :=
  prefix5.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg5)

theorem prefix7 : Part s7 ⟨false,false⟩
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63) :=
  prefix6.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg6)

theorem prefix8 : Part s8 NW
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4) :=
  prefix7.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg7)

theorem prefix9 : Part Measurement.half NW
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16) :=
  prefix8.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg8)

theorem prefix10 : Part s9 NW
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56+99)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16+23) :=
  prefix9.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg9)

theorem prefix11 : Part s10 ⟨true,true⟩
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56+99+(j+1)*16)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16+23+(j+1)*4) :=
  prefix10.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg10)

theorem prefix12 : Part s11 ⟨true,true⟩
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56+99+(j+1)*16+227)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16+23+(j+1)*4+59) :=
  prefix11.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg11)

theorem prefix13 : Part s12 SE
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56+99+(j+1)*16+227+(j+1)*16)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16+23+(j+1)*4+59+(j+1)*4) :=
  prefix12.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg12)

theorem prefix14 : Part s13 SE
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56+99+(j+1)*16+227+(j+1)*16+261)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16+23+(j+1)*4+59+(j+1)*4+67) :=
  prefix13.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg13)

theorem prefix15 : Part s14 ⟨false,false⟩
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56+99+(j+1)*16+227+(j+1)*16+261+(j+1)*16)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16+23+(j+1)*4+59+(j+1)*4+67+(j+1)*4) :=
  prefix14.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg14)

theorem prefix16 : Part s15 ⟨false,false⟩
    (fun j=>0+117+(j+1)*16+223+(j+1)*16+249+(j+1)*16+273+(j+1)*16+56+99+(j+1)*16+227+(j+1)*16+261+(j+1)*16+333)
    (fun j=>0+31+(j+1)*4+59+(j+1)*4+63+(j+1)*4+63+(j+1)*4+16+23+(j+1)*4+59+(j+1)*4+67+(j+1)*4+91) :=
  prefix15.thenDo (Cubic.Tape.checked Blank16.compatible Measurement.seg15)

theorem q124255940 (h : Input) : Sample 124255940 3884 ⟨(-28,32),(0,1)⟩ 0 :=
  h.sample (j:=0) (l:=0) (r:=0) (p:=⟨(-28,32),(0,1)⟩) (a:=0)
    prefix0 Measurement.seg0 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q124257952 (h : Input) : Sample 124257952 4400 ⟨(-30,34),(0,1)⟩ 0 :=
  h.sample (j:=1) (l:=0) (r:=0) (p:=⟨(-28,32),(0,1)⟩) (a:=0)
    prefix0 Measurement.seg0 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q124496900 (h : Input) : Sample 124496900 64748 ⟨(-124,128),(0,1)⟩ 0 :=
  h.sample (j:=48) (l:=0) (r:=0) (p:=⟨(-28,32),(0,1)⟩) (a:=0)
    prefix0 Measurement.seg0 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q134217728 (h : Input) : Sample 134217728 2499258 ⟨(524,790),(0,1)⟩ 1 :=
  h.sample (j:=379) (l:=320) (r:=15) (p:=⟨(2,32),(0,1)⟩) (a:=4)
    prefix10 Measurement.seg10 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q140967172 (h : Input) : Sample 140967172 4188140 ⟨(-1020,1024),(0,1)⟩ 0 :=
  h.sample (j:=496) (l:=0) (r:=0) (p:=⟨(-28,32),(0,1)⟩) (a:=0)
    prefix0 Measurement.seg0 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q1000000000 (h : Input) : Sample 1000000000 218987790 ⟨(-7398,-388),(0,1)⟩ 2 :=
  h.sample (j:=3683) (l:=1739) (r:=10) (p:=⟨(-32,22),(0,1)⟩) (a:=3)
    prefix16 Measurement.seg16 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q10000000000 (h : Input) : Sample 10000000000 2469101190 ⟨(-24846,-19732),(0,-1)⟩ 0 :=
  h.sample (j:=12406) (l:=1265) (r:=6) (p:=⟨(-34,20),(0,-1)⟩) (a:=2)
    prefix16 Measurement.seg16 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q100000000000 (h : Input) : Sample 100000000000 24969453245 ⟨(79008,-1986),(0,-1)⟩ 1 :=
  h.sample (j:=39488) (l:=20241) (r:=0) (p:=⟨(32,2),(0,-1)⟩) (a:=0)
    prefix12 Measurement.seg12 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q1000000000000 (h : Input) : Sample 1000000000000 249970564602 ⟨(-186234,249984),(0,-1)⟩ 3 :=
  h.sample (j:=124977) (l:=15930) (r:=11) (p:=⟨(0,30),(0,-1)⟩) (a:=4)
    prefix1 Measurement.seg1 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q2000000000000 (h : Input) : Sample 2000000000000 499971237726 ⟨(-353542,272812),(0,1)⟩ 2 :=
  h.sample (j:=176755) (l:=156575) (r:=10) (p:=⟨(-32,22),(0,1)⟩) (a:=3)
    prefix16 Measurement.seg16 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem q8000000000000 (h : Input) : Sample 8000000000000 1999973535855 ⟨(-707102,-124830),(0,-1)⟩ 2 :=
  h.sample (j:=353535) (l:=145555) (r:=10) (p:=⟨(-32,20),(0,-1)⟩) (a:=4)
    prefix7 Measurement.seg7 (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def All :=
  Sample 124255940 3884 ⟨(-28,32),(0,1)⟩ 0 ∧
  Sample 124257952 4400 ⟨(-30,34),(0,1)⟩ 0 ∧
  Sample 124496900 64748 ⟨(-124,128),(0,1)⟩ 0 ∧
  Sample 134217728 2499258 ⟨(524,790),(0,1)⟩ 1 ∧
  Sample 140967172 4188140 ⟨(-1020,1024),(0,1)⟩ 0 ∧
  Sample 1000000000 218987790 ⟨(-7398,-388),(0,1)⟩ 2 ∧
  Sample 10000000000 2469101190 ⟨(-24846,-19732),(0,-1)⟩ 0 ∧
  Sample 100000000000 24969453245 ⟨(79008,-1986),(0,-1)⟩ 1 ∧
  Sample 1000000000000 249970564602 ⟨(-186234,249984),(0,-1)⟩ 3 ∧
  Sample 2000000000000 499971237726 ⟨(-353542,272812),(0,1)⟩ 2 ∧
  Sample 8000000000000 1999973535855 ⟨(-707102,-124830),(0,-1)⟩ 2

theorem verified (h : Input) : All :=
  ⟨q124255940 h,
   q124257952 h,
   q124496900 h,
   q134217728 h,
   q140967172 h,
   q1000000000 h,
   q10000000000 h,
   q100000000000 h,
   q1000000000000 h,
   q2000000000000 h,
   q8000000000000 h⟩

end Blank16.SamplePoints
#print axioms Blank16.SamplePoints.verified
