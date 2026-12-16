import DScheme
/-!
# Finite certificates for both complete arithmetic progressions

Transparent data from graph.json and pieces.csv. Every path, ordered port
list, shift, colour condition and cost is checked by kernel reduction.
-/
namespace Diagonal
open Dir

set_option maxRecDepth 4096
set_option maxHeartbeats 20000000

def row0 : Layer := [
  .more ⟨⟨0,0,S⟩,false⟩ false (.more ⟨⟨0,0,S⟩,false⟩ false (.more ⟨⟨0,1,S⟩,false⟩ false (.halt ⟨⟨0,-2,S⟩,false⟩)))]

theorem ground_ok : rowOK 0 row0 = true := by decide +kernel
theorem ground_port : Frame.ports ⟨0,0,0⟩ (below row0) = [(origin,endpoint)] := by decide +kernel
theorem ground_line : Frame.row ⟨0,0,0⟩ (entries row0) = [(0,false),(0,false),(1,false)] := by decide +kernel

def row1 : Layer := [
  .more ⟨⟨1,1,E⟩,false⟩ false (.last ⟨⟨1,0,W⟩,false⟩ false),
  .more ⟨⟨1,1,E⟩,false⟩ false (.more ⟨⟨1,1,W⟩,false⟩ true (.last ⟨⟨1,1,W⟩,false⟩ false)),
  .more ⟨⟨1,2,E⟩,false⟩ false (.more ⟨⟨1,1,W⟩,false⟩ true (.more ⟨⟨1,0,W⟩,false⟩ true (.last ⟨⟨1,-2,W⟩,false⟩ false)))]

def row2 : Layer := [
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .last ⟨⟨2,2,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,0,N⟩,false⟩ true (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,2,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,0,S⟩,false⟩ false (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.last ⟨⟨2,-1,S⟩,false⟩ true)))))))))]

def row3 : Layer := [
  .last ⟨⟨3,2,E⟩,false⟩ true,
  .last ⟨⟨3,2,E⟩,false⟩ true,
  .last ⟨⟨3,1,E⟩,false⟩ true,
  .more ⟨⟨3,2,E⟩,false⟩ false (.last ⟨⟨3,2,W⟩,false⟩ false),
  .more ⟨⟨3,3,E⟩,false⟩ false (.last ⟨⟨3,-1,W⟩,false⟩ false),
  .last ⟨⟨3,0,E⟩,false⟩ true,
  .last ⟨⟨3,1,E⟩,false⟩ true,
  .more ⟨⟨3,2,E⟩,false⟩ false (.last ⟨⟨3,-2,W⟩,false⟩ false),
  .more ⟨⟨3,-1,E⟩,false⟩ false (.last ⟨⟨3,-2,W⟩,false⟩ false),
  .last ⟨⟨3,-1,E⟩,false⟩ true,
  .more ⟨⟨3,0,E⟩,false⟩ false (.last ⟨⟨3,-1,W⟩,false⟩ false)]

def row4 : Layer := [
  .more ⟨⟨4,2,N⟩,false⟩ true (.last ⟨⟨4,3,S⟩,false⟩ true),
  .more ⟨⟨4,3,N⟩,false⟩ true (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.last ⟨⟨4,0,S⟩,false⟩ true)))),
  .more ⟨⟨4,2,N⟩,false⟩ true (.more ⟨⟨4,3,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.last ⟨⟨4,-1,S⟩,false⟩ true)))),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false]

def row5 : Layer := [
  .last ⟨⟨5,3,E⟩,false⟩ true,
  .last ⟨⟨5,4,E⟩,false⟩ true,
  .more ⟨⟨5,5,E⟩,false⟩ false (.more ⟨⟨5,0,W⟩,false⟩ true (.last ⟨⟨5,-1,W⟩,false⟩ false)),
  .more ⟨⟨5,0,E⟩,false⟩ false (.last ⟨⟨5,-1,W⟩,false⟩ false),
  .last ⟨⟨5,0,E⟩,false⟩ true,
  .more ⟨⟨5,3,E⟩,false⟩ false (.last ⟨⟨5,3,W⟩,false⟩ false),
  .more ⟨⟨5,4,E⟩,false⟩ false (.more ⟨⟨5,-1,W⟩,false⟩ true (.last ⟨⟨5,-2,W⟩,false⟩ false)),
  .more ⟨⟨5,-1,E⟩,false⟩ false (.last ⟨⟨5,-2,W⟩,false⟩ false),
  .last ⟨⟨5,-1,E⟩,false⟩ true]

def row6 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,2,S⟩,false⟩ false (.last ⟨⟨6,1,S⟩,false⟩ true))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .more ⟨⟨6,3,N⟩,false⟩ true (.last ⟨⟨6,4,S⟩,false⟩ true),
  .more ⟨⟨6,4,N⟩,false⟩ true (.more ⟨⟨6,5,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true))),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,-1,N⟩,false⟩ false]

def row7 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .more ⟨⟨7,7,E⟩,false⟩ false (.last ⟨⟨7,2,W⟩,false⟩ false),
  .more ⟨⟨7,3,E⟩,false⟩ false (.more ⟨⟨7,2,W⟩,false⟩ true (.last ⟨⟨7,1,W⟩,false⟩ false)),
  .last ⟨⟨7,4,E⟩,false⟩ true,
  .last ⟨⟨7,5,E⟩,false⟩ true,
  .more ⟨⟨7,6,E⟩,false⟩ false (.more ⟨⟨7,5,W⟩,false⟩ true (.last ⟨⟨7,1,W⟩,false⟩ false)),
  .more ⟨⟨7,2,E⟩,false⟩ false (.more ⟨⟨7,1,W⟩,false⟩ true (.last ⟨⟨7,0,W⟩,false⟩ false))]

def row8 : Layer := [
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,3,S⟩,false⟩ false (.last ⟨⟨8,3,S⟩,false⟩ true)),
  .last ⟨⟨8,3,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .more ⟨⟨8,6,N⟩,false⟩ true (.last ⟨⟨8,6,S⟩,false⟩ true),
  .more ⟨⟨8,5,N⟩,false⟩ true (.more ⟨⟨8,2,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)),
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .last ⟨⟨8,1,N⟩,false⟩ false]

def row9 : Layer := [
  .more ⟨⟨9,8,E⟩,false⟩ false (.more ⟨⟨9,7,W⟩,false⟩ true (.more ⟨⟨9,4,W⟩,false⟩ true (.last ⟨⟨9,3,W⟩,false⟩ false))),
  .more ⟨⟨9,4,E⟩,false⟩ false (.last ⟨⟨9,3,W⟩,false⟩ false),
  .more ⟨⟨9,7,E⟩,false⟩ false (.last ⟨⟨9,6,W⟩,false⟩ false),
  .more ⟨⟨9,6,E⟩,false⟩ false (.more ⟨⟨9,5,W⟩,false⟩ true (.more ⟨⟨9,4,W⟩,false⟩ true (.more ⟨⟨9,4,W⟩,false⟩ true (.more ⟨⟨9,3,W⟩,false⟩ true (.last ⟨⟨9,2,W⟩,false⟩ false))))),
  .more ⟨⟨9,3,E⟩,false⟩ false (.last ⟨⟨9,2,W⟩,false⟩ false)]

def row10 : Layer := [
  .last ⟨⟨10,8,N⟩,false⟩ false,
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,5,S⟩,false⟩ true),
  .last ⟨⟨10,4,N⟩,false⟩ false,
  .last ⟨⟨10,4,N⟩,false⟩ false,
  .last ⟨⟨10,7,N⟩,false⟩ false,
  .last ⟨⟨10,6,N⟩,false⟩ false,
  .last ⟨⟨10,5,N⟩,false⟩ false,
  .more ⟨⟨10,4,N⟩,false⟩ true (.more ⟨⟨10,4,S⟩,false⟩ false (.last ⟨⟨10,5,S⟩,false⟩ true)),
  .more ⟨⟨10,4,N⟩,false⟩ true (.last ⟨⟨10,4,S⟩,false⟩ true),
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false]

def row11 : Layer := [
  .more ⟨⟨11,8,E⟩,false⟩ false (.more ⟨⟨11,7,W⟩,false⟩ true (.more ⟨⟨11,6,W⟩,false⟩ true (.last ⟨⟨11,5,W⟩,false⟩ false))),
  .more ⟨⟨11,5,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false),
  .last ⟨⟨11,5,E⟩,false⟩ true,
  .more ⟨⟨11,5,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false)]

def row12 : Layer := [
  .last ⟨⟨12,8,N⟩,false⟩ false,
  .more ⟨⟨12,7,N⟩,false⟩ true (.more ⟨⟨12,7,S⟩,false⟩ false (.last ⟨⟨12,7,S⟩,false⟩ true)),
  .last ⟨⟨12,6,N⟩,false⟩ false,
  .last ⟨⟨12,5,N⟩,false⟩ false,
  .last ⟨⟨12,5,N⟩,false⟩ false]

def row13 : Layer := [
  .more ⟨⟨13,8,E⟩,false⟩ false (.last ⟨⟨13,7,W⟩,false⟩ false),
  .more ⟨⟨13,8,E⟩,false⟩ false (.last ⟨⟨13,7,W⟩,false⟩ false)]

def row14 : Layer := [
  .last ⟨⟨14,8,N⟩,false⟩ false,
  .last ⟨⟨14,8,N⟩,false⟩ false]

/-- Edge IDs 0, 1, 2, 4, 5, 8, 9, 11, 12, 13, 14, 15, 16, 17, 18. -/
def finite168 : Single where
  floorRow := row0
  rest := [row1, row2, row3, row4, row5, row6, row7, row8, row9, row10, row11, row12, row13, row14]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  rest_ok := by decide +kernel

theorem value168 : finite168.period=168 := by decide +kernel

def row15 : Layer := [
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .last ⟨⟨2,2,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,0,N⟩,false⟩ true (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,0,S⟩,false⟩ false (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.last ⟨⟨2,-1,S⟩,false⟩ true)))))))]

def row16 : Layer := [
  .last ⟨⟨3,2,E⟩,false⟩ true,
  .more ⟨⟨3,2,E⟩,false⟩ false (.more ⟨⟨3,1,W⟩,false⟩ true (.last ⟨⟨3,2,W⟩,false⟩ false)),
  .more ⟨⟨3,1,E⟩,false⟩ false (.more ⟨⟨3,0,W⟩,false⟩ true (.last ⟨⟨3,-1,W⟩,false⟩ false)),
  .more ⟨⟨3,0,E⟩,false⟩ false (.last ⟨⟨3,-1,W⟩,false⟩ false),
  .last ⟨⟨3,0,E⟩,false⟩ true,
  .more ⟨⟨3,1,E⟩,false⟩ false (.last ⟨⟨3,1,W⟩,false⟩ false),
  .more ⟨⟨3,2,E⟩,false⟩ false (.more ⟨⟨3,-1,W⟩,false⟩ true (.last ⟨⟨3,-2,W⟩,false⟩ false)),
  .more ⟨⟨3,-1,E⟩,false⟩ false (.last ⟨⟨3,-2,W⟩,false⟩ false),
  .last ⟨⟨3,-1,E⟩,false⟩ true]

def row17 : Layer := [
  .last ⟨⟨4,2,N⟩,false⟩ false,
  .more ⟨⟨4,1,N⟩,false⟩ true (.last ⟨⟨4,3,S⟩,false⟩ true),
  .last ⟨⟨4,1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false,
  .more ⟨⟨4,1,N⟩,false⟩ true (.last ⟨⟨4,2,S⟩,false⟩ true),
  .more ⟨⟨4,2,N⟩,false⟩ true (.last ⟨⟨4,0,S⟩,false⟩ true),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,-1,N⟩,false⟩ false]

def row18 : Layer := [
  .more ⟨⟨5,2,E⟩,false⟩ false (.last ⟨⟨5,3,W⟩,false⟩ false),
  .last ⟨⟨5,2,E⟩,false⟩ true,
  .more ⟨⟨5,3,E⟩,false⟩ false (.more ⟨⟨5,3,W⟩,false⟩ true (.last ⟨⟨5,0,W⟩,false⟩ false))]

def row19 : Layer := [
  .more ⟨⟨6,2,N⟩,false⟩ true (.more ⟨⟨6,3,S⟩,false⟩ false (.last ⟨⟨6,4,S⟩,false⟩ true)),
  .more ⟨⟨6,3,N⟩,false⟩ true (.last ⟨⟨6,4,S⟩,false⟩ true),
  .more ⟨⟨6,3,N⟩,false⟩ true (.more ⟨⟨6,4,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.more ⟨⟨6,2,S⟩,false⟩ false (.more ⟨⟨6,3,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.last ⟨⟨6,1,S⟩,false⟩ true))))))))]

def row20 : Layer := [
  .last ⟨⟨7,3,E⟩,false⟩ true,
  .last ⟨⟨7,4,E⟩,false⟩ true,
  .last ⟨⟨7,4,E⟩,false⟩ true,
  .more ⟨⟨7,4,E⟩,false⟩ false (.last ⟨⟨7,4,W⟩,false⟩ false),
  .more ⟨⟨7,5,E⟩,false⟩ false (.last ⟨⟨7,1,W⟩,false⟩ false),
  .last ⟨⟨7,2,E⟩,false⟩ true,
  .last ⟨⟨7,3,E⟩,false⟩ true,
  .more ⟨⟨7,4,E⟩,false⟩ false (.last ⟨⟨7,0,W⟩,false⟩ false),
  .more ⟨⟨7,1,E⟩,false⟩ false (.last ⟨⟨7,0,W⟩,false⟩ false),
  .last ⟨⟨7,1,E⟩,false⟩ true,
  .more ⟨⟨7,2,E⟩,false⟩ false (.last ⟨⟨7,1,W⟩,false⟩ false)]

