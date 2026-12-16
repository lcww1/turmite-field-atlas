import Edges5

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
/-- The 18 intervals of constant inclusive bounding box. -/
def rectangle (n time : Nat) : Walls :=
  if time < tick n 1809 48 then wall0 else
  if time < tick n 3241 88 then wall1 else
  if time < tick n 3398 88 then wall2 else
  if time < tick n 5195 136 then wall3 else
  if time < tick n 6235 160 then wall4 else
  if time < tick n 6392 160 then wall5 else
  if time < tick n 8217 208 then wall6 else
  if time < tick n 9665 248 then wall7 else
  if time < tick n 9822 248 then wall8 else
  if time < tick n 11635 296 then wall9 else
  if time < tick n 12683 320 then wall10 else
  if time < tick n 12840 320 then wall11 else
  if time < tick n 14681 368 then wall12 else
  if time < tick n 16145 408 then wall13 else
  if time < tick n 16302 408 then wall14 else
  if time < tick n 18131 456 then wall15 else
  if time < tick n 19187 480 then wall16 else
  wall17

theorem rectangleLaw (n time : Nat) (large : 4≤n)
    (lo : clock n ≤ time) (hi : time < clock (n+1)) :
    (rectangle n time).exactAt n time := by
  have a0 : tick n 0 0 ≤ time := by simpa [tick] using lo
  have stop : time < tick n 19344 480 := by rw [nextTime] at hi;exact hi
  unfold rectangle
  by_cases b0 : time<tick n 1809 48
  · rw [ite_eq_left b0]
    exact range0 n time large a0 b0
  rw [ite_eq_right b0]
  have a1:=Nat.le_of_not_gt b0
  by_cases b1 : time<tick n 3241 88
  · rw [ite_eq_left b1]
    exact range1 n time large a1 b1
  rw [ite_eq_right b1]
  have a2:=Nat.le_of_not_gt b1
  by_cases b2 : time<tick n 3398 88
  · rw [ite_eq_left b2]
    exact range2 n time large a2 b2
  rw [ite_eq_right b2]
  have a3:=Nat.le_of_not_gt b2
  by_cases b3 : time<tick n 5195 136
  · rw [ite_eq_left b3]
    exact range3 n time large a3 b3
  rw [ite_eq_right b3]
  have a4:=Nat.le_of_not_gt b3
  by_cases b4 : time<tick n 6235 160
  · rw [ite_eq_left b4]
    exact range4 n time large a4 b4
  rw [ite_eq_right b4]
  have a5:=Nat.le_of_not_gt b4
  by_cases b5 : time<tick n 6392 160
  · rw [ite_eq_left b5]
    exact range5 n time large a5 b5
  rw [ite_eq_right b5]
  have a6:=Nat.le_of_not_gt b5
  by_cases b6 : time<tick n 8217 208
  · rw [ite_eq_left b6]
    exact range6 n time large a6 b6
  rw [ite_eq_right b6]
  have a7:=Nat.le_of_not_gt b6
  by_cases b7 : time<tick n 9665 248
  · rw [ite_eq_left b7]
    exact range7 n time large a7 b7
  rw [ite_eq_right b7]
  have a8:=Nat.le_of_not_gt b7
  by_cases b8 : time<tick n 9822 248
  · rw [ite_eq_left b8]
    exact range8 n time large a8 b8
  rw [ite_eq_right b8]
  have a9:=Nat.le_of_not_gt b8
  by_cases b9 : time<tick n 11635 296
  · rw [ite_eq_left b9]
    exact range9 n time large a9 b9
  rw [ite_eq_right b9]
  have a10:=Nat.le_of_not_gt b9
  by_cases b10 : time<tick n 12683 320
  · rw [ite_eq_left b10]
    exact range10 n time large a10 b10
  rw [ite_eq_right b10]
  have a11:=Nat.le_of_not_gt b10
  by_cases b11 : time<tick n 12840 320
  · rw [ite_eq_left b11]
    exact range11 n time large a11 b11
  rw [ite_eq_right b11]
  have a12:=Nat.le_of_not_gt b11
  by_cases b12 : time<tick n 14681 368
  · rw [ite_eq_left b12]
    exact range12 n time large a12 b12
  rw [ite_eq_right b12]
  have a13:=Nat.le_of_not_gt b12
  by_cases b13 : time<tick n 16145 408
  · rw [ite_eq_left b13]
    exact range13 n time large a13 b13
  rw [ite_eq_right b13]
  have a14:=Nat.le_of_not_gt b13
  by_cases b14 : time<tick n 16302 408
  · rw [ite_eq_left b14]
    exact range14 n time large a14 b14
  rw [ite_eq_right b14]
  have a15:=Nat.le_of_not_gt b14
  by_cases b15 : time<tick n 18131 456
  · rw [ite_eq_left b15]
    exact range15 n time large a15 b15
  rw [ite_eq_right b15]
  have a16:=Nat.le_of_not_gt b15
  by_cases b16 : time<tick n 19187 480
  · rw [ite_eq_left b16]
    exact range16 n time large a16 b16
  rw [ite_eq_right b16]
  have a17:=Nat.le_of_not_gt b16
  exact range17 n time large a17 stop
end StripMotion.Triangle
#print axioms StripMotion.Triangle.rectangleLaw