def row21 : Layer := [
  .more ⟨⟨8,4,N⟩,false⟩ true (.last ⟨⟨8,5,S⟩,false⟩ true),
  .more ⟨⟨8,5,N⟩,false⟩ true (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)))),
  .more ⟨⟨8,4,N⟩,false⟩ true (.more ⟨⟨8,5,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.last ⟨⟨8,1,S⟩,false⟩ true)))),
  .last ⟨⟨8,1,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false]

def row22 : Layer := [
  .last ⟨⟨9,5,E⟩,false⟩ true,
  .last ⟨⟨9,6,E⟩,false⟩ true,
  .more ⟨⟨9,7,E⟩,false⟩ false (.more ⟨⟨9,2,W⟩,false⟩ true (.last ⟨⟨9,1,W⟩,false⟩ false)),
  .more ⟨⟨9,2,E⟩,false⟩ false (.last ⟨⟨9,1,W⟩,false⟩ false),
  .last ⟨⟨9,2,E⟩,false⟩ true,
  .more ⟨⟨9,5,E⟩,false⟩ false (.last ⟨⟨9,5,W⟩,false⟩ false),
  .more ⟨⟨9,6,E⟩,false⟩ false (.more ⟨⟨9,1,W⟩,false⟩ true (.last ⟨⟨9,0,W⟩,false⟩ false)),
  .more ⟨⟨9,1,E⟩,false⟩ false (.last ⟨⟨9,0,W⟩,false⟩ false),
  .last ⟨⟨9,1,E⟩,false⟩ true]

def row23 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,4,S⟩,false⟩ false (.last ⟨⟨10,3,S⟩,false⟩ true))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .more ⟨⟨10,5,N⟩,false⟩ true (.last ⟨⟨10,6,S⟩,false⟩ true),
  .more ⟨⟨10,6,N⟩,false⟩ true (.more ⟨⟨10,7,S⟩,false⟩ false (.more ⟨⟨10,3,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true))),
  .last ⟨⟨10,1,N⟩,false⟩ false,
  .last ⟨⟨10,1,N⟩,false⟩ false]

def row24 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .more ⟨⟨11,9,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false),
  .more ⟨⟨11,5,E⟩,false⟩ false (.more ⟨⟨11,4,W⟩,false⟩ true (.last ⟨⟨11,3,W⟩,false⟩ false)),
  .last ⟨⟨11,6,E⟩,false⟩ true,
  .last ⟨⟨11,7,E⟩,false⟩ true,
  .more ⟨⟨11,8,E⟩,false⟩ false (.more ⟨⟨11,7,W⟩,false⟩ true (.last ⟨⟨11,3,W⟩,false⟩ false)),
  .more ⟨⟨11,4,E⟩,false⟩ false (.more ⟨⟨11,3,W⟩,false⟩ true (.last ⟨⟨11,2,W⟩,false⟩ false))]

def row25 : Layer := [
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,5,S⟩,false⟩ false (.last ⟨⟨12,5,S⟩,false⟩ true)),
  .last ⟨⟨12,5,N⟩,false⟩ false,
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .more ⟨⟨12,8,N⟩,false⟩ true (.last ⟨⟨12,8,S⟩,false⟩ true),
  .more ⟨⟨12,7,N⟩,false⟩ true (.more ⟨⟨12,4,S⟩,false⟩ false (.last ⟨⟨12,4,S⟩,false⟩ true)),
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .last ⟨⟨12,3,N⟩,false⟩ false]

def row26 : Layer := [
  .more ⟨⟨13,10,E⟩,false⟩ false (.more ⟨⟨13,9,W⟩,false⟩ true (.more ⟨⟨13,6,W⟩,false⟩ true (.last ⟨⟨13,5,W⟩,false⟩ false))),
  .more ⟨⟨13,6,E⟩,false⟩ false (.last ⟨⟨13,5,W⟩,false⟩ false),
  .more ⟨⟨13,9,E⟩,false⟩ false (.last ⟨⟨13,8,W⟩,false⟩ false),
  .more ⟨⟨13,8,E⟩,false⟩ false (.more ⟨⟨13,7,W⟩,false⟩ true (.more ⟨⟨13,6,W⟩,false⟩ true (.more ⟨⟨13,6,W⟩,false⟩ true (.more ⟨⟨13,5,W⟩,false⟩ true (.last ⟨⟨13,4,W⟩,false⟩ false))))),
  .more ⟨⟨13,5,E⟩,false⟩ false (.last ⟨⟨13,4,W⟩,false⟩ false)]

def row27 : Layer := [
  .last ⟨⟨14,10,N⟩,false⟩ false,
  .more ⟨⟨14,9,N⟩,false⟩ true (.last ⟨⟨14,7,S⟩,false⟩ true),
  .last ⟨⟨14,6,N⟩,false⟩ false,
  .last ⟨⟨14,6,N⟩,false⟩ false,
  .last ⟨⟨14,9,N⟩,false⟩ false,
  .last ⟨⟨14,8,N⟩,false⟩ false,
  .last ⟨⟨14,7,N⟩,false⟩ false,
  .more ⟨⟨14,6,N⟩,false⟩ true (.more ⟨⟨14,6,S⟩,false⟩ false (.last ⟨⟨14,7,S⟩,false⟩ true)),
  .more ⟨⟨14,6,N⟩,false⟩ true (.last ⟨⟨14,6,S⟩,false⟩ true),
  .last ⟨⟨14,5,N⟩,false⟩ false,
  .last ⟨⟨14,5,N⟩,false⟩ false]

def row28 : Layer := [
  .more ⟨⟨15,10,E⟩,false⟩ false (.more ⟨⟨15,9,W⟩,false⟩ true (.more ⟨⟨15,8,W⟩,false⟩ true (.last ⟨⟨15,7,W⟩,false⟩ false))),
  .more ⟨⟨15,7,E⟩,false⟩ false (.last ⟨⟨15,6,W⟩,false⟩ false),
  .last ⟨⟨15,7,E⟩,false⟩ true,
  .more ⟨⟨15,7,E⟩,false⟩ false (.last ⟨⟨15,6,W⟩,false⟩ false)]

def row29 : Layer := [
  .last ⟨⟨16,10,N⟩,false⟩ false,
  .more ⟨⟨16,9,N⟩,false⟩ true (.more ⟨⟨16,9,S⟩,false⟩ false (.last ⟨⟨16,9,S⟩,false⟩ true)),
  .last ⟨⟨16,8,N⟩,false⟩ false,
  .last ⟨⟨16,7,N⟩,false⟩ false,
  .last ⟨⟨16,7,N⟩,false⟩ false]

def row30 : Layer := [
  .more ⟨⟨17,10,E⟩,false⟩ false (.last ⟨⟨17,9,W⟩,false⟩ false),
  .more ⟨⟨17,10,E⟩,false⟩ false (.last ⟨⟨17,9,W⟩,false⟩ false)]

def row31 : Layer := [
  .last ⟨⟨18,10,N⟩,false⟩ false,
  .last ⟨⟨18,10,N⟩,false⟩ false]

/-- Edge IDs 0, 1, 3, 41, 42, 43, 44, 45, 5, 8, 9, 11, 12, 13, 14, 15, 16, 17, 18. -/
def finite216 : Single where
  floorRow := row0
  rest := [row1, row15, row16, row17, row18, row19, row20, row21, row22, row23, row24, row25, row26, row27, row28, row29, row30, row31]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  rest_ok := by decide +kernel

theorem value216 : finite216.period=216 := by decide +kernel

def row32 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,2,S⟩,false⟩ false (.last ⟨⟨6,1,S⟩,false⟩ true)))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .more ⟨⟨6,3,N⟩,false⟩ true (.last ⟨⟨6,4,S⟩,false⟩ true),
  .more ⟨⟨6,4,N⟩,false⟩ true (.more ⟨⟨6,5,S⟩,false⟩ false (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,-1,N⟩,false⟩ false]

def row33 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.last ⟨⟨7,2,W⟩,false⟩ false),
  .more ⟨⟨7,3,E⟩,false⟩ false (.more ⟨⟨7,2,W⟩,false⟩ true (.last ⟨⟨7,1,W⟩,false⟩ false)),
  .last ⟨⟨7,4,E⟩,false⟩ true,
  .last ⟨⟨7,5,E⟩,false⟩ true,
  .more ⟨⟨7,6,E⟩,false⟩ false (.last ⟨⟨7,6,W⟩,false⟩ false),
  .more ⟨⟨7,7,E⟩,false⟩ false (.last ⟨⟨7,1,W⟩,false⟩ false),
  .more ⟨⟨7,2,E⟩,false⟩ false (.more ⟨⟨7,1,W⟩,false⟩ true (.last ⟨⟨7,0,W⟩,false⟩ false))]

def row34 : Layer := [
  .more ⟨⟨8,8,N⟩,false⟩ true (.more ⟨⟨8,9,S⟩,false⟩ false (.more ⟨⟨8,10,S⟩,false⟩ false (.more ⟨⟨8,3,S⟩,false⟩ false (.last ⟨⟨8,3,S⟩,false⟩ true)))),
  .last ⟨⟨8,3,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .more ⟨⟨8,6,N⟩,false⟩ true (.last ⟨⟨8,7,S⟩,false⟩ true),
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,8,S⟩,false⟩ false (.more ⟨⟨8,9,S⟩,false⟩ false (.more ⟨⟨8,2,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)))),
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .last ⟨⟨8,1,N⟩,false⟩ false]

def row35 : Layer := [
  .last ⟨⟨9,9,E⟩,false⟩ true,
  .last ⟨⟨9,10,E⟩,false⟩ true,
  .more ⟨⟨9,11,E⟩,false⟩ false (.more ⟨⟨9,4,W⟩,false⟩ true (.last ⟨⟨9,3,W⟩,false⟩ false)),
  .more ⟨⟨9,4,E⟩,false⟩ false (.last ⟨⟨9,3,W⟩,false⟩ false),
  .last ⟨⟨9,7,E⟩,false⟩ true,
  .last ⟨⟨9,8,E⟩,false⟩ true,
  .more ⟨⟨9,9,E⟩,false⟩ false (.last ⟨⟨9,9,W⟩,false⟩ false),
  .more ⟨⟨9,10,E⟩,false⟩ false (.more ⟨⟨9,3,W⟩,false⟩ true (.last ⟨⟨9,2,W⟩,false⟩ false)),
  .more ⟨⟨9,3,E⟩,false⟩ false (.last ⟨⟨9,2,W⟩,false⟩ false)]

def row36 : Layer := [
  .more ⟨⟨10,11,N⟩,false⟩ true (.more ⟨⟨10,6,S⟩,false⟩ false (.last ⟨⟨10,5,S⟩,false⟩ true)),
  .last ⟨⟨10,4,N⟩,false⟩ false,
  .last ⟨⟨10,4,N⟩,false⟩ false,
  .more ⟨⟨10,9,N⟩,false⟩ true (.last ⟨⟨10,10,S⟩,false⟩ true),
  .more ⟨⟨10,10,N⟩,false⟩ true (.more ⟨⟨10,5,S⟩,false⟩ false (.last ⟨⟨10,4,S⟩,false⟩ true)),
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false]

def row37 : Layer := [
  .more ⟨⟨11,12,E⟩,false⟩ false (.more ⟨⟨11,11,W⟩,false⟩ true (.last ⟨⟨11,6,W⟩,false⟩ false)),
  .more ⟨⟨11,7,E⟩,false⟩ false (.more ⟨⟨11,6,W⟩,false⟩ true (.last ⟨⟨11,5,W⟩,false⟩ false)),
  .last ⟨⟨11,10,E⟩,false⟩ true,
  .more ⟨⟨11,11,E⟩,false⟩ false (.more ⟨⟨11,10,W⟩,false⟩ true (.more ⟨⟨11,9,W⟩,false⟩ true (.last ⟨⟨11,5,W⟩,false⟩ false))),
  .more ⟨⟨11,6,E⟩,false⟩ false (.more ⟨⟨11,5,W⟩,false⟩ true (.last ⟨⟨11,4,W⟩,false⟩ false))]

def row38 : Layer := [
  .last ⟨⟨12,12,N⟩,false⟩ false,
  .more ⟨⟨12,11,N⟩,false⟩ true (.more ⟨⟨12,7,S⟩,false⟩ false (.last ⟨⟨12,7,S⟩,false⟩ true)),
  .last ⟨⟨12,7,N⟩,false⟩ false,
  .last ⟨⟨12,6,N⟩,false⟩ false,
  .last ⟨⟨12,11,N⟩,false⟩ false,
  .more ⟨⟨12,10,N⟩,false⟩ true (.last ⟨⟨12,10,S⟩,false⟩ true),
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,6,S⟩,false⟩ false (.last ⟨⟨12,6,S⟩,false⟩ true)),
  .last ⟨⟨12,6,N⟩,false⟩ false,
  .last ⟨⟨12,5,N⟩,false⟩ false]

def row39 : Layer := [
  .more ⟨⟨13,12,E⟩,false⟩ false (.more ⟨⟨13,11,W⟩,false⟩ true (.more ⟨⟨13,8,W⟩,false⟩ true (.last ⟨⟨13,7,W⟩,false⟩ false))),
  .more ⟨⟨13,8,E⟩,false⟩ false (.last ⟨⟨13,7,W⟩,false⟩ false),
  .more ⟨⟨13,11,E⟩,false⟩ false (.last ⟨⟨13,10,W⟩,false⟩ false),
  .more ⟨⟨13,10,E⟩,false⟩ false (.more ⟨⟨13,9,W⟩,false⟩ true (.more ⟨⟨13,8,W⟩,false⟩ true (.more ⟨⟨13,8,W⟩,false⟩ true (.more ⟨⟨13,7,W⟩,false⟩ true (.last ⟨⟨13,6,W⟩,false⟩ false))))),
  .more ⟨⟨13,7,E⟩,false⟩ false (.last ⟨⟨13,6,W⟩,false⟩ false)]

def row40 : Layer := [
  .last ⟨⟨14,12,N⟩,false⟩ false,
  .more ⟨⟨14,11,N⟩,false⟩ true (.last ⟨⟨14,9,S⟩,false⟩ true),
  .last ⟨⟨14,8,N⟩,false⟩ false,
  .last ⟨⟨14,8,N⟩,false⟩ false,
  .last ⟨⟨14,11,N⟩,false⟩ false,
  .last ⟨⟨14,10,N⟩,false⟩ false,
  .last ⟨⟨14,9,N⟩,false⟩ false,
  .more ⟨⟨14,8,N⟩,false⟩ true (.more ⟨⟨14,8,S⟩,false⟩ false (.last ⟨⟨14,9,S⟩,false⟩ true)),
  .more ⟨⟨14,8,N⟩,false⟩ true (.last ⟨⟨14,8,S⟩,false⟩ true),
  .last ⟨⟨14,7,N⟩,false⟩ false,
  .last ⟨⟨14,7,N⟩,false⟩ false]

def row41 : Layer := [
  .more ⟨⟨15,12,E⟩,false⟩ false (.more ⟨⟨15,11,W⟩,false⟩ true (.more ⟨⟨15,10,W⟩,false⟩ true (.last ⟨⟨15,9,W⟩,false⟩ false))),
  .more ⟨⟨15,9,E⟩,false⟩ false (.last ⟨⟨15,8,W⟩,false⟩ false),
  .last ⟨⟨15,9,E⟩,false⟩ true,
  .more ⟨⟨15,9,E⟩,false⟩ false (.last ⟨⟨15,8,W⟩,false⟩ false)]

def row42 : Layer := [
  .last ⟨⟨16,12,N⟩,false⟩ false,
  .more ⟨⟨16,11,N⟩,false⟩ true (.more ⟨⟨16,11,S⟩,false⟩ false (.last ⟨⟨16,11,S⟩,false⟩ true)),
  .last ⟨⟨16,10,N⟩,false⟩ false,
  .last ⟨⟨16,9,N⟩,false⟩ false,
  .last ⟨⟨16,9,N⟩,false⟩ false]

def row43 : Layer := [
  .more ⟨⟨17,12,E⟩,false⟩ false (.last ⟨⟨17,11,W⟩,false⟩ false),
  .more ⟨⟨17,12,E⟩,false⟩ false (.last ⟨⟨17,11,W⟩,false⟩ false)]

def row44 : Layer := [
  .last ⟨⟨18,12,N⟩,false⟩ false,
  .last ⟨⟨18,12,N⟩,false⟩ false]

/-- Edge IDs 0, 1, 2, 4, 5, 8, 10, 54, 55, 56, 57, 59, 60, 13, 14, 15, 16, 17, 18. -/
def finite232 : Single where
  floorRow := row0
  rest := [row1, row2, row3, row4, row5, row32, row33, row34, row35, row36, row37, row38, row39, row40, row41, row42, row43, row44]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  rest_ok := by decide +kernel

theorem value232 : finite232.period=232 := by decide +kernel

def row45 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,4,S⟩,false⟩ false (.last ⟨⟨10,3,S⟩,false⟩ true)))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .more ⟨⟨10,5,N⟩,false⟩ true (.last ⟨⟨10,6,S⟩,false⟩ true),
  .more ⟨⟨10,6,N⟩,false⟩ true (.more ⟨⟨10,7,S⟩,false⟩ false (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,3,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true)))),
  .last ⟨⟨10,1,N⟩,false⟩ false,
  .last ⟨⟨10,1,N⟩,false⟩ false]

def row46 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false),
  .more ⟨⟨11,5,E⟩,false⟩ false (.more ⟨⟨11,4,W⟩,false⟩ true (.last ⟨⟨11,3,W⟩,false⟩ false)),
  .last ⟨⟨11,6,E⟩,false⟩ true,
  .last ⟨⟨11,7,E⟩,false⟩ true,
  .more ⟨⟨11,8,E⟩,false⟩ false (.last ⟨⟨11,8,W⟩,false⟩ false),
  .more ⟨⟨11,9,E⟩,false⟩ false (.last ⟨⟨11,3,W⟩,false⟩ false),
  .more ⟨⟨11,4,E⟩,false⟩ false (.more ⟨⟨11,3,W⟩,false⟩ true (.last ⟨⟨11,2,W⟩,false⟩ false))]

def row47 : Layer := [
  .more ⟨⟨12,10,N⟩,false⟩ true (.more ⟨⟨12,11,S⟩,false⟩ false (.more ⟨⟨12,12,S⟩,false⟩ false (.more ⟨⟨12,5,S⟩,false⟩ false (.last ⟨⟨12,5,S⟩,false⟩ true)))),
  .last ⟨⟨12,5,N⟩,false⟩ false,
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .more ⟨⟨12,8,N⟩,false⟩ true (.last ⟨⟨12,9,S⟩,false⟩ true),
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,10,S⟩,false⟩ false (.more ⟨⟨12,11,S⟩,false⟩ false (.more ⟨⟨12,4,S⟩,false⟩ false (.last ⟨⟨12,4,S⟩,false⟩ true)))),
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .last ⟨⟨12,3,N⟩,false⟩ false]

def row48 : Layer := [
  .last ⟨⟨13,11,E⟩,false⟩ true,
  .last ⟨⟨13,12,E⟩,false⟩ true,
  .more ⟨⟨13,13,E⟩,false⟩ false (.more ⟨⟨13,6,W⟩,false⟩ true (.last ⟨⟨13,5,W⟩,false⟩ false)),
  .more ⟨⟨13,6,E⟩,false⟩ false (.last ⟨⟨13,5,W⟩,false⟩ false),
  .last ⟨⟨13,9,E⟩,false⟩ true,
  .last ⟨⟨13,10,E⟩,false⟩ true,
  .more ⟨⟨13,11,E⟩,false⟩ false (.last ⟨⟨13,11,W⟩,false⟩ false),
  .more ⟨⟨13,12,E⟩,false⟩ false (.more ⟨⟨13,5,W⟩,false⟩ true (.last ⟨⟨13,4,W⟩,false⟩ false)),
  .more ⟨⟨13,5,E⟩,false⟩ false (.last ⟨⟨13,4,W⟩,false⟩ false)]

def row49 : Layer := [
  .more ⟨⟨14,13,N⟩,false⟩ true (.more ⟨⟨14,8,S⟩,false⟩ false (.last ⟨⟨14,7,S⟩,false⟩ true)),
  .last ⟨⟨14,6,N⟩,false⟩ false,
  .last ⟨⟨14,6,N⟩,false⟩ false,
  .more ⟨⟨14,11,N⟩,false⟩ true (.last ⟨⟨14,12,S⟩,false⟩ true),
  .more ⟨⟨14,12,N⟩,false⟩ true (.more ⟨⟨14,7,S⟩,false⟩ false (.last ⟨⟨14,6,S⟩,false⟩ true)),
  .last ⟨⟨14,5,N⟩,false⟩ false,
  .last ⟨⟨14,5,N⟩,false⟩ false]

def row50 : Layer := [
  .more ⟨⟨15,14,E⟩,false⟩ false (.more ⟨⟨15,13,W⟩,false⟩ true (.last ⟨⟨15,8,W⟩,false⟩ false)),
  .more ⟨⟨15,9,E⟩,false⟩ false (.more ⟨⟨15,8,W⟩,false⟩ true (.last ⟨⟨15,7,W⟩,false⟩ false)),
  .last ⟨⟨15,12,E⟩,false⟩ true,
  .more ⟨⟨15,13,E⟩,false⟩ false (.more ⟨⟨15,12,W⟩,false⟩ true (.more ⟨⟨15,11,W⟩,false⟩ true (.last ⟨⟨15,7,W⟩,false⟩ false))),
  .more ⟨⟨15,8,E⟩,false⟩ false (.more ⟨⟨15,7,W⟩,false⟩ true (.last ⟨⟨15,6,W⟩,false⟩ false))]

def row51 : Layer := [
  .last ⟨⟨16,14,N⟩,false⟩ false,
  .more ⟨⟨16,13,N⟩,false⟩ true (.more ⟨⟨16,9,S⟩,false⟩ false (.last ⟨⟨16,9,S⟩,false⟩ true)),
  .last ⟨⟨16,9,N⟩,false⟩ false,
  .last ⟨⟨16,8,N⟩,false⟩ false,
  .last ⟨⟨16,13,N⟩,false⟩ false,
  .more ⟨⟨16,12,N⟩,false⟩ true (.last ⟨⟨16,12,S⟩,false⟩ true),
  .more ⟨⟨16,11,N⟩,false⟩ true (.more ⟨⟨16,8,S⟩,false⟩ false (.last ⟨⟨16,8,S⟩,false⟩ true)),
  .last ⟨⟨16,8,N⟩,false⟩ false,
  .last ⟨⟨16,7,N⟩,false⟩ false]

def row52 : Layer := [
  .more ⟨⟨17,14,E⟩,false⟩ false (.more ⟨⟨17,13,W⟩,false⟩ true (.more ⟨⟨17,10,W⟩,false⟩ true (.last ⟨⟨17,9,W⟩,false⟩ false))),
  .more ⟨⟨17,10,E⟩,false⟩ false (.last ⟨⟨17,9,W⟩,false⟩ false),
  .more ⟨⟨17,13,E⟩,false⟩ false (.last ⟨⟨17,12,W⟩,false⟩ false),
  .more ⟨⟨17,12,E⟩,false⟩ false (.more ⟨⟨17,11,W⟩,false⟩ true (.more ⟨⟨17,10,W⟩,false⟩ true (.more ⟨⟨17,10,W⟩,false⟩ true (.more ⟨⟨17,9,W⟩,false⟩ true (.last ⟨⟨17,8,W⟩,false⟩ false))))),
  .more ⟨⟨17,9,E⟩,false⟩ false (.last ⟨⟨17,8,W⟩,false⟩ false)]

def row53 : Layer := [
  .last ⟨⟨18,14,N⟩,false⟩ false,
  .more ⟨⟨18,13,N⟩,false⟩ true (.last ⟨⟨18,11,S⟩,false⟩ true),
  .last ⟨⟨18,10,N⟩,false⟩ false,
  .last ⟨⟨18,10,N⟩,false⟩ false,
  .last ⟨⟨18,13,N⟩,false⟩ false,
  .last ⟨⟨18,12,N⟩,false⟩ false,
  .last ⟨⟨18,11,N⟩,false⟩ false,
  .more ⟨⟨18,10,N⟩,false⟩ true (.more ⟨⟨18,10,S⟩,false⟩ false (.last ⟨⟨18,11,S⟩,false⟩ true)),
  .more ⟨⟨18,10,N⟩,false⟩ true (.last ⟨⟨18,10,S⟩,false⟩ true),
  .last ⟨⟨18,9,N⟩,false⟩ false,
  .last ⟨⟨18,9,N⟩,false⟩ false]

def row54 : Layer := [
  .more ⟨⟨19,14,E⟩,false⟩ false (.more ⟨⟨19,13,W⟩,false⟩ true (.more ⟨⟨19,12,W⟩,false⟩ true (.last ⟨⟨19,11,W⟩,false⟩ false))),
  .more ⟨⟨19,11,E⟩,false⟩ false (.last ⟨⟨19,10,W⟩,false⟩ false),
  .last ⟨⟨19,11,E⟩,false⟩ true,
  .more ⟨⟨19,11,E⟩,false⟩ false (.last ⟨⟨19,10,W⟩,false⟩ false)]

def row55 : Layer := [
  .last ⟨⟨20,14,N⟩,false⟩ false,
  .more ⟨⟨20,13,N⟩,false⟩ true (.more ⟨⟨20,13,S⟩,false⟩ false (.last ⟨⟨20,13,S⟩,false⟩ true)),
  .last ⟨⟨20,12,N⟩,false⟩ false,
  .last ⟨⟨20,11,N⟩,false⟩ false,
  .last ⟨⟨20,11,N⟩,false⟩ false]

def row56 : Layer := [
  .more ⟨⟨21,14,E⟩,false⟩ false (.last ⟨⟨21,13,W⟩,false⟩ false),
  .more ⟨⟨21,14,E⟩,false⟩ false (.last ⟨⟨21,13,W⟩,false⟩ false)]

def row57 : Layer := [
  .last ⟨⟨22,14,N⟩,false⟩ false,
  .last ⟨⟨22,14,N⟩,false⟩ false]

/-- Edge IDs 0, 1, 3, 41, 42, 43, 44, 45, 5, 8, 10, 54, 55, 56, 57, 59, 60, 13, 14, 15, 16, 17, 18. -/
def finite280 : Single where
  floorRow := row0
  rest := [row1, row15, row16, row17, row18, row19, row20, row21, row22, row45, row46, row47, row48, row49, row50, row51, row52, row53, row54, row55, row56, row57]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  rest_ok := by decide +kernel

theorem value280 : finite280.period=280 := by decide +kernel

def row58 : Layer := [
  .more ⟨⟨4,2,N⟩,false⟩ true (.last ⟨⟨4,3,S⟩,false⟩ true),
  .more ⟨⟨4,3,N⟩,false⟩ true (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,5,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.more ⟨⟨4,0,S⟩,false⟩ false (.last ⟨⟨4,0,S⟩,false⟩ true)))))),
  .more ⟨⟨4,2,N⟩,false⟩ true (.more ⟨⟨4,3,S⟩,false⟩ false (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.last ⟨⟨4,-1,S⟩,false⟩ true)))),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false]

def row59 : Layer := [
  .last ⟨⟨5,3,E⟩,false⟩ true,
  .last ⟨⟨5,4,E⟩,false⟩ true,
  .more ⟨⟨5,5,E⟩,false⟩ false (.last ⟨⟨5,5,W⟩,false⟩ false),
  .more ⟨⟨5,6,E⟩,false⟩ false (.last ⟨⟨5,-1,W⟩,false⟩ false),
  .more ⟨⟨5,0,E⟩,false⟩ false (.last ⟨⟨5,-1,W⟩,false⟩ false),
  .last ⟨⟨5,0,E⟩,false⟩ true,
  .more ⟨⟨5,1,E⟩,false⟩ false (.last ⟨⟨5,0,W⟩,false⟩ false),
  .last ⟨⟨5,3,E⟩,false⟩ true,
  .last ⟨⟨5,4,E⟩,false⟩ true,
  .more ⟨⟨5,5,E⟩,false⟩ false (.last ⟨⟨5,-2,W⟩,false⟩ false),
  .last ⟨⟨5,-1,E⟩,false⟩ true]

def row60 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,8,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,1,N⟩,false⟩ false,
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true))))))]

def row61 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.last ⟨⟨7,8,W⟩,false⟩ false),
  .more ⟨⟨7,9,E⟩,false⟩ false (.last ⟨⟨7,-1,W⟩,false⟩ false),
  .last ⟨⟨7,0,E⟩,false⟩ true,
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.last ⟨⟨7,-2,W⟩,false⟩ false),
  .more ⟨⟨7,-1,E⟩,false⟩ false (.last ⟨⟨7,-2,W⟩,false⟩ false),
  .last ⟨⟨7,-1,E⟩,false⟩ true,
  .more ⟨⟨7,0,E⟩,false⟩ false (.last ⟨⟨7,-1,W⟩,false⟩ false)]

def row62 : Layer := [
  .more ⟨⟨0,8,N⟩,true⟩ true (.last ⟨⟨0,9,S⟩,true⟩ true),
  .more ⟨⟨0,9,N⟩,true⟩ true (.more ⟨⟨0,10,S⟩,true⟩ false (.more ⟨⟨0,11,S⟩,true⟩ false (.more ⟨⟨0,-1,S⟩,false⟩ false (.last ⟨⟨0,0,S⟩,false⟩ true)))),
  .more ⟨⟨0,8,N⟩,true⟩ true (.more ⟨⟨0,9,S⟩,true⟩ false (.more ⟨⟨0,10,S⟩,true⟩ false (.more ⟨⟨0,-2,S⟩,false⟩ false (.more ⟨⟨0,-2,S⟩,false⟩ false (.more ⟨⟨0,-1,S⟩,false⟩ false (.last ⟨⟨0,-1,S⟩,false⟩ true)))))),
  .last ⟨⟨0,-1,N⟩,false⟩ false,
  .last ⟨⟨0,0,N⟩,false⟩ false]

def row63 : Layer := [
  .last ⟨⟨1,9,E⟩,true⟩ true,
  .last ⟨⟨1,10,E⟩,true⟩ true,
  .more ⟨⟨1,11,E⟩,true⟩ false (.last ⟨⟨1,11,W⟩,true⟩ false),
  .more ⟨⟨1,12,E⟩,true⟩ false (.last ⟨⟨1,-1,W⟩,false⟩ false),
  .last ⟨⟨1,0,E⟩,false⟩ true,
  .last ⟨⟨1,9,E⟩,true⟩ true,
  .last ⟨⟨1,10,E⟩,true⟩ true,
  .more ⟨⟨1,11,E⟩,true⟩ false (.last ⟨⟨1,-2,W⟩,false⟩ false),
  .more ⟨⟨1,-1,E⟩,false⟩ false (.last ⟨⟨1,-2,W⟩,false⟩ false),
  .last ⟨⟨1,-1,E⟩,false⟩ true,
  .more ⟨⟨1,0,E⟩,false⟩ false (.last ⟨⟨1,-1,W⟩,false⟩ false)]

def row64 : Layer := [
  .more ⟨⟨0,8,N⟩,true⟩ true (.last ⟨⟨0,9,S⟩,true⟩ true),
  .more ⟨⟨0,9,N⟩,true⟩ true (.more ⟨⟨0,-1,S⟩,false⟩ false (.more ⟨⟨0,-1,S⟩,false⟩ false (.more ⟨⟨0,0,S⟩,false⟩ false (.last ⟨⟨0,0,S⟩,false⟩ true)))),
  .more ⟨⟨0,8,N⟩,true⟩ true (.more ⟨⟨0,-2,S⟩,false⟩ false (.last ⟨⟨0,-1,S⟩,false⟩ true)),
  .last ⟨⟨0,-1,N⟩,false⟩ false,
  .last ⟨⟨0,0,N⟩,false⟩ false]

def row65 : Layer := [
  .last ⟨⟨1,9,E⟩,true⟩ true,
  .more ⟨⟨1,10,E⟩,true⟩ false (.more ⟨⟨1,9,W⟩,true⟩ true (.more ⟨⟨1,8,W⟩,true⟩ true (.last ⟨⟨1,-1,W⟩,false⟩ false))),
  .more ⟨⟨1,0,E⟩,false⟩ false (.last ⟨⟨1,-1,W⟩,false⟩ false),
  .last ⟨⟨1,0,E⟩,false⟩ true,
  .more ⟨⟨1,1,E⟩,false⟩ false (.last ⟨⟨1,0,W⟩,false⟩ false),
  .more ⟨⟨1,9,E⟩,true⟩ false (.more ⟨⟨1,8,W⟩,true⟩ true (.last ⟨⟨1,-2,W⟩,false⟩ false)),
  .last ⟨⟨1,-1,E⟩,false⟩ true]

def row66 : Layer := [
  .last ⟨⟨2,10,N⟩,true⟩ false,
  .more ⟨⟨2,9,N⟩,true⟩ true (.last ⟨⟨2,9,S⟩,true⟩ true),
  .more ⟨⟨2,8,N⟩,true⟩ true (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,0,S⟩,false⟩ false (.last ⟨⟨2,0,S⟩,false⟩ true)))),
  .last ⟨⟨2,0,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .last ⟨⟨2,9,N⟩,true⟩ false,
  .more ⟨⟨2,8,N⟩,true⟩ true (.more ⟨⟨2,-2,S⟩,false⟩ false (.last ⟨⟨2,-1,S⟩,false⟩ true))]

def row67 : Layer := [
  .more ⟨⟨0,13,E⟩,true⟩ false (.last ⟨⟨0,12,W⟩,true⟩ false),
  .more ⟨⟨0,12,E⟩,true⟩ false (.more ⟨⟨0,11,W⟩,true⟩ true (.more ⟨⟨0,10,W⟩,true⟩ true (.last ⟨⟨0,-1,W⟩,false⟩ false))),
  .more ⟨⟨0,0,E⟩,false⟩ false (.last ⟨⟨0,-1,W⟩,false⟩ false),
  .last ⟨⟨0,0,E⟩,false⟩ true,
  .more ⟨⟨0,1,E⟩,false⟩ false (.last ⟨⟨0,0,W⟩,false⟩ false),
  .more ⟨⟨0,12,E⟩,true⟩ false (.more ⟨⟨0,11,W⟩,true⟩ true (.more ⟨⟨0,10,W⟩,true⟩ true (.last ⟨⟨0,-2,W⟩,false⟩ false))),
  .last ⟨⟨0,-1,E⟩,false⟩ true]

def row68 : Layer := [
  .last ⟨⟨1,13,N⟩,true⟩ false,
  .last ⟨⟨1,12,N⟩,true⟩ false,
  .more ⟨⟨1,11,N⟩,true⟩ true (.last ⟨⟨1,11,S⟩,true⟩ true),
  .more ⟨⟨1,10,N⟩,true⟩ true (.more ⟨⟨1,-1,S⟩,false⟩ false (.last ⟨⟨1,0,S⟩,false⟩ true)),
  .last ⟨⟨1,0,N⟩,false⟩ false,
  .last ⟨⟨1,1,N⟩,false⟩ false,
  .last ⟨⟨1,12,N⟩,true⟩ false,
  .last ⟨⟨1,11,N⟩,true⟩ false,
  .more ⟨⟨1,10,N⟩,true⟩ true (.more ⟨⟨1,-2,S⟩,false⟩ false (.more ⟨⟨1,-2,S⟩,false⟩ false (.more ⟨⟨1,-1,S⟩,false⟩ false (.last ⟨⟨1,-1,S⟩,false⟩ true))))]

def row69 : Layer := [
  .more ⟨⟨2,12,E⟩,true⟩ false (.last ⟨⟨2,11,W⟩,true⟩ false),
  .more ⟨⟨2,11,E⟩,true⟩ false (.more ⟨⟨2,10,W⟩,true⟩ true (.more ⟨⟨2,9,W⟩,true⟩ true (.last ⟨⟨2,-1,W⟩,false⟩ false))),
  .last ⟨⟨2,0,E⟩,false⟩ true,
  .more ⟨⟨2,11,E⟩,true⟩ false (.more ⟨⟨2,10,W⟩,true⟩ true (.more ⟨⟨2,9,W⟩,true⟩ true (.last ⟨⟨2,-2,W⟩,false⟩ false))),
  .more ⟨⟨2,-1,E⟩,false⟩ false (.last ⟨⟨2,-2,W⟩,false⟩ false),
  .last ⟨⟨2,-1,E⟩,false⟩ true,
  .more ⟨⟨2,0,E⟩,false⟩ false (.last ⟨⟨2,-1,W⟩,false⟩ false)]

def row70 : Layer := [
  .last ⟨⟨3,12,N⟩,true⟩ false,
  .last ⟨⟨3,11,N⟩,true⟩ false,
  .more ⟨⟨3,10,N⟩,true⟩ true (.last ⟨⟨3,10,S⟩,true⟩ true),
  .more ⟨⟨3,9,N⟩,true⟩ true (.more ⟨⟨3,-1,S⟩,false⟩ false (.last ⟨⟨3,0,S⟩,false⟩ true)),
  .last ⟨⟨3,11,N⟩,true⟩ false,
  .last ⟨⟨3,10,N⟩,true⟩ false,
  .more ⟨⟨3,9,N⟩,true⟩ true (.more ⟨⟨3,-2,S⟩,false⟩ false (.more ⟨⟨3,-2,S⟩,false⟩ false (.more ⟨⟨3,-1,S⟩,false⟩ false (.last ⟨⟨3,-1,S⟩,false⟩ true)))),
  .last ⟨⟨3,-1,N⟩,false⟩ false,
  .last ⟨⟨3,0,N⟩,false⟩ false]

def row71 : Layer := [
  .more ⟨⟨4,11,E⟩,true⟩ false (.last ⟨⟨4,10,W⟩,true⟩ false),
  .more ⟨⟨4,10,E⟩,true⟩ false (.more ⟨⟨4,9,W⟩,true⟩ true (.more ⟨⟨4,8,W⟩,true⟩ true (.last ⟨⟨4,-1,W⟩,false⟩ false))),
  .last ⟨⟨4,0,E⟩,false⟩ true,
  .more ⟨⟨4,10,E⟩,true⟩ false (.more ⟨⟨4,9,W⟩,true⟩ true (.more ⟨⟨4,8,W⟩,true⟩ true (.last ⟨⟨4,-2,W⟩,false⟩ false))),
  .more ⟨⟨4,-1,E⟩,false⟩ false (.last ⟨⟨4,-2,W⟩,false⟩ false),
  .last ⟨⟨4,-1,E⟩,false⟩ true,
  .more ⟨⟨4,0,E⟩,false⟩ false (.last ⟨⟨4,-1,W⟩,false⟩ false)]

def row72 : Layer := [
  .last ⟨⟨5,11,N⟩,true⟩ false,
  .last ⟨⟨5,10,N⟩,true⟩ false,
  .more ⟨⟨5,9,N⟩,true⟩ true (.last ⟨⟨5,9,S⟩,true⟩ true),
  .more ⟨⟨5,8,N⟩,true⟩ true (.more ⟨⟨5,-1,S⟩,false⟩ false (.more ⟨⟨5,-1,S⟩,false⟩ false (.more ⟨⟨5,0,S⟩,false⟩ false (.last ⟨⟨5,0,S⟩,false⟩ true)))),
  .last ⟨⟨5,10,N⟩,true⟩ false,
  .last ⟨⟨5,9,N⟩,true⟩ false,
  .more ⟨⟨5,8,N⟩,true⟩ true (.more ⟨⟨5,-2,S⟩,false⟩ false (.last ⟨⟨5,-1,S⟩,false⟩ true)),
  .last ⟨⟨5,-1,N⟩,false⟩ false,
  .last ⟨⟨5,0,N⟩,false⟩ false]

def row73 : Layer := [
  .more ⟨⟨0,10,E⟩,false⟩ false (.last ⟨⟨0,9,W⟩,false⟩ false),
  .more ⟨⟨0,9,E⟩,false⟩ false (.more ⟨⟨0,8,W⟩,false⟩ true (.more ⟨⟨0,7,W⟩,false⟩ true (.last ⟨⟨0,-1,W⟩,false⟩ false))),
  .more ⟨⟨0,0,E⟩,false⟩ false (.last ⟨⟨0,-1,W⟩,false⟩ false),
  .last ⟨⟨0,0,E⟩,false⟩ true,
  .more ⟨⟨0,1,E⟩,false⟩ false (.last ⟨⟨0,0,W⟩,false⟩ false),
  .more ⟨⟨0,9,E⟩,false⟩ false (.more ⟨⟨0,8,W⟩,false⟩ true (.more ⟨⟨0,7,W⟩,false⟩ true (.last ⟨⟨0,-2,W⟩,false⟩ false))),
  .last ⟨⟨0,-1,E⟩,false⟩ true]

def row74 : Layer := [
  .last ⟨⟨1,10,N⟩,false⟩ false,
  .last ⟨⟨1,9,N⟩,false⟩ false,
  .more ⟨⟨1,8,N⟩,false⟩ true (.last ⟨⟨1,8,S⟩,false⟩ true),
  .more ⟨⟨1,7,N⟩,false⟩ true (.more ⟨⟨1,-1,S⟩,false⟩ false (.more ⟨⟨1,-1,S⟩,false⟩ false (.last ⟨⟨1,0,S⟩,false⟩ true))),
  .last ⟨⟨1,0,N⟩,false⟩ false,
  .last ⟨⟨1,1,N⟩,false⟩ false,
  .last ⟨⟨1,9,N⟩,false⟩ false,
  .last ⟨⟨1,8,N⟩,false⟩ false,
  .more ⟨⟨1,7,N⟩,false⟩ true (.more ⟨⟨1,-2,S⟩,false⟩ false (.more ⟨⟨1,-2,S⟩,false⟩ false (.last ⟨⟨1,-1,S⟩,false⟩ true)))]

def row75 : Layer := [
  .more ⟨⟨2,9,E⟩,false⟩ false (.last ⟨⟨2,8,W⟩,false⟩ false),
  .more ⟨⟨2,8,E⟩,false⟩ false (.more ⟨⟨2,0,W⟩,false⟩ true (.last ⟨⟨2,-1,W⟩,false⟩ false)),
  .more ⟨⟨2,0,E⟩,false⟩ false (.last ⟨⟨2,-1,W⟩,false⟩ false),
  .last ⟨⟨2,0,E⟩,false⟩ true,
  .more ⟨⟨2,8,E⟩,false⟩ false (.more ⟨⟨2,7,W⟩,false⟩ true (.more ⟨⟨2,6,W⟩,false⟩ true (.more ⟨⟨2,-1,W⟩,false⟩ true (.last ⟨⟨2,-2,W⟩,false⟩ false)))),
  .more ⟨⟨2,-1,E⟩,false⟩ false (.last ⟨⟨2,-2,W⟩,false⟩ false),
  .last ⟨⟨2,-1,E⟩,false⟩ true]

def row76 : Layer := [
  .last ⟨⟨3,9,N⟩,false⟩ false,
  .more ⟨⟨3,8,N⟩,false⟩ true (.more ⟨⟨3,2,S⟩,false⟩ false (.last ⟨⟨3,1,S⟩,false⟩ true)),
  .last ⟨⟨3,0,N⟩,false⟩ false,
  .last ⟨⟨3,0,N⟩,false⟩ false,
  .last ⟨⟨3,8,N⟩,false⟩ false,
  .more ⟨⟨3,7,N⟩,false⟩ true (.last ⟨⟨3,7,S⟩,false⟩ true),
  .more ⟨⟨3,6,N⟩,false⟩ true (.more ⟨⟨3,1,S⟩,false⟩ false (.last ⟨⟨3,0,S⟩,false⟩ true)),
  .last ⟨⟨3,-1,N⟩,false⟩ false,
  .last ⟨⟨3,-1,N⟩,false⟩ false]

def row77 : Layer := [
  .more ⟨⟨4,9,E⟩,false⟩ false (.more ⟨⟨4,8,W⟩,false⟩ true (.more ⟨⟨4,7,W⟩,false⟩ true (.last ⟨⟨4,2,W⟩,false⟩ false))),
  .more ⟨⟨4,3,E⟩,false⟩ false (.more ⟨⟨4,2,W⟩,false⟩ true (.last ⟨⟨4,1,W⟩,false⟩ false)),
  .more ⟨⟨4,8,E⟩,false⟩ false (.last ⟨⟨4,7,W⟩,false⟩ false),
  .more ⟨⟨4,7,E⟩,false⟩ false (.more ⟨⟨4,6,W⟩,false⟩ true (.more ⟨⟨4,5,W⟩,false⟩ true (.last ⟨⟨4,1,W⟩,false⟩ false))),
  .more ⟨⟨4,2,E⟩,false⟩ false (.more ⟨⟨4,1,W⟩,false⟩ true (.last ⟨⟨4,0,W⟩,false⟩ false))]

def row78 : Layer := [
  .last ⟨⟨5,9,N⟩,false⟩ false,
  .last ⟨⟨5,8,N⟩,false⟩ false,
  .more ⟨⟨5,7,N⟩,false⟩ true (.more ⟨⟨5,3,S⟩,false⟩ false (.last ⟨⟨5,3,S⟩,false⟩ true)),
  .last ⟨⟨5,3,N⟩,false⟩ false,
  .last ⟨⟨5,2,N⟩,false⟩ false,
  .last ⟨⟨5,8,N⟩,false⟩ false,
  .last ⟨⟨5,7,N⟩,false⟩ false,
  .more ⟨⟨5,6,N⟩,false⟩ true (.last ⟨⟨5,6,S⟩,false⟩ true),
  .more ⟨⟨5,5,N⟩,false⟩ true (.more ⟨⟨5,2,S⟩,false⟩ false (.last ⟨⟨5,2,S⟩,false⟩ true)),
  .last ⟨⟨5,2,N⟩,false⟩ false,
  .last ⟨⟨5,1,N⟩,false⟩ false]

def row79 : Layer := [
  .more ⟨⟨6,8,E⟩,false⟩ false (.more ⟨⟨6,7,W⟩,false⟩ true (.more ⟨⟨6,4,W⟩,false⟩ true (.last ⟨⟨6,3,W⟩,false⟩ false))),
  .more ⟨⟨6,4,E⟩,false⟩ false (.last ⟨⟨6,3,W⟩,false⟩ false),
  .more ⟨⟨6,7,E⟩,false⟩ false (.last ⟨⟨6,6,W⟩,false⟩ false),
  .more ⟨⟨6,6,E⟩,false⟩ false (.more ⟨⟨6,5,W⟩,false⟩ true (.more ⟨⟨6,4,W⟩,false⟩ true (.more ⟨⟨6,4,W⟩,false⟩ true (.more ⟨⟨6,3,W⟩,false⟩ true (.last ⟨⟨6,2,W⟩,false⟩ false))))),
  .more ⟨⟨6,3,E⟩,false⟩ false (.last ⟨⟨6,2,W⟩,false⟩ false)]

def row80 : Layer := [
  .last ⟨⟨7,8,N⟩,false⟩ false,
  .more ⟨⟨7,7,N⟩,false⟩ true (.last ⟨⟨7,5,S⟩,false⟩ true),
  .last ⟨⟨7,4,N⟩,false⟩ false,
  .last ⟨⟨7,4,N⟩,false⟩ false,
  .last ⟨⟨7,7,N⟩,false⟩ false,
  .last ⟨⟨7,6,N⟩,false⟩ false,
  .last ⟨⟨7,5,N⟩,false⟩ false,
  .more ⟨⟨7,4,N⟩,false⟩ true (.more ⟨⟨7,4,S⟩,false⟩ false (.last ⟨⟨7,5,S⟩,false⟩ true)),
  .more ⟨⟨7,4,N⟩,false⟩ true (.last ⟨⟨7,4,S⟩,false⟩ true),
  .last ⟨⟨7,3,N⟩,false⟩ false,
  .last ⟨⟨7,3,N⟩,false⟩ false]

def row81 : Layer := [
  .more ⟨⟨8,8,E⟩,false⟩ false (.more ⟨⟨8,7,W⟩,false⟩ true (.more ⟨⟨8,6,W⟩,false⟩ true (.last ⟨⟨8,5,W⟩,false⟩ false))),
  .more ⟨⟨8,5,E⟩,false⟩ false (.last ⟨⟨8,4,W⟩,false⟩ false),
  .last ⟨⟨8,5,E⟩,false⟩ true,
  .more ⟨⟨8,5,E⟩,false⟩ false (.last ⟨⟨8,4,W⟩,false⟩ false)]

def row82 : Layer := [
  .last ⟨⟨9,8,N⟩,false⟩ false,
  .more ⟨⟨9,7,N⟩,false⟩ true (.more ⟨⟨9,7,S⟩,false⟩ false (.last ⟨⟨9,7,S⟩,false⟩ true)),
  .last ⟨⟨9,6,N⟩,false⟩ false,
  .last ⟨⟨9,5,N⟩,false⟩ false,
  .last ⟨⟨9,5,N⟩,false⟩ false]

def row83 : Layer := [
  .more ⟨⟨10,8,E⟩,false⟩ false (.last ⟨⟨10,7,W⟩,false⟩ false),
  .more ⟨⟨10,8,E⟩,false⟩ false (.last ⟨⟨10,7,W⟩,false⟩ false)]

def row84 : Layer := [
  .last ⟨⟨11,8,N⟩,false⟩ false,
  .last ⟨⟨11,8,N⟩,false⟩ false]

def pump296 : Scheme where
  width := 3
  lateral := 0
  sPort := [
  (⟨⟨0,8,N⟩,true⟩,⟨⟨-1,8,W⟩,true⟩),
  (⟨⟨0,9,N⟩,true⟩,⟨⟨-1,-1,W⟩,false⟩),
  (⟨⟨0,8,N⟩,true⟩,⟨⟨-1,-2,W⟩,false⟩),
  (⟨⟨0,-1,N⟩,false⟩,⟨⟨-1,-2,W⟩,false⟩),
  (⟨⟨0,0,N⟩,false⟩,⟨⟨-1,-1,W⟩,false⟩)]
  uPort := [
  (⟨⟨0,10,E⟩,true⟩,⟨⟨-1,9,S⟩,true⟩),
  (⟨⟨0,9,E⟩,true⟩,⟨⟨-1,-1,S⟩,false⟩),
  (⟨⟨0,0,E⟩,false⟩,⟨⟨-1,-1,S⟩,false⟩),
  (⟨⟨0,0,E⟩,false⟩,⟨⟨-1,0,S⟩,false⟩),
  (⟨⟨0,1,E⟩,false⟩,⟨⟨-1,0,S⟩,false⟩),
  (⟨⟨0,9,E⟩,true⟩,⟨⟨-1,-2,S⟩,false⟩),
  (⟨⟨0,-1,E⟩,false⟩,⟨⟨-1,-1,S⟩,false⟩)]
  floorRow := row0
  foundation := [row1, row2, row3, row58, row59, row60, row61]
  outward := [row62, row63]
  bridge := [row64, row65, row66]
  inward := [row67, row68, row69, row70, row71, row72]
  cap := [row73, row74, row75, row76, row77, row78, row79, row80, row81, row82, row83, row84]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  foundation_ok := by decide +kernel
  outward_ok := by decide +kernel
  bridge_ok := by decide +kernel
  inward_ok := by decide +kernel
  cap_ok := by decide +kernel

theorem base296 : pump296.base=296 := by decide +kernel
theorem gain296 : pump296.gain=128 := by decide +kernel

def row85 : Layer := [
  .more ⟨⟨0,8,N⟩,true⟩ true (.last ⟨⟨0,9,S⟩,true⟩ true),
  .more ⟨⟨0,9,N⟩,true⟩ true (.more ⟨⟨0,10,S⟩,true⟩ false (.more ⟨⟨0,-1,S⟩,false⟩ false (.last ⟨⟨0,0,S⟩,false⟩ true))),
  .more ⟨⟨0,8,N⟩,true⟩ true (.more ⟨⟨0,9,S⟩,true⟩ false (.more ⟨⟨0,-2,S⟩,false⟩ false (.more ⟨⟨0,-2,S⟩,false⟩ false (.more ⟨⟨0,-1,S⟩,false⟩ false (.last ⟨⟨0,-1,S⟩,false⟩ true))))),
  .last ⟨⟨0,-1,N⟩,false⟩ false,
  .last ⟨⟨0,0,N⟩,false⟩ false]

def row86 : Layer := [
  .last ⟨⟨1,9,E⟩,true⟩ true,
  .last ⟨⟨1,10,E⟩,true⟩ true,
  .more ⟨⟨1,11,E⟩,true⟩ false (.more ⟨⟨1,10,W⟩,true⟩ true (.last ⟨⟨1,-1,W⟩,false⟩ false)),
  .last ⟨⟨1,0,E⟩,false⟩ true,
  .last ⟨⟨1,9,E⟩,true⟩ true,
  .more ⟨⟨1,10,E⟩,true⟩ false (.last ⟨⟨1,-2,W⟩,false⟩ false),
  .more ⟨⟨1,-1,E⟩,false⟩ false (.last ⟨⟨1,-2,W⟩,false⟩ false),
  .last ⟨⟨1,-1,E⟩,false⟩ true,
  .more ⟨⟨1,0,E⟩,false⟩ false (.last ⟨⟨1,-1,W⟩,false⟩ false)]

def row87 : Layer := [
  .more ⟨⟨2,11,N⟩,true⟩ true (.last ⟨⟨2,11,S⟩,true⟩ true),
  .more ⟨⟨2,10,N⟩,true⟩ true (.more ⟨⟨2,-1,S⟩,false⟩ false (.last ⟨⟨2,0,S⟩,false⟩ true)),
  .more ⟨⟨2,10,N⟩,true⟩ true (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.last ⟨⟨2,-1,S⟩,false⟩ true)))),
  .last ⟨⟨2,-1,N⟩,false⟩ false,
  .last ⟨⟨2,0,N⟩,false⟩ false]

def row88 : Layer := [
  .more ⟨⟨3,12,E⟩,true⟩ false (.last ⟨⟨3,11,W⟩,true⟩ false),
  .more ⟨⟨3,11,E⟩,true⟩ false (.more ⟨⟨3,10,W⟩,true⟩ true (.more ⟨⟨3,9,W⟩,true⟩ true (.last ⟨⟨3,-1,W⟩,false⟩ false))),
  .last ⟨⟨3,0,E⟩,false⟩ true,
  .more ⟨⟨3,11,E⟩,true⟩ false (.more ⟨⟨3,10,W⟩,true⟩ true (.more ⟨⟨3,9,W⟩,true⟩ true (.last ⟨⟨3,-2,W⟩,false⟩ false))),
  .more ⟨⟨3,-1,E⟩,false⟩ false (.last ⟨⟨3,-2,W⟩,false⟩ false),
  .last ⟨⟨3,-1,E⟩,false⟩ true,
  .more ⟨⟨3,0,E⟩,false⟩ false (.last ⟨⟨3,-1,W⟩,false⟩ false)]

def row89 : Layer := [
  .last ⟨⟨4,12,N⟩,true⟩ false,
  .last ⟨⟨4,11,N⟩,true⟩ false,
  .more ⟨⟨4,10,N⟩,true⟩ true (.last ⟨⟨4,10,S⟩,true⟩ true),
  .more ⟨⟨4,9,N⟩,true⟩ true (.more ⟨⟨4,-1,S⟩,false⟩ false (.last ⟨⟨4,0,S⟩,false⟩ true)),
  .last ⟨⟨4,11,N⟩,true⟩ false,
  .last ⟨⟨4,10,N⟩,true⟩ false,
  .more ⟨⟨4,9,N⟩,true⟩ true (.more ⟨⟨4,-2,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.last ⟨⟨4,-1,S⟩,false⟩ true)))),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false]

def row90 : Layer := [
  .more ⟨⟨5,11,E⟩,true⟩ false (.last ⟨⟨5,10,W⟩,true⟩ false),
  .more ⟨⟨5,10,E⟩,true⟩ false (.more ⟨⟨5,9,W⟩,true⟩ true (.more ⟨⟨5,8,W⟩,true⟩ true (.last ⟨⟨5,-1,W⟩,false⟩ false))),
  .last ⟨⟨5,0,E⟩,false⟩ true,
  .more ⟨⟨5,10,E⟩,true⟩ false (.more ⟨⟨5,9,W⟩,true⟩ true (.more ⟨⟨5,8,W⟩,true⟩ true (.last ⟨⟨5,-2,W⟩,false⟩ false))),
  .more ⟨⟨5,-1,E⟩,false⟩ false (.last ⟨⟨5,-2,W⟩,false⟩ false),
  .last ⟨⟨5,-1,E⟩,false⟩ true,
  .more ⟨⟨5,0,E⟩,false⟩ false (.last ⟨⟨5,-1,W⟩,false⟩ false)]

def row91 : Layer := [
  .last ⟨⟨6,11,N⟩,true⟩ false,
  .last ⟨⟨6,10,N⟩,true⟩ false,
  .more ⟨⟨6,9,N⟩,true⟩ true (.last ⟨⟨6,9,S⟩,true⟩ true),
  .more ⟨⟨6,8,N⟩,true⟩ true (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))),
  .last ⟨⟨6,10,N⟩,true⟩ false,
  .last ⟨⟨6,9,N⟩,true⟩ false,
  .more ⟨⟨6,8,N⟩,true⟩ true (.more ⟨⟨6,-2,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true)),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false]

def pump360 : Scheme where
  width := 3
  lateral := 0
  sPort := [
  (⟨⟨0,8,N⟩,true⟩,⟨⟨-1,8,W⟩,true⟩),
  (⟨⟨0,9,N⟩,true⟩,⟨⟨-1,-1,W⟩,false⟩),
  (⟨⟨0,8,N⟩,true⟩,⟨⟨-1,-2,W⟩,false⟩),
  (⟨⟨0,-1,N⟩,false⟩,⟨⟨-1,-2,W⟩,false⟩),
  (⟨⟨0,0,N⟩,false⟩,⟨⟨-1,-1,W⟩,false⟩)]
  uPort := [
  (⟨⟨0,10,E⟩,true⟩,⟨⟨-1,9,S⟩,true⟩),
  (⟨⟨0,9,E⟩,true⟩,⟨⟨-1,-1,S⟩,false⟩),
  (⟨⟨0,0,E⟩,false⟩,⟨⟨-1,-1,S⟩,false⟩),
  (⟨⟨0,0,E⟩,false⟩,⟨⟨-1,0,S⟩,false⟩),
  (⟨⟨0,1,E⟩,false⟩,⟨⟨-1,0,S⟩,false⟩),
  (⟨⟨0,9,E⟩,true⟩,⟨⟨-1,-2,S⟩,false⟩),
  (⟨⟨0,-1,E⟩,false⟩,⟨⟨-1,-1,S⟩,false⟩)]
  floorRow := row0
  foundation := [row1, row2, row3, row58, row59, row60, row61]
  outward := [row62, row63]
  bridge := [row85, row86, row87, row88, row89, row90, row91]
  inward := [row67, row68, row69, row70, row71, row72]
  cap := [row73, row74, row75, row76, row77, row78, row79, row80, row81, row82, row83, row84]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  foundation_ok := by decide +kernel
  outward_ok := by decide +kernel
  bridge_ok := by decide +kernel
  inward_ok := by decide +kernel
  cap_ok := by decide +kernel

theorem base360 : pump360.base=360 := by decide +kernel
theorem gain360 : pump360.gain=128 := by decide +kernel

def row92 : Layer := [
  .more ⟨⟨8,4,N⟩,false⟩ true (.last ⟨⟨8,5,S⟩,false⟩ true),
  .more ⟨⟨8,5,N⟩,false⟩ true (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,7,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.more ⟨⟨8,2,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)))))),
  .more ⟨⟨8,4,N⟩,false⟩ true (.more ⟨⟨8,5,S⟩,false⟩ false (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.last ⟨⟨8,1,S⟩,false⟩ true)))),
  .last ⟨⟨8,1,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false]

def row93 : Layer := [
  .last ⟨⟨9,5,E⟩,false⟩ true,
  .last ⟨⟨9,6,E⟩,false⟩ true,
  .more ⟨⟨9,7,E⟩,false⟩ false (.last ⟨⟨9,7,W⟩,false⟩ false),
  .more ⟨⟨9,8,E⟩,false⟩ false (.last ⟨⟨9,1,W⟩,false⟩ false),
  .more ⟨⟨9,2,E⟩,false⟩ false (.last ⟨⟨9,1,W⟩,false⟩ false),
  .last ⟨⟨9,2,E⟩,false⟩ true,
  .more ⟨⟨9,3,E⟩,false⟩ false (.last ⟨⟨9,2,W⟩,false⟩ false),
  .last ⟨⟨9,5,E⟩,false⟩ true,
  .last ⟨⟨9,6,E⟩,false⟩ true,
  .more ⟨⟨9,7,E⟩,false⟩ false (.last ⟨⟨9,0,W⟩,false⟩ false),
  .last ⟨⟨9,1,E⟩,false⟩ true]

def row94 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,10,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true)))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true))))))]

def row95 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.last ⟨⟨11,10,W⟩,false⟩ false),
  .more ⟨⟨11,11,E⟩,false⟩ false (.last ⟨⟨11,1,W⟩,false⟩ false),
  .last ⟨⟨11,2,E⟩,false⟩ true,
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.last ⟨⟨11,0,W⟩,false⟩ false),
  .more ⟨⟨11,1,E⟩,false⟩ false (.last ⟨⟨11,0,W⟩,false⟩ false),
  .last ⟨⟨11,1,E⟩,false⟩ true,
  .more ⟨⟨11,2,E⟩,false⟩ false (.last ⟨⟨11,1,W⟩,false⟩ false)]

def row96 : Layer := [
  .more ⟨⟨0,10,N⟩,true⟩ true (.last ⟨⟨0,11,S⟩,true⟩ true),
  .more ⟨⟨0,11,N⟩,true⟩ true (.more ⟨⟨0,12,S⟩,true⟩ false (.more ⟨⟨0,13,S⟩,true⟩ false (.more ⟨⟨0,1,S⟩,false⟩ false (.last ⟨⟨0,2,S⟩,false⟩ true)))),
  .more ⟨⟨0,10,N⟩,true⟩ true (.more ⟨⟨0,11,S⟩,true⟩ false (.more ⟨⟨0,12,S⟩,true⟩ false (.more ⟨⟨0,0,S⟩,false⟩ false (.more ⟨⟨0,0,S⟩,false⟩ false (.more ⟨⟨0,1,S⟩,false⟩ false (.last ⟨⟨0,1,S⟩,false⟩ true)))))),
  .last ⟨⟨0,1,N⟩,false⟩ false,
  .last ⟨⟨0,2,N⟩,false⟩ false]

def row97 : Layer := [
  .last ⟨⟨1,11,E⟩,true⟩ true,
  .last ⟨⟨1,12,E⟩,true⟩ true,
  .more ⟨⟨1,13,E⟩,true⟩ false (.last ⟨⟨1,13,W⟩,true⟩ false),
  .more ⟨⟨1,14,E⟩,true⟩ false (.last ⟨⟨1,1,W⟩,false⟩ false),
  .last ⟨⟨1,2,E⟩,false⟩ true,
  .last ⟨⟨1,11,E⟩,true⟩ true,
  .last ⟨⟨1,12,E⟩,true⟩ true,
  .more ⟨⟨1,13,E⟩,true⟩ false (.last ⟨⟨1,0,W⟩,false⟩ false),
  .more ⟨⟨1,1,E⟩,false⟩ false (.last ⟨⟨1,0,W⟩,false⟩ false),
  .last ⟨⟨1,1,E⟩,false⟩ true,
  .more ⟨⟨1,2,E⟩,false⟩ false (.last ⟨⟨1,1,W⟩,false⟩ false)]

def row98 : Layer := [
  .more ⟨⟨0,10,N⟩,true⟩ true (.last ⟨⟨0,11,S⟩,true⟩ true),
  .more ⟨⟨0,11,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,false⟩ false (.more ⟨⟨0,1,S⟩,false⟩ false (.more ⟨⟨0,2,S⟩,false⟩ false (.last ⟨⟨0,2,S⟩,false⟩ true)))),
  .more ⟨⟨0,10,N⟩,true⟩ true (.more ⟨⟨0,0,S⟩,false⟩ false (.last ⟨⟨0,1,S⟩,false⟩ true)),
  .last ⟨⟨0,1,N⟩,false⟩ false,
  .last ⟨⟨0,2,N⟩,false⟩ false]

def row99 : Layer := [
  .last ⟨⟨1,11,E⟩,true⟩ true,
  .more ⟨⟨1,12,E⟩,true⟩ false (.more ⟨⟨1,11,W⟩,true⟩ true (.more ⟨⟨1,10,W⟩,true⟩ true (.last ⟨⟨1,1,W⟩,false⟩ false))),
  .more ⟨⟨1,2,E⟩,false⟩ false (.last ⟨⟨1,1,W⟩,false⟩ false),
  .last ⟨⟨1,2,E⟩,false⟩ true,
  .more ⟨⟨1,3,E⟩,false⟩ false (.last ⟨⟨1,2,W⟩,false⟩ false),
  .more ⟨⟨1,11,E⟩,true⟩ false (.more ⟨⟨1,10,W⟩,true⟩ true (.last ⟨⟨1,0,W⟩,false⟩ false)),
  .last ⟨⟨1,1,E⟩,false⟩ true]

def row100 : Layer := [
  .last ⟨⟨2,12,N⟩,true⟩ false,
  .more ⟨⟨2,11,N⟩,true⟩ true (.last ⟨⟨2,11,S⟩,true⟩ true),
  .more ⟨⟨2,10,N⟩,true⟩ true (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,2,S⟩,false⟩ false (.last ⟨⟨2,2,S⟩,false⟩ true)))),
  .last ⟨⟨2,2,N⟩,false⟩ false,
  .last ⟨⟨2,3,N⟩,false⟩ false,
  .last ⟨⟨2,11,N⟩,true⟩ false,
  .more ⟨⟨2,10,N⟩,true⟩ true (.more ⟨⟨2,0,S⟩,false⟩ false (.last ⟨⟨2,1,S⟩,false⟩ true))]

def row101 : Layer := [
  .more ⟨⟨0,15,E⟩,true⟩ false (.last ⟨⟨0,14,W⟩,true⟩ false),
  .more ⟨⟨0,14,E⟩,true⟩ false (.more ⟨⟨0,13,W⟩,true⟩ true (.more ⟨⟨0,12,W⟩,true⟩ true (.last ⟨⟨0,1,W⟩,false⟩ false))),
  .more ⟨⟨0,2,E⟩,false⟩ false (.last ⟨⟨0,1,W⟩,false⟩ false),
  .last ⟨⟨0,2,E⟩,false⟩ true,
  .more ⟨⟨0,3,E⟩,false⟩ false (.last ⟨⟨0,2,W⟩,false⟩ false),
  .more ⟨⟨0,14,E⟩,true⟩ false (.more ⟨⟨0,13,W⟩,true⟩ true (.more ⟨⟨0,12,W⟩,true⟩ true (.last ⟨⟨0,0,W⟩,false⟩ false))),
  .last ⟨⟨0,1,E⟩,false⟩ true]

def row102 : Layer := [
  .last ⟨⟨1,15,N⟩,true⟩ false,
  .last ⟨⟨1,14,N⟩,true⟩ false,
  .more ⟨⟨1,13,N⟩,true⟩ true (.last ⟨⟨1,13,S⟩,true⟩ true),
  .more ⟨⟨1,12,N⟩,true⟩ true (.more ⟨⟨1,1,S⟩,false⟩ false (.last ⟨⟨1,2,S⟩,false⟩ true)),
  .last ⟨⟨1,2,N⟩,false⟩ false,
  .last ⟨⟨1,3,N⟩,false⟩ false,
  .last ⟨⟨1,14,N⟩,true⟩ false,
  .last ⟨⟨1,13,N⟩,true⟩ false,
  .more ⟨⟨1,12,N⟩,true⟩ true (.more ⟨⟨1,0,S⟩,false⟩ false (.more ⟨⟨1,0,S⟩,false⟩ false (.more ⟨⟨1,1,S⟩,false⟩ false (.last ⟨⟨1,1,S⟩,false⟩ true))))]

def row103 : Layer := [
  .more ⟨⟨2,14,E⟩,true⟩ false (.last ⟨⟨2,13,W⟩,true⟩ false),
  .more ⟨⟨2,13,E⟩,true⟩ false (.more ⟨⟨2,12,W⟩,true⟩ true (.more ⟨⟨2,11,W⟩,true⟩ true (.last ⟨⟨2,1,W⟩,false⟩ false))),
  .last ⟨⟨2,2,E⟩,false⟩ true,
  .more ⟨⟨2,13,E⟩,true⟩ false (.more ⟨⟨2,12,W⟩,true⟩ true (.more ⟨⟨2,11,W⟩,true⟩ true (.last ⟨⟨2,0,W⟩,false⟩ false))),
  .more ⟨⟨2,1,E⟩,false⟩ false (.last ⟨⟨2,0,W⟩,false⟩ false),
  .last ⟨⟨2,1,E⟩,false⟩ true,
  .more ⟨⟨2,2,E⟩,false⟩ false (.last ⟨⟨2,1,W⟩,false⟩ false)]

def row104 : Layer := [
  .last ⟨⟨3,14,N⟩,true⟩ false,
  .last ⟨⟨3,13,N⟩,true⟩ false,
  .more ⟨⟨3,12,N⟩,true⟩ true (.last ⟨⟨3,12,S⟩,true⟩ true),
  .more ⟨⟨3,11,N⟩,true⟩ true (.more ⟨⟨3,1,S⟩,false⟩ false (.last ⟨⟨3,2,S⟩,false⟩ true)),
  .last ⟨⟨3,13,N⟩,true⟩ false,
  .last ⟨⟨3,12,N⟩,true⟩ false,
  .more ⟨⟨3,11,N⟩,true⟩ true (.more ⟨⟨3,0,S⟩,false⟩ false (.more ⟨⟨3,0,S⟩,false⟩ false (.more ⟨⟨3,1,S⟩,false⟩ false (.last ⟨⟨3,1,S⟩,false⟩ true)))),
  .last ⟨⟨3,1,N⟩,false⟩ false,
  .last ⟨⟨3,2,N⟩,false⟩ false]

def row105 : Layer := [
  .more ⟨⟨4,13,E⟩,true⟩ false (.last ⟨⟨4,12,W⟩,true⟩ false),
  .more ⟨⟨4,12,E⟩,true⟩ false (.more ⟨⟨4,11,W⟩,true⟩ true (.more ⟨⟨4,10,W⟩,true⟩ true (.last ⟨⟨4,1,W⟩,false⟩ false))),
  .last ⟨⟨4,2,E⟩,false⟩ true,
  .more ⟨⟨4,12,E⟩,true⟩ false (.more ⟨⟨4,11,W⟩,true⟩ true (.more ⟨⟨4,10,W⟩,true⟩ true (.last ⟨⟨4,0,W⟩,false⟩ false))),
  .more ⟨⟨4,1,E⟩,false⟩ false (.last ⟨⟨4,0,W⟩,false⟩ false),
  .last ⟨⟨4,1,E⟩,false⟩ true,
  .more ⟨⟨4,2,E⟩,false⟩ false (.last ⟨⟨4,1,W⟩,false⟩ false)]

def row106 : Layer := [
  .last ⟨⟨5,13,N⟩,true⟩ false,
  .last ⟨⟨5,12,N⟩,true⟩ false,
  .more ⟨⟨5,11,N⟩,true⟩ true (.last ⟨⟨5,11,S⟩,true⟩ true),
  .more ⟨⟨5,10,N⟩,true⟩ true (.more ⟨⟨5,1,S⟩,false⟩ false (.more ⟨⟨5,1,S⟩,false⟩ false (.more ⟨⟨5,2,S⟩,false⟩ false (.last ⟨⟨5,2,S⟩,false⟩ true)))),
  .last ⟨⟨5,12,N⟩,true⟩ false,
  .last ⟨⟨5,11,N⟩,true⟩ false,
  .more ⟨⟨5,10,N⟩,true⟩ true (.more ⟨⟨5,0,S⟩,false⟩ false (.last ⟨⟨5,1,S⟩,false⟩ true)),
  .last ⟨⟨5,1,N⟩,false⟩ false,
  .last ⟨⟨5,2,N⟩,false⟩ false]

def row107 : Layer := [
  .more ⟨⟨0,12,E⟩,false⟩ false (.last ⟨⟨0,11,W⟩,false⟩ false),
  .more ⟨⟨0,11,E⟩,false⟩ false (.more ⟨⟨0,10,W⟩,false⟩ true (.more ⟨⟨0,9,W⟩,false⟩ true (.last ⟨⟨0,1,W⟩,false⟩ false))),
  .more ⟨⟨0,2,E⟩,false⟩ false (.last ⟨⟨0,1,W⟩,false⟩ false),
  .last ⟨⟨0,2,E⟩,false⟩ true,
  .more ⟨⟨0,3,E⟩,false⟩ false (.last ⟨⟨0,2,W⟩,false⟩ false),
  .more ⟨⟨0,11,E⟩,false⟩ false (.more ⟨⟨0,10,W⟩,false⟩ true (.more ⟨⟨0,9,W⟩,false⟩ true (.last ⟨⟨0,0,W⟩,false⟩ false))),
  .last ⟨⟨0,1,E⟩,false⟩ true]

def row108 : Layer := [
  .last ⟨⟨1,12,N⟩,false⟩ false,
  .last ⟨⟨1,11,N⟩,false⟩ false,
  .more ⟨⟨1,10,N⟩,false⟩ true (.last ⟨⟨1,10,S⟩,false⟩ true),
  .more ⟨⟨1,9,N⟩,false⟩ true (.more ⟨⟨1,1,S⟩,false⟩ false (.more ⟨⟨1,1,S⟩,false⟩ false (.last ⟨⟨1,2,S⟩,false⟩ true))),
  .last ⟨⟨1,2,N⟩,false⟩ false,
  .last ⟨⟨1,3,N⟩,false⟩ false,
  .last ⟨⟨1,11,N⟩,false⟩ false,
  .last ⟨⟨1,10,N⟩,false⟩ false,
  .more ⟨⟨1,9,N⟩,false⟩ true (.more ⟨⟨1,0,S⟩,false⟩ false (.more ⟨⟨1,0,S⟩,false⟩ false (.last ⟨⟨1,1,S⟩,false⟩ true)))]

def row109 : Layer := [
  .more ⟨⟨2,11,E⟩,false⟩ false (.last ⟨⟨2,10,W⟩,false⟩ false),
  .more ⟨⟨2,10,E⟩,false⟩ false (.more ⟨⟨2,2,W⟩,false⟩ true (.last ⟨⟨2,1,W⟩,false⟩ false)),
  .more ⟨⟨2,2,E⟩,false⟩ false (.last ⟨⟨2,1,W⟩,false⟩ false),
  .last ⟨⟨2,2,E⟩,false⟩ true,
  .more ⟨⟨2,10,E⟩,false⟩ false (.more ⟨⟨2,9,W⟩,false⟩ true (.more ⟨⟨2,8,W⟩,false⟩ true (.more ⟨⟨2,1,W⟩,false⟩ true (.last ⟨⟨2,0,W⟩,false⟩ false)))),
  .more ⟨⟨2,1,E⟩,false⟩ false (.last ⟨⟨2,0,W⟩,false⟩ false),
  .last ⟨⟨2,1,E⟩,false⟩ true]

def row110 : Layer := [
  .last ⟨⟨3,11,N⟩,false⟩ false,
  .more ⟨⟨3,10,N⟩,false⟩ true (.more ⟨⟨3,4,S⟩,false⟩ false (.last ⟨⟨3,3,S⟩,false⟩ true)),
  .last ⟨⟨3,2,N⟩,false⟩ false,
  .last ⟨⟨3,2,N⟩,false⟩ false,
  .last ⟨⟨3,10,N⟩,false⟩ false,
  .more ⟨⟨3,9,N⟩,false⟩ true (.last ⟨⟨3,9,S⟩,false⟩ true),
  .more ⟨⟨3,8,N⟩,false⟩ true (.more ⟨⟨3,3,S⟩,false⟩ false (.last ⟨⟨3,2,S⟩,false⟩ true)),
  .last ⟨⟨3,1,N⟩,false⟩ false,
  .last ⟨⟨3,1,N⟩,false⟩ false]

def row111 : Layer := [
  .more ⟨⟨4,11,E⟩,false⟩ false (.more ⟨⟨4,10,W⟩,false⟩ true (.more ⟨⟨4,9,W⟩,false⟩ true (.last ⟨⟨4,4,W⟩,false⟩ false))),
  .more ⟨⟨4,5,E⟩,false⟩ false (.more ⟨⟨4,4,W⟩,false⟩ true (.last ⟨⟨4,3,W⟩,false⟩ false)),
  .more ⟨⟨4,10,E⟩,false⟩ false (.last ⟨⟨4,9,W⟩,false⟩ false),
  .more ⟨⟨4,9,E⟩,false⟩ false (.more ⟨⟨4,8,W⟩,false⟩ true (.more ⟨⟨4,7,W⟩,false⟩ true (.last ⟨⟨4,3,W⟩,false⟩ false))),
  .more ⟨⟨4,4,E⟩,false⟩ false (.more ⟨⟨4,3,W⟩,false⟩ true (.last ⟨⟨4,2,W⟩,false⟩ false))]

def row112 : Layer := [
  .last ⟨⟨5,11,N⟩,false⟩ false,
  .last ⟨⟨5,10,N⟩,false⟩ false,
  .more ⟨⟨5,9,N⟩,false⟩ true (.more ⟨⟨5,5,S⟩,false⟩ false (.last ⟨⟨5,5,S⟩,false⟩ true)),
  .last ⟨⟨5,5,N⟩,false⟩ false,
  .last ⟨⟨5,4,N⟩,false⟩ false,
  .last ⟨⟨5,10,N⟩,false⟩ false,
  .last ⟨⟨5,9,N⟩,false⟩ false,
  .more ⟨⟨5,8,N⟩,false⟩ true (.last ⟨⟨5,8,S⟩,false⟩ true),
  .more ⟨⟨5,7,N⟩,false⟩ true (.more ⟨⟨5,4,S⟩,false⟩ false (.last ⟨⟨5,4,S⟩,false⟩ true)),
  .last ⟨⟨5,4,N⟩,false⟩ false,
  .last ⟨⟨5,3,N⟩,false⟩ false]

def row113 : Layer := [
  .more ⟨⟨6,10,E⟩,false⟩ false (.more ⟨⟨6,9,W⟩,false⟩ true (.more ⟨⟨6,6,W⟩,false⟩ true (.last ⟨⟨6,5,W⟩,false⟩ false))),
  .more ⟨⟨6,6,E⟩,false⟩ false (.last ⟨⟨6,5,W⟩,false⟩ false),
  .more ⟨⟨6,9,E⟩,false⟩ false (.last ⟨⟨6,8,W⟩,false⟩ false),
  .more ⟨⟨6,8,E⟩,false⟩ false (.more ⟨⟨6,7,W⟩,false⟩ true (.more ⟨⟨6,6,W⟩,false⟩ true (.more ⟨⟨6,6,W⟩,false⟩ true (.more ⟨⟨6,5,W⟩,false⟩ true (.last ⟨⟨6,4,W⟩,false⟩ false))))),
  .more ⟨⟨6,5,E⟩,false⟩ false (.last ⟨⟨6,4,W⟩,false⟩ false)]

def row114 : Layer := [
  .last ⟨⟨7,10,N⟩,false⟩ false,
  .more ⟨⟨7,9,N⟩,false⟩ true (.last ⟨⟨7,7,S⟩,false⟩ true),
  .last ⟨⟨7,6,N⟩,false⟩ false,
  .last ⟨⟨7,6,N⟩,false⟩ false,
  .last ⟨⟨7,9,N⟩,false⟩ false,
  .last ⟨⟨7,8,N⟩,false⟩ false,
  .last ⟨⟨7,7,N⟩,false⟩ false,
  .more ⟨⟨7,6,N⟩,false⟩ true (.more ⟨⟨7,6,S⟩,false⟩ false (.last ⟨⟨7,7,S⟩,false⟩ true)),
  .more ⟨⟨7,6,N⟩,false⟩ true (.last ⟨⟨7,6,S⟩,false⟩ true),
  .last ⟨⟨7,5,N⟩,false⟩ false,
  .last ⟨⟨7,5,N⟩,false⟩ false]

def row115 : Layer := [
  .more ⟨⟨8,10,E⟩,false⟩ false (.more ⟨⟨8,9,W⟩,false⟩ true (.more ⟨⟨8,8,W⟩,false⟩ true (.last ⟨⟨8,7,W⟩,false⟩ false))),
  .more ⟨⟨8,7,E⟩,false⟩ false (.last ⟨⟨8,6,W⟩,false⟩ false),
  .last ⟨⟨8,7,E⟩,false⟩ true,
  .more ⟨⟨8,7,E⟩,false⟩ false (.last ⟨⟨8,6,W⟩,false⟩ false)]

def row116 : Layer := [
  .last ⟨⟨9,10,N⟩,false⟩ false,
  .more ⟨⟨9,9,N⟩,false⟩ true (.more ⟨⟨9,9,S⟩,false⟩ false (.last ⟨⟨9,9,S⟩,false⟩ true)),
  .last ⟨⟨9,8,N⟩,false⟩ false,
  .last ⟨⟨9,7,N⟩,false⟩ false,
  .last ⟨⟨9,7,N⟩,false⟩ false]

def row117 : Layer := [
  .more ⟨⟨10,10,E⟩,false⟩ false (.last ⟨⟨10,9,W⟩,false⟩ false),
  .more ⟨⟨10,10,E⟩,false⟩ false (.last ⟨⟨10,9,W⟩,false⟩ false)]

def row118 : Layer := [
  .last ⟨⟨11,10,N⟩,false⟩ false,
  .last ⟨⟨11,10,N⟩,false⟩ false]

def pump344 : Scheme where
  width := 3
  lateral := 0
  sPort := [
  (⟨⟨0,10,N⟩,true⟩,⟨⟨-1,10,W⟩,true⟩),
  (⟨⟨0,11,N⟩,true⟩,⟨⟨-1,1,W⟩,false⟩),
  (⟨⟨0,10,N⟩,true⟩,⟨⟨-1,0,W⟩,false⟩),
  (⟨⟨0,1,N⟩,false⟩,⟨⟨-1,0,W⟩,false⟩),
  (⟨⟨0,2,N⟩,false⟩,⟨⟨-1,1,W⟩,false⟩)]
  uPort := [
  (⟨⟨0,12,E⟩,true⟩,⟨⟨-1,11,S⟩,true⟩),
  (⟨⟨0,11,E⟩,true⟩,⟨⟨-1,1,S⟩,false⟩),
  (⟨⟨0,2,E⟩,false⟩,⟨⟨-1,1,S⟩,false⟩),
  (⟨⟨0,2,E⟩,false⟩,⟨⟨-1,2,S⟩,false⟩),
  (⟨⟨0,3,E⟩,false⟩,⟨⟨-1,2,S⟩,false⟩),
  (⟨⟨0,11,E⟩,true⟩,⟨⟨-1,0,S⟩,false⟩),
  (⟨⟨0,1,E⟩,false⟩,⟨⟨-1,1,S⟩,false⟩)]
  floorRow := row0
  foundation := [row1, row15, row16, row17, row18, row19, row20, row92, row93, row94, row95]
  outward := [row96, row97]
  bridge := [row98, row99, row100]
  inward := [row101, row102, row103, row104, row105, row106]
  cap := [row107, row108, row109, row110, row111, row112, row113, row114, row115, row116, row117, row118]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  foundation_ok := by decide +kernel
  outward_ok := by decide +kernel
  bridge_ok := by decide +kernel
  inward_ok := by decide +kernel
  cap_ok := by decide +kernel

theorem base344 : pump344.base=344 := by decide +kernel
theorem gain344 : pump344.gain=128 := by decide +kernel

def row119 : Layer := [
  .more ⟨⟨0,10,N⟩,true⟩ true (.last ⟨⟨0,11,S⟩,true⟩ true),
  .more ⟨⟨0,11,N⟩,true⟩ true (.more ⟨⟨0,12,S⟩,true⟩ false (.more ⟨⟨0,1,S⟩,false⟩ false (.last ⟨⟨0,2,S⟩,false⟩ true))),
  .more ⟨⟨0,10,N⟩,true⟩ true (.more ⟨⟨0,11,S⟩,true⟩ false (.more ⟨⟨0,0,S⟩,false⟩ false (.more ⟨⟨0,0,S⟩,false⟩ false (.more ⟨⟨0,1,S⟩,false⟩ false (.last ⟨⟨0,1,S⟩,false⟩ true))))),
  .last ⟨⟨0,1,N⟩,false⟩ false,
  .last ⟨⟨0,2,N⟩,false⟩ false]

def row120 : Layer := [
  .last ⟨⟨1,11,E⟩,true⟩ true,
  .last ⟨⟨1,12,E⟩,true⟩ true,
  .more ⟨⟨1,13,E⟩,true⟩ false (.more ⟨⟨1,12,W⟩,true⟩ true (.last ⟨⟨1,1,W⟩,false⟩ false)),
  .last ⟨⟨1,2,E⟩,false⟩ true,
  .last ⟨⟨1,11,E⟩,true⟩ true,
  .more ⟨⟨1,12,E⟩,true⟩ false (.last ⟨⟨1,0,W⟩,false⟩ false),
  .more ⟨⟨1,1,E⟩,false⟩ false (.last ⟨⟨1,0,W⟩,false⟩ false),
  .last ⟨⟨1,1,E⟩,false⟩ true,
  .more ⟨⟨1,2,E⟩,false⟩ false (.last ⟨⟨1,1,W⟩,false⟩ false)]

def row121 : Layer := [
  .more ⟨⟨2,13,N⟩,true⟩ true (.last ⟨⟨2,13,S⟩,true⟩ true),
  .more ⟨⟨2,12,N⟩,true⟩ true (.more ⟨⟨2,1,S⟩,false⟩ false (.last ⟨⟨2,2,S⟩,false⟩ true)),
  .more ⟨⟨2,12,N⟩,true⟩ true (.more ⟨⟨2,0,S⟩,false⟩ false (.more ⟨⟨2,0,S⟩,false⟩ false (.more ⟨⟨2,1,S⟩,false⟩ false (.last ⟨⟨2,1,S⟩,false⟩ true)))),
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .last ⟨⟨2,2,N⟩,false⟩ false]

def row122 : Layer := [
  .more ⟨⟨3,14,E⟩,true⟩ false (.last ⟨⟨3,13,W⟩,true⟩ false),
  .more ⟨⟨3,13,E⟩,true⟩ false (.more ⟨⟨3,12,W⟩,true⟩ true (.more ⟨⟨3,11,W⟩,true⟩ true (.last ⟨⟨3,1,W⟩,false⟩ false))),
  .last ⟨⟨3,2,E⟩,false⟩ true,
  .more ⟨⟨3,13,E⟩,true⟩ false (.more ⟨⟨3,12,W⟩,true⟩ true (.more ⟨⟨3,11,W⟩,true⟩ true (.last ⟨⟨3,0,W⟩,false⟩ false))),
  .more ⟨⟨3,1,E⟩,false⟩ false (.last ⟨⟨3,0,W⟩,false⟩ false),
  .last ⟨⟨3,1,E⟩,false⟩ true,
  .more ⟨⟨3,2,E⟩,false⟩ false (.last ⟨⟨3,1,W⟩,false⟩ false)]

def row123 : Layer := [
  .last ⟨⟨4,14,N⟩,true⟩ false,
  .last ⟨⟨4,13,N⟩,true⟩ false,
  .more ⟨⟨4,12,N⟩,true⟩ true (.last ⟨⟨4,12,S⟩,true⟩ true),
  .more ⟨⟨4,11,N⟩,true⟩ true (.more ⟨⟨4,1,S⟩,false⟩ false (.last ⟨⟨4,2,S⟩,false⟩ true)),
  .last ⟨⟨4,13,N⟩,true⟩ false,
  .last ⟨⟨4,12,N⟩,true⟩ false,
  .more ⟨⟨4,11,N⟩,true⟩ true (.more ⟨⟨4,0,S⟩,false⟩ false (.more ⟨⟨4,0,S⟩,false⟩ false (.more ⟨⟨4,1,S⟩,false⟩ false (.last ⟨⟨4,1,S⟩,false⟩ true)))),
  .last ⟨⟨4,1,N⟩,false⟩ false,
  .last ⟨⟨4,2,N⟩,false⟩ false]

def row124 : Layer := [
  .more ⟨⟨5,13,E⟩,true⟩ false (.last ⟨⟨5,12,W⟩,true⟩ false),
  .more ⟨⟨5,12,E⟩,true⟩ false (.more ⟨⟨5,11,W⟩,true⟩ true (.more ⟨⟨5,10,W⟩,true⟩ true (.last ⟨⟨5,1,W⟩,false⟩ false))),
  .last ⟨⟨5,2,E⟩,false⟩ true,
  .more ⟨⟨5,12,E⟩,true⟩ false (.more ⟨⟨5,11,W⟩,true⟩ true (.more ⟨⟨5,10,W⟩,true⟩ true (.last ⟨⟨5,0,W⟩,false⟩ false))),
  .more ⟨⟨5,1,E⟩,false⟩ false (.last ⟨⟨5,0,W⟩,false⟩ false),
  .last ⟨⟨5,1,E⟩,false⟩ true,
  .more ⟨⟨5,2,E⟩,false⟩ false (.last ⟨⟨5,1,W⟩,false⟩ false)]

def row125 : Layer := [
  .last ⟨⟨6,13,N⟩,true⟩ false,
  .last ⟨⟨6,12,N⟩,true⟩ false,
  .more ⟨⟨6,11,N⟩,true⟩ true (.last ⟨⟨6,11,S⟩,true⟩ true),
  .more ⟨⟨6,10,N⟩,true⟩ true (.more ⟨⟨6,1,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.more ⟨⟨6,2,S⟩,false⟩ false (.last ⟨⟨6,2,S⟩,false⟩ true)))),
  .last ⟨⟨6,12,N⟩,true⟩ false,
  .last ⟨⟨6,11,N⟩,true⟩ false,
  .more ⟨⟨6,10,N⟩,true⟩ true (.more ⟨⟨6,0,S⟩,false⟩ false (.last ⟨⟨6,1,S⟩,false⟩ true)),
  .last ⟨⟨6,1,N⟩,false⟩ false,
  .last ⟨⟨6,2,N⟩,false⟩ false]

def pump408 : Scheme where
  width := 3
  lateral := 0
  sPort := [
  (⟨⟨0,10,N⟩,true⟩,⟨⟨-1,10,W⟩,true⟩),
  (⟨⟨0,11,N⟩,true⟩,⟨⟨-1,1,W⟩,false⟩),
  (⟨⟨0,10,N⟩,true⟩,⟨⟨-1,0,W⟩,false⟩),
  (⟨⟨0,1,N⟩,false⟩,⟨⟨-1,0,W⟩,false⟩),
  (⟨⟨0,2,N⟩,false⟩,⟨⟨-1,1,W⟩,false⟩)]
  uPort := [
  (⟨⟨0,12,E⟩,true⟩,⟨⟨-1,11,S⟩,true⟩),
  (⟨⟨0,11,E⟩,true⟩,⟨⟨-1,1,S⟩,false⟩),
  (⟨⟨0,2,E⟩,false⟩,⟨⟨-1,1,S⟩,false⟩),
  (⟨⟨0,2,E⟩,false⟩,⟨⟨-1,2,S⟩,false⟩),
  (⟨⟨0,3,E⟩,false⟩,⟨⟨-1,2,S⟩,false⟩),
  (⟨⟨0,11,E⟩,true⟩,⟨⟨-1,0,S⟩,false⟩),
  (⟨⟨0,1,E⟩,false⟩,⟨⟨-1,1,S⟩,false⟩)]
  floorRow := row0
  foundation := [row1, row15, row16, row17, row18, row19, row20, row92, row93, row94, row95]
  outward := [row96, row97]
  bridge := [row119, row120, row121, row122, row123, row124, row125]
  inward := [row101, row102, row103, row104, row105, row106]
  cap := [row107, row108, row109, row110, row111, row112, row113, row114, row115, row116, row117, row118]
  floor_ok := ground_ok
  floor_port := ground_port
  floor_line := ground_line
  foundation_ok := by decide +kernel
  outward_ok := by decide +kernel
  bridge_ok := by decide +kernel
  inward_ok := by decide +kernel
  cap_ok := by decide +kernel

theorem base408 : pump408.base=408 := by decide +kernel
theorem gain408 : pump408.gain=128 := by decide +kernel

end Diagonal
