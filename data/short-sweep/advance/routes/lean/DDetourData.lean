import DRealize

/-! Literal rows for the four base cases and the six-level return. -/
namespace Diagonal.Choice.Detour
open Dir
set_option maxRecDepth 8192
set_option maxHeartbeats 40000000

def extra0 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))]

def extra1 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.more ⟨⟨1,1,W⟩,true⟩ true (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false))),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,-7,E⟩,false⟩ false (.last ⟨⟨1,-8,W⟩,false⟩ false),
  .more ⟨⟨1,1,E⟩,true⟩ false (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-10,W⟩,false⟩ false)),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def extra2 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))]

def extra3 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))]

def extra4 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.more ⟨⟨1,1,W⟩,true⟩ true (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false))),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,1,E⟩,true⟩ false (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-10,W⟩,false⟩ false)),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true,
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false)]

def extra5 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra6 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def extra7 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra8 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra9 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra10 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))]

def extra11 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.more ⟨⟨1,-8,W⟩,false⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false)),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,1,E⟩,true⟩ false (.last ⟨⟨1,1,W⟩,true⟩ false),
  .more ⟨⟨1,2,E⟩,true⟩ false (.more ⟨⟨1,-9,W⟩,false⟩ true (.last ⟨⟨1,-10,W⟩,false⟩ false)),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def extra12 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,2,S⟩,true⟩ false (.more ⟨⟨2,1,S⟩,true⟩ false (.last ⟨⟨2,-7,S⟩,false⟩ true))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,2,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,3,S⟩,true⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-9,N⟩,false⟩ false]

def extra13 : Layer := [
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,3,W⟩,true⟩ true (.last ⟨⟨3,2,W⟩,true⟩ false)),
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.last ⟨⟨3,1,W⟩,true⟩ false)),
  .more ⟨⟨3,2,E⟩,true⟩ false (.last ⟨⟨3,-7,W⟩,false⟩ false),
  .last ⟨⟨3,2,E⟩,true⟩ true,
  .last ⟨⟨3,3,E⟩,true⟩ true,
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,3,W⟩,true⟩ true (.more ⟨⟨3,2,W⟩,true⟩ true (.last ⟨⟨3,-8,W⟩,false⟩ false)))]

def extra14 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,3,N⟩,true⟩ true (.last ⟨⟨4,3,S⟩,true⟩ true),
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-7,S⟩,false⟩ false (.more ⟨⟨4,-7,S⟩,false⟩ false (.more ⟨⟨4,-6,S⟩,false⟩ false (.last ⟨⟨4,-6,S⟩,false⟩ true)))),
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-7,S⟩,false⟩ true))]

def extra15 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))]

def extra16 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.more ⟨⟨1,2,W⟩,true⟩ true (.more ⟨⟨1,1,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false))),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,1,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true,
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false)]

def extra17 : Layer := [
  .last ⟨⟨2,3,N⟩,true⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.last ⟨⟨2,2,S⟩,true⟩ true),
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra18 : Layer := [
  .more ⟨⟨3,3,E⟩,true⟩ false (.last ⟨⟨3,2,W⟩,true⟩ false),
  .more ⟨⟨3,2,E⟩,true⟩ false (.more ⟨⟨3,1,W⟩,true⟩ true (.more ⟨⟨3,0,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,2,E⟩,true⟩ false (.more ⟨⟨3,1,W⟩,true⟩ true (.more ⟨⟨3,0,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true,
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false)]

def extra19 : Layer := [
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.last ⟨⟨4,1,S⟩,true⟩ true),
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .last ⟨⟨4,1,N⟩,true⟩ false,
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra20 : Layer := [
  .last ⟨⟨2,3,N⟩,true⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.last ⟨⟨2,2,S⟩,true⟩ true),
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra21 : Layer := [
  .more ⟨⟨3,3,E⟩,true⟩ false (.last ⟨⟨3,2,W⟩,true⟩ false),
  .more ⟨⟨3,2,E⟩,true⟩ false (.more ⟨⟨3,1,W⟩,true⟩ true (.more ⟨⟨3,0,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,-7,E⟩,false⟩ false (.last ⟨⟨3,-8,W⟩,false⟩ false),
  .more ⟨⟨3,2,E⟩,true⟩ false (.more ⟨⟨3,1,W⟩,true⟩ true (.more ⟨⟨3,0,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def extra22 : Layer := [
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.last ⟨⟨4,1,S⟩,true⟩ true),
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .last ⟨⟨4,1,N⟩,true⟩ false,
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))]

def extra23 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))]

def extra24 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.more ⟨⟨1,2,W⟩,true⟩ true (.more ⟨⟨1,1,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false))),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,-7,E⟩,false⟩ false (.last ⟨⟨1,-8,W⟩,false⟩ false),
  .more ⟨⟨1,1,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def extra25 : Layer := [
  .last ⟨⟨2,3,N⟩,true⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.last ⟨⟨2,2,S⟩,true⟩ true),
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))]

def extra26 : Layer := [
  .last ⟨⟨2,3,N⟩,true⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.last ⟨⟨2,2,S⟩,true⟩ true),
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def extra27 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,3,N⟩,true⟩ true (.last ⟨⟨4,3,S⟩,true⟩ true),
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-7,S⟩,false⟩ false (.last ⟨⟨4,-6,S⟩,false⟩ true)),
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-8,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.more ⟨⟨4,-7,S⟩,false⟩ false (.last ⟨⟨4,-7,S⟩,false⟩ true))))]

def extra28 : Layer := [
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.last ⟨⟨4,1,S⟩,true⟩ true),
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .last ⟨⟨4,1,N⟩,true⟩ false,
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)))),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra29 : Layer := [
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.last ⟨⟨4,1,S⟩,true⟩ true),
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .last ⟨⟨4,1,N⟩,true⟩ false,
  .more ⟨⟨4,0,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))))]

def extra30 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra31 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra32 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra33 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))]

def extra34 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,3,W⟩,true⟩ false),
  .more ⟨⟨1,4,E⟩,true⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,-7,E⟩,false⟩ false (.last ⟨⟨1,-8,W⟩,false⟩ false),
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def extra35 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))]

def extra36 : Layer := [
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .more ⟨⟨3,5,E⟩,true⟩ false (.more ⟨⟨3,-8,W⟩,false⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false)),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,3,W⟩,true⟩ true (.more ⟨⟨3,-9,W⟩,false⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def extra37 : Layer := [
  .more ⟨⟨4,5,N⟩,true⟩ true (.more ⟨⟨4,2,S⟩,true⟩ false (.more ⟨⟨4,1,S⟩,true⟩ false (.last ⟨⟨4,-7,S⟩,false⟩ true))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .more ⟨⟨4,4,N⟩,true⟩ true (.last ⟨⟨4,4,S⟩,true⟩ true),
  .more ⟨⟨4,3,N⟩,true⟩ true (.last ⟨⟨4,-8,S⟩,false⟩ true),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-9,N⟩,false⟩ false]

def extra38 : Layer := [
  .more ⟨⟨5,6,E⟩,true⟩ false (.more ⟨⟨5,5,W⟩,true⟩ true (.more ⟨⟨5,4,W⟩,true⟩ true (.more ⟨⟨5,3,W⟩,true⟩ true (.last ⟨⟨5,2,W⟩,true⟩ false)))),
  .more ⟨⟨5,3,E⟩,true⟩ false (.more ⟨⟨5,2,W⟩,true⟩ true (.last ⟨⟨5,1,W⟩,true⟩ false)),
  .more ⟨⟨5,2,E⟩,true⟩ false (.last ⟨⟨5,-7,W⟩,false⟩ false),
  .more ⟨⟨5,5,E⟩,true⟩ false (.last ⟨⟨5,4,W⟩,true⟩ false),
  .more ⟨⟨5,4,E⟩,true⟩ false (.more ⟨⟨5,3,W⟩,true⟩ true (.more ⟨⟨5,2,W⟩,true⟩ true (.last ⟨⟨5,-8,W⟩,false⟩ false)))]

def extra39 : Layer := [
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,3,N⟩,true⟩ true (.last ⟨⟨6,3,S⟩,true⟩ true),
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.more ⟨⟨6,-7,S⟩,false⟩ false (.more ⟨⟨6,-7,S⟩,false⟩ false (.more ⟨⟨6,-6,S⟩,false⟩ false (.last ⟨⟨6,-6,S⟩,false⟩ true)))),
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-7,S⟩,false⟩ true))]

def extra40 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))))]

def extra41 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,3,W⟩,true⟩ false),
  .more ⟨⟨1,4,E⟩,true⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true,
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false)]

def extra42 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra43 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))))]

def extra44 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.more ⟨⟨1,2,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false)),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true,
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false)]

def extra45 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra46 : Layer := [
  .more ⟨⟨3,4,E⟩,true⟩ false (.last ⟨⟨3,3,W⟩,true⟩ false),
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true,
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false)]

def extra47 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)))),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra48 : Layer := [
  .more ⟨⟨5,3,E⟩,true⟩ false (.last ⟨⟨5,2,W⟩,true⟩ false),
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .more ⟨⟨5,-9,E⟩,false⟩ false (.last ⟨⟨5,-10,W⟩,false⟩ false),
  .last ⟨⟨5,-9,E⟩,false⟩ true,
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false)]

def extra49 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def extra50 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra51 : Layer := [
  .more ⟨⟨5,3,E⟩,true⟩ false (.last ⟨⟨5,2,W⟩,true⟩ false),
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,-7,E⟩,false⟩ false (.last ⟨⟨5,-8,W⟩,false⟩ false),
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .last ⟨⟨5,-9,E⟩,false⟩ true]

def extra52 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))]

def extra53 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra54 : Layer := [
  .more ⟨⟨3,4,E⟩,true⟩ false (.last ⟨⟨3,3,W⟩,true⟩ false),
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,-7,E⟩,false⟩ false (.last ⟨⟨3,-8,W⟩,false⟩ false),
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def extra55 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))))]

def extra56 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))]

def extra57 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))]

def extra58 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.more ⟨⟨1,2,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false)),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,-7,E⟩,false⟩ false (.last ⟨⟨1,-8,W⟩,false⟩ false),
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def extra59 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def extra60 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))]

def extra61 : Layer := [
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,3,N⟩,true⟩ true (.last ⟨⟨6,3,S⟩,true⟩ true),
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.more ⟨⟨6,-7,S⟩,false⟩ false (.last ⟨⟨6,-6,S⟩,false⟩ true)),
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.more ⟨⟨6,-8,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.more ⟨⟨6,-7,S⟩,false⟩ false (.last ⟨⟨6,-7,S⟩,false⟩ true))))]

def extra62 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)))),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def extra63 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))))]

def extra64 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra65 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra66 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra67 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra68 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def extra69 : Layer := [
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .last ⟨⟨3,5,E⟩,true⟩ true,
  .more ⟨⟨3,6,E⟩,true⟩ false (.more ⟨⟨3,5,W⟩,true⟩ true (.more ⟨⟨3,4,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,4,E⟩,true⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true,
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false)]

def extra70 : Layer := [
  .last ⟨⟨4,6,N⟩,true⟩ false,
  .more ⟨⟨4,5,N⟩,true⟩ true (.last ⟨⟨4,5,S⟩,true⟩ true),
  .more ⟨⟨4,4,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true))),
  .more ⟨⟨4,4,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra71 : Layer := [
  .more ⟨⟨5,6,E⟩,true⟩ false (.last ⟨⟨5,5,W⟩,true⟩ false),
  .more ⟨⟨5,5,E⟩,true⟩ false (.more ⟨⟨5,-8,W⟩,false⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false)),
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,5,E⟩,true⟩ false (.more ⟨⟨5,4,W⟩,true⟩ true (.more ⟨⟨5,3,W⟩,true⟩ true (.more ⟨⟨5,-9,W⟩,false⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false)))),
  .more ⟨⟨5,-9,E⟩,false⟩ false (.last ⟨⟨5,-10,W⟩,false⟩ false),
  .last ⟨⟨5,-9,E⟩,false⟩ true]

def extra72 : Layer := [
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,2,S⟩,true⟩ false (.more ⟨⟨6,1,S⟩,true⟩ false (.last ⟨⟨6,-7,S⟩,false⟩ true))),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .more ⟨⟨6,4,N⟩,true⟩ true (.last ⟨⟨6,4,S⟩,true⟩ true),
  .more ⟨⟨6,3,N⟩,true⟩ true (.last ⟨⟨6,-8,S⟩,false⟩ true),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-9,N⟩,false⟩ false]

def extra73 : Layer := [
  .more ⟨⟨7,6,E⟩,true⟩ false (.more ⟨⟨7,5,W⟩,true⟩ true (.more ⟨⟨7,4,W⟩,true⟩ true (.more ⟨⟨7,3,W⟩,true⟩ true (.last ⟨⟨7,2,W⟩,true⟩ false)))),
  .more ⟨⟨7,3,E⟩,true⟩ false (.more ⟨⟨7,2,W⟩,true⟩ true (.last ⟨⟨7,1,W⟩,true⟩ false)),
  .more ⟨⟨7,2,E⟩,true⟩ false (.last ⟨⟨7,-7,W⟩,false⟩ false),
  .more ⟨⟨7,5,E⟩,true⟩ false (.last ⟨⟨7,4,W⟩,true⟩ false),
  .more ⟨⟨7,4,E⟩,true⟩ false (.more ⟨⟨7,3,W⟩,true⟩ true (.more ⟨⟨7,2,W⟩,true⟩ true (.last ⟨⟨7,-8,W⟩,false⟩ false)))]

def extra74 : Layer := [
  .last ⟨⟨8,6,N⟩,true⟩ false,
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,3,N⟩,true⟩ true (.last ⟨⟨8,3,S⟩,true⟩ true),
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-7,S⟩,false⟩ false (.more ⟨⟨8,-7,S⟩,false⟩ false (.more ⟨⟨8,-6,S⟩,false⟩ false (.last ⟨⟨8,-6,S⟩,false⟩ true)))),
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-8,S⟩,false⟩ false (.last ⟨⟨8,-7,S⟩,false⟩ true))]

def extra75 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))]

def extra76 : Layer := [
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .last ⟨⟨3,5,E⟩,true⟩ true,
  .more ⟨⟨3,6,E⟩,true⟩ false (.more ⟨⟨3,5,W⟩,true⟩ true (.more ⟨⟨3,4,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,-7,E⟩,false⟩ false (.last ⟨⟨3,-8,W⟩,false⟩ false),
  .more ⟨⟨3,4,E⟩,true⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def extra77 : Layer := [
  .last ⟨⟨4,6,N⟩,true⟩ false,
  .more ⟨⟨4,5,N⟩,true⟩ true (.last ⟨⟨4,5,S⟩,true⟩ true),
  .more ⟨⟨4,4,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .more ⟨⟨4,4,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)))]

def extra78 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra79 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))))),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra80 : Layer := [
  .last ⟨⟨8,6,N⟩,true⟩ false,
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,3,N⟩,true⟩ true (.last ⟨⟨8,3,S⟩,true⟩ true),
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-7,S⟩,false⟩ false (.last ⟨⟨8,-6,S⟩,false⟩ true)),
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-8,S⟩,false⟩ false (.more ⟨⟨8,-8,S⟩,false⟩ false (.more ⟨⟨8,-7,S⟩,false⟩ false (.last ⟨⟨8,-7,S⟩,false⟩ true))))]

def extra81 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))]

def extra82 : Layer := [
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .last ⟨⟨3,5,E⟩,true⟩ true,
  .more ⟨⟨3,6,E⟩,true⟩ false (.more ⟨⟨3,-8,W⟩,false⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false)),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,-9,W⟩,false⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false)),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def extra83 : Layer := [
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,3,S⟩,true⟩ false (.more ⟨⟨4,2,S⟩,true⟩ false (.last ⟨⟨4,-7,S⟩,false⟩ true))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .more ⟨⟨4,4,N⟩,true⟩ true (.last ⟨⟨4,-8,S⟩,false⟩ true),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-9,N⟩,false⟩ false]

def extra84 : Layer := [
  .more ⟨⟨5,7,E⟩,true⟩ false (.more ⟨⟨5,6,W⟩,true⟩ true (.more ⟨⟨5,5,W⟩,true⟩ true (.more ⟨⟨5,4,W⟩,true⟩ true (.last ⟨⟨5,3,W⟩,true⟩ false)))),
  .more ⟨⟨5,4,E⟩,true⟩ false (.more ⟨⟨5,3,W⟩,true⟩ true (.last ⟨⟨5,2,W⟩,true⟩ false)),
  .more ⟨⟨5,3,E⟩,true⟩ false (.last ⟨⟨5,-7,W⟩,false⟩ false),
  .more ⟨⟨5,5,E⟩,true⟩ false (.more ⟨⟨5,4,W⟩,true⟩ true (.more ⟨⟨5,3,W⟩,true⟩ true (.last ⟨⟨5,-8,W⟩,false⟩ false)))]

def extra85 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .more ⟨⟨6,4,N⟩,true⟩ true (.last ⟨⟨6,4,S⟩,true⟩ true),
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,3,N⟩,true⟩ true (.more ⟨⟨6,-7,S⟩,false⟩ false (.last ⟨⟨6,-6,S⟩,false⟩ true)),
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .more ⟨⟨6,3,N⟩,true⟩ true (.more ⟨⟨6,-8,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.more ⟨⟨6,-7,S⟩,false⟩ false (.last ⟨⟨6,-7,S⟩,false⟩ true))))]

def extra86 : Layer := [
  .more ⟨⟨7,5,E⟩,true⟩ false (.last ⟨⟨7,4,W⟩,true⟩ false),
  .more ⟨⟨7,4,E⟩,true⟩ false (.more ⟨⟨7,3,W⟩,true⟩ true (.more ⟨⟨7,2,W⟩,true⟩ true (.last ⟨⟨7,-7,W⟩,false⟩ false))),
  .last ⟨⟨7,-6,E⟩,false⟩ true,
  .more ⟨⟨7,4,E⟩,true⟩ false (.more ⟨⟨7,3,W⟩,true⟩ true (.more ⟨⟨7,2,W⟩,true⟩ true (.last ⟨⟨7,-8,W⟩,false⟩ false))),
  .more ⟨⟨7,-7,E⟩,false⟩ false (.last ⟨⟨7,-8,W⟩,false⟩ false),
  .last ⟨⟨7,-7,E⟩,false⟩ true,
  .more ⟨⟨7,-6,E⟩,false⟩ false (.last ⟨⟨7,-7,W⟩,false⟩ false)]

def extra87 : Layer := [
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .more ⟨⟨8,3,N⟩,true⟩ true (.last ⟨⟨8,3,S⟩,true⟩ true),
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-7,S⟩,false⟩ false (.more ⟨⟨8,-7,S⟩,false⟩ false (.more ⟨⟨8,-6,S⟩,false⟩ false (.last ⟨⟨8,-6,S⟩,false⟩ true)))),
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-8,S⟩,false⟩ false (.last ⟨⟨8,-7,S⟩,false⟩ true)),
  .last ⟨⟨8,-7,N⟩,false⟩ false,
  .last ⟨⟨8,-6,N⟩,false⟩ false]

def extra88 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .more ⟨⟨6,4,N⟩,true⟩ true (.last ⟨⟨6,4,S⟩,true⟩ true),
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,3,N⟩,true⟩ true (.more ⟨⟨6,-7,S⟩,false⟩ false (.more ⟨⟨6,-7,S⟩,false⟩ false (.more ⟨⟨6,-6,S⟩,false⟩ false (.last ⟨⟨6,-6,S⟩,false⟩ true)))),
  .last ⟨⟨6,5,N⟩,true⟩ false,
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .more ⟨⟨6,3,N⟩,true⟩ true (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-7,S⟩,false⟩ true))]

def extra89 : Layer := [
  .more ⟨⟨7,5,E⟩,true⟩ false (.last ⟨⟨7,4,W⟩,true⟩ false),
  .more ⟨⟨7,4,E⟩,true⟩ false (.more ⟨⟨7,3,W⟩,true⟩ true (.more ⟨⟨7,2,W⟩,true⟩ true (.last ⟨⟨7,-7,W⟩,false⟩ false))),
  .more ⟨⟨7,-6,E⟩,false⟩ false (.last ⟨⟨7,-7,W⟩,false⟩ false),
  .last ⟨⟨7,-6,E⟩,false⟩ true,
  .more ⟨⟨7,-5,E⟩,false⟩ false (.last ⟨⟨7,-6,W⟩,false⟩ false),
  .more ⟨⟨7,4,E⟩,true⟩ false (.more ⟨⟨7,3,W⟩,true⟩ true (.more ⟨⟨7,2,W⟩,true⟩ true (.last ⟨⟨7,-8,W⟩,false⟩ false))),
  .last ⟨⟨7,-7,E⟩,false⟩ true]

def extra90 : Layer := [
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .more ⟨⟨8,3,N⟩,true⟩ true (.last ⟨⟨8,3,S⟩,true⟩ true),
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-7,S⟩,false⟩ false (.more ⟨⟨8,-7,S⟩,false⟩ false (.more ⟨⟨8,-6,S⟩,false⟩ false (.last ⟨⟨8,-6,S⟩,false⟩ true)))),
  .last ⟨⟨8,-6,N⟩,false⟩ false,
  .last ⟨⟨8,-5,N⟩,false⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-8,S⟩,false⟩ false (.last ⟨⟨8,-7,S⟩,false⟩ true))]

def extra91 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra92 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))))]

def extra93 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true,
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false)]

def extra94 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra95 : Layer := [
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,3,W⟩,true⟩ true (.more ⟨⟨3,2,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,3,W⟩,true⟩ true (.more ⟨⟨3,2,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true,
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false)]

def extra96 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .more ⟨⟨4,3,N⟩,true⟩ true (.last ⟨⟨4,3,S⟩,true⟩ true),
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)))),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra97 : Layer := [
  .more ⟨⟨5,4,E⟩,true⟩ false (.last ⟨⟨5,3,W⟩,true⟩ false),
  .more ⟨⟨5,3,E⟩,true⟩ false (.more ⟨⟨5,2,W⟩,true⟩ true (.more ⟨⟨5,1,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,3,E⟩,true⟩ false (.more ⟨⟨5,2,W⟩,true⟩ true (.more ⟨⟨5,1,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .more ⟨⟨5,-9,E⟩,false⟩ false (.last ⟨⟨5,-10,W⟩,false⟩ false),
  .last ⟨⟨5,-9,E⟩,false⟩ true,
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false)]

def extra98 : Layer := [
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.last ⟨⟨6,2,S⟩,true⟩ true),
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)))),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def extra99 : Layer := [
  .more ⟨⟨7,3,E⟩,true⟩ false (.last ⟨⟨7,2,W⟩,true⟩ false),
  .more ⟨⟨7,2,E⟩,true⟩ false (.more ⟨⟨7,1,W⟩,true⟩ true (.more ⟨⟨7,0,W⟩,true⟩ true (.last ⟨⟨7,-9,W⟩,false⟩ false))),
  .last ⟨⟨7,-8,E⟩,false⟩ true,
  .more ⟨⟨7,2,E⟩,true⟩ false (.more ⟨⟨7,1,W⟩,true⟩ true (.more ⟨⟨7,0,W⟩,true⟩ true (.last ⟨⟨7,-10,W⟩,false⟩ false))),
  .more ⟨⟨7,-9,E⟩,false⟩ false (.last ⟨⟨7,-10,W⟩,false⟩ false),
  .last ⟨⟨7,-9,E⟩,false⟩ true,
  .more ⟨⟨7,-8,E⟩,false⟩ false (.last ⟨⟨7,-9,W⟩,false⟩ false)]

def extra100 : Layer := [
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .more ⟨⟨8,1,N⟩,true⟩ true (.last ⟨⟨8,1,S⟩,true⟩ true),
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-9,S⟩,false⟩ false (.more ⟨⟨8,-9,S⟩,false⟩ false (.more ⟨⟨8,-8,S⟩,false⟩ false (.last ⟨⟨8,-8,S⟩,false⟩ true)))),
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .last ⟨⟨8,1,N⟩,true⟩ false,
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-10,S⟩,false⟩ false (.last ⟨⟨8,-9,S⟩,false⟩ true)),
  .last ⟨⟨8,-9,N⟩,false⟩ false,
  .last ⟨⟨8,-8,N⟩,false⟩ false]

def extra101 : Layer := [
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.last ⟨⟨6,2,S⟩,true⟩ true),
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def extra102 : Layer := [
  .more ⟨⟨7,3,E⟩,true⟩ false (.last ⟨⟨7,2,W⟩,true⟩ false),
  .more ⟨⟨7,2,E⟩,true⟩ false (.more ⟨⟨7,1,W⟩,true⟩ true (.more ⟨⟨7,0,W⟩,true⟩ true (.last ⟨⟨7,-9,W⟩,false⟩ false))),
  .more ⟨⟨7,-8,E⟩,false⟩ false (.last ⟨⟨7,-9,W⟩,false⟩ false),
  .last ⟨⟨7,-8,E⟩,false⟩ true,
  .more ⟨⟨7,-7,E⟩,false⟩ false (.last ⟨⟨7,-8,W⟩,false⟩ false),
  .more ⟨⟨7,2,E⟩,true⟩ false (.more ⟨⟨7,1,W⟩,true⟩ true (.more ⟨⟨7,0,W⟩,true⟩ true (.last ⟨⟨7,-10,W⟩,false⟩ false))),
  .last ⟨⟨7,-9,E⟩,false⟩ true]

def extra103 : Layer := [
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .more ⟨⟨8,1,N⟩,true⟩ true (.last ⟨⟨8,1,S⟩,true⟩ true),
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-9,S⟩,false⟩ false (.more ⟨⟨8,-9,S⟩,false⟩ false (.more ⟨⟨8,-8,S⟩,false⟩ false (.last ⟨⟨8,-8,S⟩,false⟩ true)))),
  .last ⟨⟨8,-8,N⟩,false⟩ false,
  .last ⟨⟨8,-7,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .last ⟨⟨8,1,N⟩,true⟩ false,
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-10,S⟩,false⟩ false (.last ⟨⟨8,-9,S⟩,false⟩ true))]

def extra104 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .more ⟨⟨4,3,N⟩,true⟩ true (.last ⟨⟨4,3,S⟩,true⟩ true),
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra105 : Layer := [
  .more ⟨⟨5,4,E⟩,true⟩ false (.last ⟨⟨5,3,W⟩,true⟩ false),
  .more ⟨⟨5,3,E⟩,true⟩ false (.more ⟨⟨5,2,W⟩,true⟩ true (.more ⟨⟨5,1,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,-7,E⟩,false⟩ false (.last ⟨⟨5,-8,W⟩,false⟩ false),
  .more ⟨⟨5,3,E⟩,true⟩ false (.more ⟨⟨5,2,W⟩,true⟩ true (.more ⟨⟨5,1,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .last ⟨⟨5,-9,E⟩,false⟩ true]

def extra106 : Layer := [
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.last ⟨⟨6,2,S⟩,true⟩ true),
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))))]

def extra107 : Layer := [
  .last ⟨⟨6,4,N⟩,true⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .more ⟨⟨6,2,N⟩,true⟩ true (.last ⟨⟨6,2,S⟩,true⟩ true),
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))]

def extra108 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra109 : Layer := [
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,3,W⟩,true⟩ true (.more ⟨⟨3,2,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,-7,E⟩,false⟩ false (.last ⟨⟨3,-8,W⟩,false⟩ false),
  .more ⟨⟨3,4,E⟩,true⟩ false (.more ⟨⟨3,3,W⟩,true⟩ true (.more ⟨⟨3,2,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def extra110 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .more ⟨⟨4,3,N⟩,true⟩ true (.last ⟨⟨4,3,S⟩,true⟩ true),
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))))]

def extra111 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .more ⟨⟨4,3,N⟩,true⟩ true (.last ⟨⟨4,3,S⟩,true⟩ true),
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))]

def extra112 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))]

def extra113 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,-7,E⟩,false⟩ false (.last ⟨⟨1,-8,W⟩,false⟩ false),
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def extra114 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))]

def extra115 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def extra116 : Layer := [
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .more ⟨⟨8,3,N⟩,true⟩ true (.last ⟨⟨8,3,S⟩,true⟩ true),
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-7,S⟩,false⟩ false (.last ⟨⟨8,-6,S⟩,false⟩ true)),
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-8,S⟩,false⟩ false (.more ⟨⟨8,-8,S⟩,false⟩ false (.more ⟨⟨8,-7,S⟩,false⟩ false (.last ⟨⟨8,-7,S⟩,false⟩ true)))),
  .last ⟨⟨8,-7,N⟩,false⟩ false,
  .last ⟨⟨8,-6,N⟩,false⟩ false]

def extra117 : Layer := [
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .more ⟨⟨8,3,N⟩,true⟩ true (.last ⟨⟨8,3,S⟩,true⟩ true),
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-7,S⟩,false⟩ false (.last ⟨⟨8,-6,S⟩,false⟩ true)),
  .last ⟨⟨8,-6,N⟩,false⟩ false,
  .last ⟨⟨8,-5,N⟩,false⟩ false,
  .last ⟨⟨8,4,N⟩,true⟩ false,
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .more ⟨⟨8,2,N⟩,true⟩ true (.more ⟨⟨8,-8,S⟩,false⟩ false (.more ⟨⟨8,-8,S⟩,false⟩ false (.more ⟨⟨8,-7,S⟩,false⟩ false (.last ⟨⟨8,-7,S⟩,false⟩ true))))]

def extra118 : Layer := [
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .more ⟨⟨8,1,N⟩,true⟩ true (.last ⟨⟨8,1,S⟩,true⟩ true),
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-9,S⟩,false⟩ false (.last ⟨⟨8,-8,S⟩,false⟩ true)),
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .last ⟨⟨8,1,N⟩,true⟩ false,
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-10,S⟩,false⟩ false (.more ⟨⟨8,-10,S⟩,false⟩ false (.more ⟨⟨8,-9,S⟩,false⟩ false (.last ⟨⟨8,-9,S⟩,false⟩ true)))),
  .last ⟨⟨8,-9,N⟩,false⟩ false,
  .last ⟨⟨8,-8,N⟩,false⟩ false]

def extra119 : Layer := [
  .last ⟨⟨8,3,N⟩,true⟩ false,
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .more ⟨⟨8,1,N⟩,true⟩ true (.last ⟨⟨8,1,S⟩,true⟩ true),
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-9,S⟩,false⟩ false (.last ⟨⟨8,-8,S⟩,false⟩ true)),
  .last ⟨⟨8,-8,N⟩,false⟩ false,
  .last ⟨⟨8,-7,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,true⟩ false,
  .last ⟨⟨8,1,N⟩,true⟩ false,
  .more ⟨⟨8,0,N⟩,true⟩ true (.more ⟨⟨8,-10,S⟩,false⟩ false (.more ⟨⟨8,-10,S⟩,false⟩ false (.more ⟨⟨8,-9,S⟩,false⟩ false (.last ⟨⟨8,-9,S⟩,false⟩ true))))]

def extra120 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra121 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def extra122 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,4,S⟩,true⟩ false (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def extra123 : Layer := [
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .last ⟨⟨3,5,E⟩,true⟩ true,
  .more ⟨⟨3,6,E⟩,true⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,-7,E⟩,false⟩ false (.last ⟨⟨3,-8,W⟩,false⟩ false),
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .last ⟨⟨3,5,E⟩,true⟩ true,
  .more ⟨⟨3,6,E⟩,true⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def extra124 : Layer := [
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))]

def extra125 : Layer := [
  .more ⟨⟨5,7,E⟩,true⟩ false (.more ⟨⟨5,6,W⟩,true⟩ true (.more ⟨⟨5,5,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,-7,E⟩,false⟩ false (.last ⟨⟨5,-8,W⟩,false⟩ false),
  .more ⟨⟨5,7,E⟩,true⟩ false (.more ⟨⟨5,6,W⟩,true⟩ true (.more ⟨⟨5,5,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .last ⟨⟨5,-9,E⟩,false⟩ true]

def extra126 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .more ⟨⟨6,6,N⟩,true⟩ true (.last ⟨⟨6,6,S⟩,true⟩ true),
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true))),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)))]

def extra127 : Layer := [
  .more ⟨⟨7,7,E⟩,true⟩ false (.last ⟨⟨7,6,W⟩,true⟩ false),
  .more ⟨⟨7,6,E⟩,true⟩ false (.more ⟨⟨7,-8,W⟩,false⟩ true (.last ⟨⟨7,-9,W⟩,false⟩ false)),
  .more ⟨⟨7,-8,E⟩,false⟩ false (.last ⟨⟨7,-9,W⟩,false⟩ false),
  .last ⟨⟨7,-8,E⟩,false⟩ true,
  .more ⟨⟨7,6,E⟩,true⟩ false (.more ⟨⟨7,5,W⟩,true⟩ true (.more ⟨⟨7,4,W⟩,true⟩ true (.more ⟨⟨7,-9,W⟩,false⟩ true (.last ⟨⟨7,-10,W⟩,false⟩ false)))),
  .more ⟨⟨7,-9,E⟩,false⟩ false (.last ⟨⟨7,-10,W⟩,false⟩ false),
  .last ⟨⟨7,-9,E⟩,false⟩ true]

def extra128 : Layer := [
  .last ⟨⟨8,7,N⟩,true⟩ false,
  .more ⟨⟨8,6,N⟩,true⟩ true (.more ⟨⟨8,3,S⟩,true⟩ false (.more ⟨⟨8,2,S⟩,true⟩ false (.last ⟨⟨8,-7,S⟩,false⟩ true))),
  .last ⟨⟨8,-8,N⟩,false⟩ false,
  .last ⟨⟨8,-8,N⟩,false⟩ false,
  .last ⟨⟨8,6,N⟩,true⟩ false,
  .more ⟨⟨8,5,N⟩,true⟩ true (.last ⟨⟨8,5,S⟩,true⟩ true),
  .more ⟨⟨8,4,N⟩,true⟩ true (.last ⟨⟨8,-8,S⟩,false⟩ true),
  .last ⟨⟨8,-9,N⟩,false⟩ false,
  .last ⟨⟨8,-9,N⟩,false⟩ false]

def extra129 : Layer := [
  .more ⟨⟨9,7,E⟩,true⟩ false (.more ⟨⟨9,6,W⟩,true⟩ true (.more ⟨⟨9,5,W⟩,true⟩ true (.more ⟨⟨9,4,W⟩,true⟩ true (.last ⟨⟨9,3,W⟩,true⟩ false)))),
  .more ⟨⟨9,4,E⟩,true⟩ false (.more ⟨⟨9,3,W⟩,true⟩ true (.last ⟨⟨9,2,W⟩,true⟩ false)),
  .more ⟨⟨9,3,E⟩,true⟩ false (.last ⟨⟨9,-7,W⟩,false⟩ false),
  .more ⟨⟨9,6,E⟩,true⟩ false (.last ⟨⟨9,5,W⟩,true⟩ false),
  .more ⟨⟨9,5,E⟩,true⟩ false (.more ⟨⟨9,4,W⟩,true⟩ true (.more ⟨⟨9,3,W⟩,true⟩ true (.last ⟨⟨9,-8,W⟩,false⟩ false)))]

def extra130 : Layer := [
  .last ⟨⟨10,7,N⟩,true⟩ false,
  .last ⟨⟨10,6,N⟩,true⟩ false,
  .last ⟨⟨10,5,N⟩,true⟩ false,
  .last ⟨⟨10,4,N⟩,true⟩ false,
  .more ⟨⟨10,4,N⟩,true⟩ true (.last ⟨⟨10,4,S⟩,true⟩ true),
  .last ⟨⟨10,3,N⟩,true⟩ false,
  .more ⟨⟨10,3,N⟩,true⟩ true (.more ⟨⟨10,-7,S⟩,false⟩ false (.last ⟨⟨10,-6,S⟩,false⟩ true)),
  .last ⟨⟨10,6,N⟩,true⟩ false,
  .last ⟨⟨10,5,N⟩,true⟩ false,
  .last ⟨⟨10,4,N⟩,true⟩ false,
  .more ⟨⟨10,3,N⟩,true⟩ true (.more ⟨⟨10,-8,S⟩,false⟩ false (.more ⟨⟨10,-8,S⟩,false⟩ false (.more ⟨⟨10,-7,S⟩,false⟩ false (.last ⟨⟨10,-7,S⟩,false⟩ true))))]

def extra131 : Layer := [
  .more ⟨⟨11,5,E⟩,true⟩ false (.last ⟨⟨11,4,W⟩,true⟩ false),
  .more ⟨⟨11,4,E⟩,true⟩ false (.more ⟨⟨11,3,W⟩,true⟩ true (.more ⟨⟨11,2,W⟩,true⟩ true (.last ⟨⟨11,-7,W⟩,false⟩ false))),
  .last ⟨⟨11,-6,E⟩,false⟩ true,
  .more ⟨⟨11,4,E⟩,true⟩ false (.more ⟨⟨11,3,W⟩,true⟩ true (.more ⟨⟨11,2,W⟩,true⟩ true (.last ⟨⟨11,-8,W⟩,false⟩ false))),
  .more ⟨⟨11,-7,E⟩,false⟩ false (.last ⟨⟨11,-8,W⟩,false⟩ false),
  .last ⟨⟨11,-7,E⟩,false⟩ true,
  .more ⟨⟨11,-6,E⟩,false⟩ false (.last ⟨⟨11,-7,W⟩,false⟩ false)]

def extra132 : Layer := [
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .more ⟨⟨12,3,N⟩,true⟩ true (.last ⟨⟨12,3,S⟩,true⟩ true),
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-7,S⟩,false⟩ false (.more ⟨⟨12,-7,S⟩,false⟩ false (.more ⟨⟨12,-6,S⟩,false⟩ false (.last ⟨⟨12,-6,S⟩,false⟩ true)))),
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-8,S⟩,false⟩ false (.last ⟨⟨12,-7,S⟩,false⟩ true)),
  .last ⟨⟨12,-7,N⟩,false⟩ false,
  .last ⟨⟨12,-6,N⟩,false⟩ false]

def extra133 : Layer := [
  .last ⟨⟨10,7,N⟩,true⟩ false,
  .last ⟨⟨10,6,N⟩,true⟩ false,
  .last ⟨⟨10,5,N⟩,true⟩ false,
  .last ⟨⟨10,4,N⟩,true⟩ false,
  .more ⟨⟨10,4,N⟩,true⟩ true (.last ⟨⟨10,4,S⟩,true⟩ true),
  .last ⟨⟨10,3,N⟩,true⟩ false,
  .more ⟨⟨10,3,N⟩,true⟩ true (.more ⟨⟨10,-7,S⟩,false⟩ false (.more ⟨⟨10,-7,S⟩,false⟩ false (.more ⟨⟨10,-6,S⟩,false⟩ false (.last ⟨⟨10,-6,S⟩,false⟩ true)))),
  .last ⟨⟨10,6,N⟩,true⟩ false,
  .last ⟨⟨10,5,N⟩,true⟩ false,
  .last ⟨⟨10,4,N⟩,true⟩ false,
  .more ⟨⟨10,3,N⟩,true⟩ true (.more ⟨⟨10,-8,S⟩,false⟩ false (.last ⟨⟨10,-7,S⟩,false⟩ true))]

def extra134 : Layer := [
  .more ⟨⟨11,5,E⟩,true⟩ false (.last ⟨⟨11,4,W⟩,true⟩ false),
  .more ⟨⟨11,4,E⟩,true⟩ false (.more ⟨⟨11,3,W⟩,true⟩ true (.more ⟨⟨11,2,W⟩,true⟩ true (.last ⟨⟨11,-7,W⟩,false⟩ false))),
  .more ⟨⟨11,-6,E⟩,false⟩ false (.last ⟨⟨11,-7,W⟩,false⟩ false),
  .last ⟨⟨11,-6,E⟩,false⟩ true,
  .more ⟨⟨11,-5,E⟩,false⟩ false (.last ⟨⟨11,-6,W⟩,false⟩ false),
  .more ⟨⟨11,4,E⟩,true⟩ false (.more ⟨⟨11,3,W⟩,true⟩ true (.more ⟨⟨11,2,W⟩,true⟩ true (.last ⟨⟨11,-8,W⟩,false⟩ false))),
  .last ⟨⟨11,-7,E⟩,false⟩ true]

def extra135 : Layer := [
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .more ⟨⟨12,3,N⟩,true⟩ true (.last ⟨⟨12,3,S⟩,true⟩ true),
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-7,S⟩,false⟩ false (.more ⟨⟨12,-7,S⟩,false⟩ false (.more ⟨⟨12,-6,S⟩,false⟩ false (.last ⟨⟨12,-6,S⟩,false⟩ true)))),
  .last ⟨⟨12,-6,N⟩,false⟩ false,
  .last ⟨⟨12,-5,N⟩,false⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-8,S⟩,false⟩ false (.last ⟨⟨12,-7,S⟩,false⟩ true))]

def extra136 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .more ⟨⟨6,6,N⟩,true⟩ true (.last ⟨⟨6,6,S⟩,true⟩ true),
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))))]

def extra137 : Layer := [
  .more ⟨⟨7,7,E⟩,true⟩ false (.last ⟨⟨7,6,W⟩,true⟩ false),
  .more ⟨⟨7,6,E⟩,true⟩ false (.more ⟨⟨7,5,W⟩,true⟩ true (.more ⟨⟨7,4,W⟩,true⟩ true (.last ⟨⟨7,-9,W⟩,false⟩ false))),
  .last ⟨⟨7,-8,E⟩,false⟩ true,
  .more ⟨⟨7,6,E⟩,true⟩ false (.more ⟨⟨7,5,W⟩,true⟩ true (.more ⟨⟨7,4,W⟩,true⟩ true (.last ⟨⟨7,-10,W⟩,false⟩ false))),
  .more ⟨⟨7,-9,E⟩,false⟩ false (.last ⟨⟨7,-10,W⟩,false⟩ false),
  .last ⟨⟨7,-9,E⟩,false⟩ true,
  .more ⟨⟨7,-8,E⟩,false⟩ false (.last ⟨⟨7,-9,W⟩,false⟩ false)]

def extra138 : Layer := [
  .last ⟨⟨8,7,N⟩,true⟩ false,
  .last ⟨⟨8,6,N⟩,true⟩ false,
  .more ⟨⟨8,5,N⟩,true⟩ true (.last ⟨⟨8,5,S⟩,true⟩ true),
  .more ⟨⟨8,4,N⟩,true⟩ true (.more ⟨⟨8,-9,S⟩,false⟩ false (.more ⟨⟨8,-9,S⟩,false⟩ false (.last ⟨⟨8,-8,S⟩,false⟩ true))),
  .last ⟨⟨8,6,N⟩,true⟩ false,
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .more ⟨⟨8,4,N⟩,true⟩ true (.more ⟨⟨8,-10,S⟩,false⟩ false (.more ⟨⟨8,-10,S⟩,false⟩ false (.last ⟨⟨8,-9,S⟩,false⟩ true))),
  .last ⟨⟨8,-9,N⟩,false⟩ false,
  .last ⟨⟨8,-8,N⟩,false⟩ false]

def extra139 : Layer := [
  .more ⟨⟨9,6,E⟩,true⟩ false (.last ⟨⟨9,5,W⟩,true⟩ false),
  .more ⟨⟨9,5,E⟩,true⟩ false (.more ⟨⟨9,-8,W⟩,false⟩ true (.last ⟨⟨9,-9,W⟩,false⟩ false)),
  .more ⟨⟨9,-8,E⟩,false⟩ false (.last ⟨⟨9,-9,W⟩,false⟩ false),
  .last ⟨⟨9,-8,E⟩,false⟩ true,
  .more ⟨⟨9,5,E⟩,true⟩ false (.more ⟨⟨9,4,W⟩,true⟩ true (.more ⟨⟨9,3,W⟩,true⟩ true (.more ⟨⟨9,-9,W⟩,false⟩ true (.last ⟨⟨9,-10,W⟩,false⟩ false)))),
  .more ⟨⟨9,-9,E⟩,false⟩ false (.last ⟨⟨9,-10,W⟩,false⟩ false),
  .last ⟨⟨9,-9,E⟩,false⟩ true]

def extra140 : Layer := [
  .last ⟨⟨10,6,N⟩,true⟩ false,
  .more ⟨⟨10,5,N⟩,true⟩ true (.more ⟨⟨10,2,S⟩,true⟩ false (.more ⟨⟨10,1,S⟩,true⟩ false (.last ⟨⟨10,-7,S⟩,false⟩ true))),
  .last ⟨⟨10,-8,N⟩,false⟩ false,
  .last ⟨⟨10,-8,N⟩,false⟩ false,
  .last ⟨⟨10,5,N⟩,true⟩ false,
  .more ⟨⟨10,4,N⟩,true⟩ true (.last ⟨⟨10,4,S⟩,true⟩ true),
  .more ⟨⟨10,3,N⟩,true⟩ true (.last ⟨⟨10,-8,S⟩,false⟩ true),
  .last ⟨⟨10,-9,N⟩,false⟩ false,
  .last ⟨⟨10,-9,N⟩,false⟩ false]

def extra141 : Layer := [
  .more ⟨⟨11,6,E⟩,true⟩ false (.more ⟨⟨11,5,W⟩,true⟩ true (.more ⟨⟨11,4,W⟩,true⟩ true (.more ⟨⟨11,3,W⟩,true⟩ true (.last ⟨⟨11,2,W⟩,true⟩ false)))),
  .more ⟨⟨11,3,E⟩,true⟩ false (.more ⟨⟨11,2,W⟩,true⟩ true (.last ⟨⟨11,1,W⟩,true⟩ false)),
  .more ⟨⟨11,2,E⟩,true⟩ false (.last ⟨⟨11,-7,W⟩,false⟩ false),
  .more ⟨⟨11,5,E⟩,true⟩ false (.last ⟨⟨11,4,W⟩,true⟩ false),
  .more ⟨⟨11,4,E⟩,true⟩ false (.more ⟨⟨11,3,W⟩,true⟩ true (.more ⟨⟨11,2,W⟩,true⟩ true (.last ⟨⟨11,-8,W⟩,false⟩ false)))]

def extra142 : Layer := [
  .last ⟨⟨12,6,N⟩,true⟩ false,
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,3,N⟩,true⟩ true (.last ⟨⟨12,3,S⟩,true⟩ true),
  .last ⟨⟨12,2,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-7,S⟩,false⟩ false (.more ⟨⟨12,-7,S⟩,false⟩ false (.more ⟨⟨12,-6,S⟩,false⟩ false (.last ⟨⟨12,-6,S⟩,false⟩ true)))),
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-8,S⟩,false⟩ false (.last ⟨⟨12,-7,S⟩,false⟩ true))]

def extra143 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .more ⟨⟨6,6,N⟩,true⟩ true (.last ⟨⟨6,6,S⟩,true⟩ true),
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))]

def extra144 : Layer := [
  .more ⟨⟨7,7,E⟩,true⟩ false (.last ⟨⟨7,6,W⟩,true⟩ false),
  .more ⟨⟨7,6,E⟩,true⟩ false (.more ⟨⟨7,5,W⟩,true⟩ true (.more ⟨⟨7,4,W⟩,true⟩ true (.last ⟨⟨7,-9,W⟩,false⟩ false))),
  .more ⟨⟨7,-8,E⟩,false⟩ false (.last ⟨⟨7,-9,W⟩,false⟩ false),
  .last ⟨⟨7,-8,E⟩,false⟩ true,
  .more ⟨⟨7,-7,E⟩,false⟩ false (.last ⟨⟨7,-8,W⟩,false⟩ false),
  .more ⟨⟨7,6,E⟩,true⟩ false (.more ⟨⟨7,5,W⟩,true⟩ true (.more ⟨⟨7,4,W⟩,true⟩ true (.last ⟨⟨7,-10,W⟩,false⟩ false))),
  .last ⟨⟨7,-9,E⟩,false⟩ true]

def extra145 : Layer := [
  .last ⟨⟨8,7,N⟩,true⟩ false,
  .last ⟨⟨8,6,N⟩,true⟩ false,
  .more ⟨⟨8,5,N⟩,true⟩ true (.last ⟨⟨8,5,S⟩,true⟩ true),
  .more ⟨⟨8,4,N⟩,true⟩ true (.more ⟨⟨8,-9,S⟩,false⟩ false (.more ⟨⟨8,-9,S⟩,false⟩ false (.last ⟨⟨8,-8,S⟩,false⟩ true))),
  .last ⟨⟨8,-8,N⟩,false⟩ false,
  .last ⟨⟨8,-7,N⟩,false⟩ false,
  .last ⟨⟨8,6,N⟩,true⟩ false,
  .last ⟨⟨8,5,N⟩,true⟩ false,
  .more ⟨⟨8,4,N⟩,true⟩ true (.more ⟨⟨8,-10,S⟩,false⟩ false (.more ⟨⟨8,-10,S⟩,false⟩ false (.last ⟨⟨8,-9,S⟩,false⟩ true)))]

def extra146 : Layer := [
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))))]

def extra147 : Layer := [
  .more ⟨⟨5,7,E⟩,true⟩ false (.more ⟨⟨5,6,W⟩,true⟩ true (.more ⟨⟨5,5,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,7,E⟩,true⟩ false (.more ⟨⟨5,6,W⟩,true⟩ true (.more ⟨⟨5,5,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .more ⟨⟨5,-9,E⟩,false⟩ false (.last ⟨⟨5,-10,W⟩,false⟩ false),
  .last ⟨⟨5,-9,E⟩,false⟩ true,
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false)]

def extra148 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .more ⟨⟨6,6,N⟩,true⟩ true (.last ⟨⟨6,6,S⟩,true⟩ true),
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true))),
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def extra149 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .more ⟨⟨6,6,N⟩,true⟩ true (.last ⟨⟨6,6,S⟩,true⟩ true),
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)))),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def extra150 : Layer := [
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .more ⟨⟨6,6,N⟩,true⟩ true (.last ⟨⟨6,6,S⟩,true⟩ true),
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,7,N⟩,true⟩ false,
  .last ⟨⟨6,6,N⟩,true⟩ false,
  .more ⟨⟨6,5,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def extra151 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,4,S⟩,true⟩ false (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))))]

def extra152 : Layer := [
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .last ⟨⟨3,5,E⟩,true⟩ true,
  .more ⟨⟨3,6,E⟩,true⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .last ⟨⟨3,4,E⟩,true⟩ true,
  .last ⟨⟨3,5,E⟩,true⟩ true,
  .more ⟨⟨3,6,E⟩,true⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true,
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false)]

def extra153 : Layer := [
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra154 : Layer := [
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .more ⟨⟨4,6,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)))),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def extra155 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))))),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,4,S⟩,true⟩ false (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra156 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,4,S⟩,true⟩ true),
  .more ⟨⟨2,4,N⟩,true⟩ true (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true))),
  .more ⟨⟨2,3,N⟩,true⟩ true (.more ⟨⟨2,4,S⟩,true⟩ false (.more ⟨⟨2,5,S⟩,true⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def extra157 : Layer := [
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .more ⟨⟨12,3,N⟩,true⟩ true (.last ⟨⟨12,3,S⟩,true⟩ true),
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-7,S⟩,false⟩ false (.last ⟨⟨12,-6,S⟩,false⟩ true)),
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-8,S⟩,false⟩ false (.more ⟨⟨12,-8,S⟩,false⟩ false (.more ⟨⟨12,-7,S⟩,false⟩ false (.last ⟨⟨12,-7,S⟩,false⟩ true)))),
  .last ⟨⟨12,-7,N⟩,false⟩ false,
  .last ⟨⟨12,-6,N⟩,false⟩ false]

def extra158 : Layer := [
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .more ⟨⟨12,3,N⟩,true⟩ true (.last ⟨⟨12,3,S⟩,true⟩ true),
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-7,S⟩,false⟩ false (.last ⟨⟨12,-6,S⟩,false⟩ true)),
  .last ⟨⟨12,-6,N⟩,false⟩ false,
  .last ⟨⟨12,-5,N⟩,false⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-8,S⟩,false⟩ false (.more ⟨⟨12,-8,S⟩,false⟩ false (.more ⟨⟨12,-7,S⟩,false⟩ false (.last ⟨⟨12,-7,S⟩,false⟩ true))))]

def extra159 : Layer := [
  .last ⟨⟨12,6,N⟩,true⟩ false,
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,3,N⟩,true⟩ true (.last ⟨⟨12,3,S⟩,true⟩ true),
  .last ⟨⟨12,2,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-7,S⟩,false⟩ false (.last ⟨⟨12,-6,S⟩,false⟩ true)),
  .last ⟨⟨12,5,N⟩,true⟩ false,
  .last ⟨⟨12,4,N⟩,true⟩ false,
  .last ⟨⟨12,3,N⟩,true⟩ false,
  .more ⟨⟨12,2,N⟩,true⟩ true (.more ⟨⟨12,-8,S⟩,false⟩ false (.more ⟨⟨12,-8,S⟩,false⟩ false (.more ⟨⟨12,-7,S⟩,false⟩ false (.last ⟨⟨12,-7,S⟩,false⟩ true))))]

def extra160 : Layer := [
  .more ⟨⟨0,6,E⟩,true⟩ false (.last ⟨⟨0,5,W⟩,true⟩ false),
  .more ⟨⟨0,5,E⟩,true⟩ false (.more ⟨⟨0,4,W⟩,true⟩ true (.more ⟨⟨0,3,W⟩,true⟩ true (.last ⟨⟨0,-10,W⟩,false⟩ false))),
  .more ⟨⟨0,-9,E⟩,false⟩ false (.last ⟨⟨0,-10,W⟩,false⟩ false),
  .last ⟨⟨0,-9,E⟩,false⟩ true,
  .more ⟨⟨0,-8,E⟩,false⟩ false (.last ⟨⟨0,-9,W⟩,false⟩ false),
  .more ⟨⟨0,5,E⟩,true⟩ false (.more ⟨⟨0,4,W⟩,true⟩ true (.more ⟨⟨0,3,W⟩,true⟩ true (.last ⟨⟨0,-11,W⟩,false⟩ false))),
  .last ⟨⟨0,-10,E⟩,false⟩ true]

def extra161 : Layer := [
  .last ⟨⟨1,6,N⟩,true⟩ false,
  .last ⟨⟨1,5,N⟩,true⟩ false,
  .more ⟨⟨1,4,N⟩,true⟩ true (.last ⟨⟨1,4,S⟩,true⟩ true),
  .more ⟨⟨1,3,N⟩,true⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true))),
  .last ⟨⟨1,-9,N⟩,false⟩ false,
  .last ⟨⟨1,-8,N⟩,false⟩ false,
  .last ⟨⟨1,5,N⟩,true⟩ false,
  .last ⟨⟨1,4,N⟩,true⟩ false,
  .more ⟨⟨1,3,N⟩,true⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-11,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true)))]

def extra162 : Layer := [
  .more ⟨⟨2,5,E⟩,true⟩ false (.last ⟨⟨2,4,W⟩,true⟩ false),
  .more ⟨⟨2,4,E⟩,true⟩ false (.more ⟨⟨2,-9,W⟩,false⟩ true (.last ⟨⟨2,-10,W⟩,false⟩ false)),
  .more ⟨⟨2,-9,E⟩,false⟩ false (.last ⟨⟨2,-10,W⟩,false⟩ false),
  .last ⟨⟨2,-9,E⟩,false⟩ true,
  .more ⟨⟨2,4,E⟩,true⟩ false (.more ⟨⟨2,3,W⟩,true⟩ true (.more ⟨⟨2,2,W⟩,true⟩ true (.more ⟨⟨2,-10,W⟩,false⟩ true (.last ⟨⟨2,-11,W⟩,false⟩ false)))),
  .more ⟨⟨2,-10,E⟩,false⟩ false (.last ⟨⟨2,-11,W⟩,false⟩ false),
  .last ⟨⟨2,-10,E⟩,false⟩ true]

def extra163 : Layer := [
  .last ⟨⟨3,5,N⟩,true⟩ false,
  .more ⟨⟨3,4,N⟩,true⟩ true (.more ⟨⟨3,1,S⟩,true⟩ false (.more ⟨⟨3,0,S⟩,true⟩ false (.last ⟨⟨3,-8,S⟩,false⟩ true))),
  .last ⟨⟨3,-9,N⟩,false⟩ false,
  .last ⟨⟨3,-9,N⟩,false⟩ false,
  .last ⟨⟨3,4,N⟩,true⟩ false,
  .more ⟨⟨3,3,N⟩,true⟩ true (.last ⟨⟨3,3,S⟩,true⟩ true),
  .more ⟨⟨3,2,N⟩,true⟩ true (.last ⟨⟨3,-9,S⟩,false⟩ true),
  .last ⟨⟨3,-10,N⟩,false⟩ false,
  .last ⟨⟨3,-10,N⟩,false⟩ false]

def extra164 : Layer := [
  .more ⟨⟨4,5,E⟩,true⟩ false (.more ⟨⟨4,4,W⟩,true⟩ true (.more ⟨⟨4,3,W⟩,true⟩ true (.more ⟨⟨4,2,W⟩,true⟩ true (.last ⟨⟨4,1,W⟩,true⟩ false)))),
  .more ⟨⟨4,2,E⟩,true⟩ false (.more ⟨⟨4,1,W⟩,true⟩ true (.last ⟨⟨4,0,W⟩,true⟩ false)),
  .more ⟨⟨4,1,E⟩,true⟩ false (.last ⟨⟨4,-8,W⟩,false⟩ false),
  .more ⟨⟨4,4,E⟩,true⟩ false (.last ⟨⟨4,3,W⟩,true⟩ false),
  .more ⟨⟨4,3,E⟩,true⟩ false (.more ⟨⟨4,2,W⟩,true⟩ true (.more ⟨⟨4,1,W⟩,true⟩ true (.last ⟨⟨4,-9,W⟩,false⟩ false)))]

def extra165 : Layer := [
  .last ⟨⟨5,5,N⟩,true⟩ false,
  .last ⟨⟨5,4,N⟩,true⟩ false,
  .last ⟨⟨5,3,N⟩,true⟩ false,
  .last ⟨⟨5,2,N⟩,true⟩ false,
  .more ⟨⟨5,2,N⟩,true⟩ true (.last ⟨⟨5,2,S⟩,true⟩ true),
  .last ⟨⟨5,1,N⟩,true⟩ false,
  .more ⟨⟨5,1,N⟩,true⟩ true (.more ⟨⟨5,-8,S⟩,false⟩ false (.more ⟨⟨5,-8,S⟩,false⟩ false (.more ⟨⟨5,-7,S⟩,false⟩ false (.last ⟨⟨5,-7,S⟩,false⟩ true)))),
  .last ⟨⟨5,4,N⟩,true⟩ false,
  .last ⟨⟨5,3,N⟩,true⟩ false,
  .last ⟨⟨5,2,N⟩,true⟩ false,
  .more ⟨⟨5,1,N⟩,true⟩ true (.more ⟨⟨5,-9,S⟩,false⟩ false (.last ⟨⟨5,-8,S⟩,false⟩ true))]

def extra166 : Layer := [
  .last ⟨⟨5,5,N⟩,true⟩ false,
  .last ⟨⟨5,4,N⟩,true⟩ false,
  .last ⟨⟨5,3,N⟩,true⟩ false,
  .last ⟨⟨5,2,N⟩,true⟩ false,
  .more ⟨⟨5,2,N⟩,true⟩ true (.last ⟨⟨5,2,S⟩,true⟩ true),
  .last ⟨⟨5,1,N⟩,true⟩ false,
  .more ⟨⟨5,1,N⟩,true⟩ true (.more ⟨⟨5,-8,S⟩,false⟩ false (.last ⟨⟨5,-7,S⟩,false⟩ true)),
  .last ⟨⟨5,4,N⟩,true⟩ false,
  .last ⟨⟨5,3,N⟩,true⟩ false,
  .last ⟨⟨5,2,N⟩,true⟩ false,
  .more ⟨⟨5,1,N⟩,true⟩ true (.more ⟨⟨5,-9,S⟩,false⟩ false (.more ⟨⟨5,-9,S⟩,false⟩ false (.more ⟨⟨5,-8,S⟩,false⟩ false (.last ⟨⟨5,-8,S⟩,false⟩ true))))]

def extra167 : Layer := [
  .more ⟨⟨0,6,E⟩,true⟩ false (.last ⟨⟨0,5,W⟩,true⟩ false),
  .more ⟨⟨0,5,E⟩,true⟩ false (.more ⟨⟨0,4,W⟩,true⟩ true (.more ⟨⟨0,3,W⟩,true⟩ true (.last ⟨⟨0,-10,W⟩,false⟩ false))),
  .last ⟨⟨0,-9,E⟩,false⟩ true,
  .more ⟨⟨0,5,E⟩,true⟩ false (.more ⟨⟨0,4,W⟩,true⟩ true (.more ⟨⟨0,3,W⟩,true⟩ true (.last ⟨⟨0,-11,W⟩,false⟩ false))),
  .more ⟨⟨0,-10,E⟩,false⟩ false (.last ⟨⟨0,-11,W⟩,false⟩ false),
  .last ⟨⟨0,-10,E⟩,false⟩ true,
  .more ⟨⟨0,-9,E⟩,false⟩ false (.last ⟨⟨0,-10,W⟩,false⟩ false)]

def extra168 : Layer := [
  .last ⟨⟨1,6,N⟩,true⟩ false,
  .last ⟨⟨1,5,N⟩,true⟩ false,
  .more ⟨⟨1,4,N⟩,true⟩ true (.last ⟨⟨1,4,S⟩,true⟩ true),
  .more ⟨⟨1,3,N⟩,true⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true))),
  .last ⟨⟨1,5,N⟩,true⟩ false,
  .last ⟨⟨1,4,N⟩,true⟩ false,
  .more ⟨⟨1,3,N⟩,true⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-11,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true))),
  .last ⟨⟨1,-10,N⟩,false⟩ false,
  .last ⟨⟨1,-9,N⟩,false⟩ false]

def base40 : Fin 2 → Fin 2 → Fin 2 → List Layer
| 0, 0, 0 => [extra0, extra1, extra2]
| 0, 0, _ => [extra3, extra4, extra5]
| 0, 1, 0 => [extra0, extra1, extra6]
| 0, 1, _ => [extra3, extra4, extra7]
| 1, 0, 0 => [extra8, extra1, extra2]
| 1, 0, _ => [extra9, extra4, extra5]
| 1, 1, 0 => [extra8, extra1, extra6]
| 1, 1, _ => [extra9, extra4, extra7]
def base40X : Fin 2 → Fin 2 → Fin 2 → Int
| 0, 0, 0 => 1
| 0, 0, _ => 1
| 0, 1, 0 => 1
| 0, 1, _ => 1
| 1, 0, 0 => 1
| 1, 0, _ => 1
| 1, 1, 0 => 1
| 1, 1, _ => 1
theorem base40_ok : ∀ a b i, OK (base40 a b i) 0 (entrance a)
    (Frame.adjustPorts ⟨3,base40X a b i,base40X a b i⟩ (exitPort b)) 40 3 :=
  by decide +kernel

theorem base40_inj : ∀ a b i j, code (base40 a b i) = code (base40 a b j) → i=j :=
  by decide +kernel

def base72 : Fin 2 → Fin 2 → Fin 5 → List Layer
| 0, 0, 0 => [extra10, extra11, extra12, extra13, extra14]
| 0, 0, 1 => [extra15, extra16, extra17, extra18, extra19]
| 0, 0, 2 => [extra15, extra16, extra20, extra21, extra22]
| 0, 0, 3 => [extra23, extra24, extra25, extra21, extra22]
| 0, 0, _ => [extra23, extra24, extra26, extra18, extra19]
| 0, 1, 0 => [extra10, extra11, extra12, extra13, extra27]
| 0, 1, 1 => [extra15, extra16, extra17, extra18, extra28]
| 0, 1, 2 => [extra15, extra16, extra20, extra21, extra29]
| 0, 1, 3 => [extra23, extra24, extra25, extra21, extra29]
| 0, 1, _ => [extra23, extra24, extra26, extra18, extra28]
| 1, 0, 0 => [extra30, extra11, extra12, extra13, extra14]
| 1, 0, 1 => [extra31, extra16, extra17, extra18, extra19]
| 1, 0, 2 => [extra31, extra16, extra20, extra21, extra22]
| 1, 0, 3 => [extra32, extra24, extra25, extra21, extra22]
| 1, 0, _ => [extra32, extra24, extra26, extra18, extra19]
| 1, 1, 0 => [extra30, extra11, extra12, extra13, extra27]
| 1, 1, 1 => [extra31, extra16, extra17, extra18, extra28]
| 1, 1, 2 => [extra31, extra16, extra20, extra21, extra29]
| 1, 1, 3 => [extra32, extra24, extra25, extra21, extra29]
| 1, 1, _ => [extra32, extra24, extra26, extra18, extra28]
def base72X : Fin 2 → Fin 2 → Fin 5 → Int
| 0, 0, 0 => 3
| 0, 0, 1 => 1
| 0, 0, 2 => 1
| 0, 0, 3 => 1
| 0, 0, _ => 1
| 0, 1, 0 => 3
| 0, 1, 1 => 1
| 0, 1, 2 => 1
| 0, 1, 3 => 1
| 0, 1, _ => 1
| 1, 0, 0 => 3
| 1, 0, 1 => 1
| 1, 0, 2 => 1
| 1, 0, 3 => 1
| 1, 0, _ => 1
| 1, 1, 0 => 3
| 1, 1, 1 => 1
| 1, 1, 2 => 1
| 1, 1, 3 => 1
| 1, 1, _ => 1
theorem base72_ok : ∀ a b i, OK (base72 a b i) 0 (entrance a)
    (Frame.adjustPorts ⟨5,base72X a b i,base72X a b i⟩ (exitPort b)) 72 5 :=
  by decide +kernel

theorem base72_inj : ∀ a b i j, code (base72 a b i) = code (base72 a b j) → i=j :=
  by decide +kernel

def base104 : Fin 2 → Fin 2 → Fin 10 → List Layer
| 0, 0, 0 => [extra33, extra34, extra35, extra36, extra37, extra38, extra39]
| 0, 0, 1 => [extra40, extra41, extra42, extra36, extra37, extra38, extra39]
| 0, 0, 2 => [extra43, extra44, extra45, extra46, extra47, extra48, extra49]
| 0, 0, 3 => [extra43, extra44, extra45, extra46, extra50, extra51, extra52]
| 0, 0, 4 => [extra43, extra44, extra53, extra54, extra55, extra48, extra49]
| 0, 0, 5 => [extra43, extra44, extra53, extra54, extra56, extra51, extra52]
| 0, 0, 6 => [extra57, extra58, extra59, extra46, extra47, extra48, extra49]
| 0, 0, 7 => [extra57, extra58, extra59, extra46, extra50, extra51, extra52]
| 0, 0, 8 => [extra57, extra58, extra60, extra54, extra55, extra48, extra49]
| 0, 0, _ => [extra57, extra58, extra60, extra54, extra56, extra51, extra52]
| 0, 1, 0 => [extra33, extra34, extra35, extra36, extra37, extra38, extra61]
| 0, 1, 1 => [extra40, extra41, extra42, extra36, extra37, extra38, extra61]
| 0, 1, 2 => [extra43, extra44, extra45, extra46, extra47, extra48, extra62]
| 0, 1, 3 => [extra43, extra44, extra45, extra46, extra50, extra51, extra63]
| 0, 1, 4 => [extra43, extra44, extra53, extra54, extra55, extra48, extra62]
| 0, 1, 5 => [extra43, extra44, extra53, extra54, extra56, extra51, extra63]
| 0, 1, 6 => [extra57, extra58, extra59, extra46, extra47, extra48, extra62]
| 0, 1, 7 => [extra57, extra58, extra59, extra46, extra50, extra51, extra63]
| 0, 1, 8 => [extra57, extra58, extra60, extra54, extra55, extra48, extra62]
| 0, 1, _ => [extra57, extra58, extra60, extra54, extra56, extra51, extra63]
| 1, 0, 0 => [extra64, extra44, extra45, extra46, extra47, extra48, extra49]
| 1, 0, 1 => [extra64, extra44, extra45, extra46, extra50, extra51, extra52]
| 1, 0, 2 => [extra64, extra44, extra53, extra54, extra55, extra48, extra49]
| 1, 0, 3 => [extra64, extra44, extra53, extra54, extra56, extra51, extra52]
| 1, 0, 4 => [extra65, extra58, extra59, extra46, extra47, extra48, extra49]
| 1, 0, 5 => [extra65, extra58, extra59, extra46, extra50, extra51, extra52]
| 1, 0, 6 => [extra65, extra58, extra60, extra54, extra55, extra48, extra49]
| 1, 0, 7 => [extra65, extra58, extra60, extra54, extra56, extra51, extra52]
| 1, 0, 8 => [extra66, extra34, extra35, extra36, extra37, extra38, extra39]
| 1, 0, _ => [extra67, extra41, extra42, extra36, extra37, extra38, extra39]
| 1, 1, 0 => [extra64, extra44, extra45, extra46, extra47, extra48, extra62]
| 1, 1, 1 => [extra64, extra44, extra45, extra46, extra50, extra51, extra63]
| 1, 1, 2 => [extra64, extra44, extra53, extra54, extra55, extra48, extra62]
| 1, 1, 3 => [extra64, extra44, extra53, extra54, extra56, extra51, extra63]
| 1, 1, 4 => [extra65, extra58, extra59, extra46, extra47, extra48, extra62]
| 1, 1, 5 => [extra65, extra58, extra59, extra46, extra50, extra51, extra63]
| 1, 1, 6 => [extra65, extra58, extra60, extra54, extra55, extra48, extra62]
| 1, 1, 7 => [extra65, extra58, extra60, extra54, extra56, extra51, extra63]
| 1, 1, 8 => [extra66, extra34, extra35, extra36, extra37, extra38, extra61]
| 1, 1, _ => [extra67, extra41, extra42, extra36, extra37, extra38, extra61]
def base104X : Fin 2 → Fin 2 → Fin 10 → Int
| 0, 0, 0 => 3
| 0, 0, 1 => 3
| 0, 0, 2 => 1
| 0, 0, 3 => 1
| 0, 0, 4 => 1
| 0, 0, 5 => 1
| 0, 0, 6 => 1
| 0, 0, 7 => 1
| 0, 0, 8 => 1
| 0, 0, _ => 1
| 0, 1, 0 => 3
| 0, 1, 1 => 3
| 0, 1, 2 => 1
| 0, 1, 3 => 1
| 0, 1, 4 => 1
| 0, 1, 5 => 1
| 0, 1, 6 => 1
| 0, 1, 7 => 1
| 0, 1, 8 => 1
| 0, 1, _ => 1
| 1, 0, 0 => 1
| 1, 0, 1 => 1
| 1, 0, 2 => 1
| 1, 0, 3 => 1
| 1, 0, 4 => 1
| 1, 0, 5 => 1
| 1, 0, 6 => 1
| 1, 0, 7 => 1
| 1, 0, 8 => 3
| 1, 0, _ => 3
| 1, 1, 0 => 1
| 1, 1, 1 => 1
| 1, 1, 2 => 1
| 1, 1, 3 => 1
| 1, 1, 4 => 1
| 1, 1, 5 => 1
| 1, 1, 6 => 1
| 1, 1, 7 => 1
| 1, 1, 8 => 3
| 1, 1, _ => 3
theorem base104_ok : ∀ a b i, OK (base104 a b i) 0 (entrance a)
    (Frame.adjustPorts ⟨7,base104X a b i,base104X a b i⟩ (exitPort b)) 104 7 :=
  by decide +kernel

theorem base104_inj : ∀ a b i j, code (base104 a b i) = code (base104 a b j) → i=j :=
  by decide +kernel

def base136 : Fin 2 → Fin 2 → Fin 4 → List Layer
| 0, 0, 0 => [extra33, extra34, extra68, extra69, extra70, extra71, extra72, extra73, extra74]
| 0, 0, 1 => [extra33, extra34, extra75, extra76, extra77, extra71, extra72, extra73, extra74]
| 0, 0, 2 => [extra40, extra41, extra78, extra69, extra70, extra71, extra72, extra73, extra74]
| 0, 0, _ => [extra40, extra41, extra79, extra76, extra77, extra71, extra72, extra73, extra74]
| 0, 1, 0 => [extra33, extra34, extra68, extra69, extra70, extra71, extra72, extra73, extra80]
| 0, 1, 1 => [extra33, extra34, extra75, extra76, extra77, extra71, extra72, extra73, extra80]
| 0, 1, 2 => [extra40, extra41, extra78, extra69, extra70, extra71, extra72, extra73, extra80]
| 0, 1, _ => [extra40, extra41, extra79, extra76, extra77, extra71, extra72, extra73, extra80]
| 1, 0, 0 => [extra66, extra34, extra68, extra69, extra70, extra71, extra72, extra73, extra74]
| 1, 0, 1 => [extra66, extra34, extra75, extra76, extra77, extra71, extra72, extra73, extra74]
| 1, 0, 2 => [extra67, extra41, extra78, extra69, extra70, extra71, extra72, extra73, extra74]
| 1, 0, _ => [extra67, extra41, extra79, extra76, extra77, extra71, extra72, extra73, extra74]
| 1, 1, 0 => [extra66, extra34, extra68, extra69, extra70, extra71, extra72, extra73, extra80]
| 1, 1, 1 => [extra66, extra34, extra75, extra76, extra77, extra71, extra72, extra73, extra80]
| 1, 1, 2 => [extra67, extra41, extra78, extra69, extra70, extra71, extra72, extra73, extra80]
| 1, 1, _ => [extra67, extra41, extra79, extra76, extra77, extra71, extra72, extra73, extra80]
def base136X : Fin 2 → Fin 2 → Fin 4 → Int
| 0, 0, 0 => 3
| 0, 0, 1 => 3
| 0, 0, 2 => 3
| 0, 0, _ => 3
| 0, 1, 0 => 3
| 0, 1, 1 => 3
| 0, 1, 2 => 3
| 0, 1, _ => 3
| 1, 0, 0 => 3
| 1, 0, 1 => 3
| 1, 0, 2 => 3
| 1, 0, _ => 3
| 1, 1, 0 => 3
| 1, 1, 1 => 3
| 1, 1, 2 => 3
| 1, 1, _ => 3
theorem base136_ok : ∀ a b i, OK (base136 a b i) 0 (entrance a)
    (Frame.adjustPorts ⟨9,base136X a b i,base136X a b i⟩ (exitPort b)) 136 9 :=
  by decide +kernel

theorem base136_inj : ∀ a b i j, code (base136 a b i) = code (base136 a b j) → i=j :=
  by decide +kernel

def base132 : Fin 2 → Fin 2 → Fin 20 → List Layer
| 0, 0, 0 => [extra33, extra34, extra81, extra82, extra83, extra84, extra85, extra86, extra87]
| 0, 0, 1 => [extra33, extra34, extra81, extra82, extra83, extra84, extra88, extra89, extra90]
| 0, 0, 2 => [extra40, extra41, extra91, extra82, extra83, extra84, extra85, extra86, extra87]
| 0, 0, 3 => [extra40, extra41, extra91, extra82, extra83, extra84, extra88, extra89, extra90]
| 0, 0, 4 => [extra92, extra93, extra94, extra95, extra96, extra97, extra98, extra99, extra100]
| 0, 0, 5 => [extra92, extra93, extra94, extra95, extra96, extra97, extra101, extra102, extra103]
| 0, 0, 6 => [extra92, extra93, extra94, extra95, extra104, extra105, extra106, extra99, extra100]
| 0, 0, 7 => [extra92, extra93, extra94, extra95, extra104, extra105, extra107, extra102, extra103]
| 0, 0, 8 => [extra92, extra93, extra108, extra109, extra110, extra97, extra98, extra99, extra100]
| 0, 0, 9 => [extra92, extra93, extra108, extra109, extra110, extra97, extra101, extra102, extra103]
| 0, 0, 10 => [extra92, extra93, extra108, extra109, extra111, extra105, extra106, extra99, extra100]
| 0, 0, 11 => [extra92, extra93, extra108, extra109, extra111, extra105, extra107, extra102, extra103]
| 0, 0, 12 => [extra112, extra113, extra114, extra109, extra110, extra97, extra98, extra99, extra100]
| 0, 0, 13 => [extra112, extra113, extra114, extra109, extra110, extra97, extra101, extra102, extra103]
| 0, 0, 14 => [extra112, extra113, extra114, extra109, extra111, extra105, extra106, extra99, extra100]
| 0, 0, 15 => [extra112, extra113, extra114, extra109, extra111, extra105, extra107, extra102, extra103]
| 0, 0, 16 => [extra112, extra113, extra115, extra95, extra96, extra97, extra98, extra99, extra100]
| 0, 0, 17 => [extra112, extra113, extra115, extra95, extra96, extra97, extra101, extra102, extra103]
| 0, 0, 18 => [extra112, extra113, extra115, extra95, extra104, extra105, extra106, extra99, extra100]
| 0, 0, _ => [extra112, extra113, extra115, extra95, extra104, extra105, extra107, extra102, extra103]
| 0, 1, 0 => [extra33, extra34, extra81, extra82, extra83, extra84, extra85, extra86, extra116]
| 0, 1, 1 => [extra33, extra34, extra81, extra82, extra83, extra84, extra88, extra89, extra117]
| 0, 1, 2 => [extra40, extra41, extra91, extra82, extra83, extra84, extra85, extra86, extra116]
| 0, 1, 3 => [extra40, extra41, extra91, extra82, extra83, extra84, extra88, extra89, extra117]
| 0, 1, 4 => [extra92, extra93, extra94, extra95, extra96, extra97, extra98, extra99, extra118]
| 0, 1, 5 => [extra92, extra93, extra94, extra95, extra96, extra97, extra101, extra102, extra119]
| 0, 1, 6 => [extra92, extra93, extra94, extra95, extra104, extra105, extra106, extra99, extra118]
| 0, 1, 7 => [extra92, extra93, extra94, extra95, extra104, extra105, extra107, extra102, extra119]
| 0, 1, 8 => [extra92, extra93, extra108, extra109, extra110, extra97, extra98, extra99, extra118]
| 0, 1, 9 => [extra92, extra93, extra108, extra109, extra110, extra97, extra101, extra102, extra119]
| 0, 1, 10 => [extra92, extra93, extra108, extra109, extra111, extra105, extra106, extra99, extra118]
| 0, 1, 11 => [extra92, extra93, extra108, extra109, extra111, extra105, extra107, extra102, extra119]
| 0, 1, 12 => [extra112, extra113, extra114, extra109, extra110, extra97, extra98, extra99, extra118]
| 0, 1, 13 => [extra112, extra113, extra114, extra109, extra110, extra97, extra101, extra102, extra119]
| 0, 1, 14 => [extra112, extra113, extra114, extra109, extra111, extra105, extra106, extra99, extra118]
| 0, 1, 15 => [extra112, extra113, extra114, extra109, extra111, extra105, extra107, extra102, extra119]
| 0, 1, 16 => [extra112, extra113, extra115, extra95, extra96, extra97, extra98, extra99, extra118]
| 0, 1, 17 => [extra112, extra113, extra115, extra95, extra96, extra97, extra101, extra102, extra119]
| 0, 1, 18 => [extra112, extra113, extra115, extra95, extra104, extra105, extra106, extra99, extra118]
| 0, 1, _ => [extra112, extra113, extra115, extra95, extra104, extra105, extra107, extra102, extra119]
| 1, 0, 0 => [extra66, extra34, extra81, extra82, extra83, extra84, extra85, extra86, extra87]
| 1, 0, 1 => [extra66, extra34, extra81, extra82, extra83, extra84, extra88, extra89, extra90]
| 1, 0, 2 => [extra67, extra41, extra91, extra82, extra83, extra84, extra85, extra86, extra87]
| 1, 0, 3 => [extra67, extra41, extra91, extra82, extra83, extra84, extra88, extra89, extra90]
| 1, 0, 4 => [extra120, extra113, extra114, extra109, extra110, extra97, extra98, extra99, extra100]
| 1, 0, 5 => [extra120, extra113, extra114, extra109, extra110, extra97, extra101, extra102, extra103]
| 1, 0, 6 => [extra120, extra113, extra114, extra109, extra111, extra105, extra106, extra99, extra100]
| 1, 0, 7 => [extra120, extra113, extra114, extra109, extra111, extra105, extra107, extra102, extra103]
| 1, 0, 8 => [extra120, extra113, extra115, extra95, extra96, extra97, extra98, extra99, extra100]
| 1, 0, 9 => [extra120, extra113, extra115, extra95, extra96, extra97, extra101, extra102, extra103]
| 1, 0, 10 => [extra120, extra113, extra115, extra95, extra104, extra105, extra106, extra99, extra100]
| 1, 0, 11 => [extra120, extra113, extra115, extra95, extra104, extra105, extra107, extra102, extra103]
| 1, 0, 12 => [extra121, extra93, extra94, extra95, extra96, extra97, extra98, extra99, extra100]
| 1, 0, 13 => [extra121, extra93, extra94, extra95, extra96, extra97, extra101, extra102, extra103]
| 1, 0, 14 => [extra121, extra93, extra94, extra95, extra104, extra105, extra106, extra99, extra100]
| 1, 0, 15 => [extra121, extra93, extra94, extra95, extra104, extra105, extra107, extra102, extra103]
| 1, 0, 16 => [extra121, extra93, extra108, extra109, extra110, extra97, extra98, extra99, extra100]
| 1, 0, 17 => [extra121, extra93, extra108, extra109, extra110, extra97, extra101, extra102, extra103]
| 1, 0, 18 => [extra121, extra93, extra108, extra109, extra111, extra105, extra106, extra99, extra100]
| 1, 0, _ => [extra121, extra93, extra108, extra109, extra111, extra105, extra107, extra102, extra103]
| 1, 1, 0 => [extra66, extra34, extra81, extra82, extra83, extra84, extra85, extra86, extra116]
| 1, 1, 1 => [extra66, extra34, extra81, extra82, extra83, extra84, extra88, extra89, extra117]
| 1, 1, 2 => [extra67, extra41, extra91, extra82, extra83, extra84, extra85, extra86, extra116]
| 1, 1, 3 => [extra67, extra41, extra91, extra82, extra83, extra84, extra88, extra89, extra117]
| 1, 1, 4 => [extra120, extra113, extra114, extra109, extra110, extra97, extra98, extra99, extra118]
| 1, 1, 5 => [extra120, extra113, extra114, extra109, extra110, extra97, extra101, extra102, extra119]
| 1, 1, 6 => [extra120, extra113, extra114, extra109, extra111, extra105, extra106, extra99, extra118]
| 1, 1, 7 => [extra120, extra113, extra114, extra109, extra111, extra105, extra107, extra102, extra119]
| 1, 1, 8 => [extra120, extra113, extra115, extra95, extra96, extra97, extra98, extra99, extra118]
| 1, 1, 9 => [extra120, extra113, extra115, extra95, extra96, extra97, extra101, extra102, extra119]
| 1, 1, 10 => [extra120, extra113, extra115, extra95, extra104, extra105, extra106, extra99, extra118]
| 1, 1, 11 => [extra120, extra113, extra115, extra95, extra104, extra105, extra107, extra102, extra119]
| 1, 1, 12 => [extra121, extra93, extra94, extra95, extra96, extra97, extra98, extra99, extra118]
| 1, 1, 13 => [extra121, extra93, extra94, extra95, extra96, extra97, extra101, extra102, extra119]
| 1, 1, 14 => [extra121, extra93, extra94, extra95, extra104, extra105, extra106, extra99, extra118]
| 1, 1, 15 => [extra121, extra93, extra94, extra95, extra104, extra105, extra107, extra102, extra119]
| 1, 1, 16 => [extra121, extra93, extra108, extra109, extra110, extra97, extra98, extra99, extra118]
| 1, 1, 17 => [extra121, extra93, extra108, extra109, extra110, extra97, extra101, extra102, extra119]
| 1, 1, 18 => [extra121, extra93, extra108, extra109, extra111, extra105, extra106, extra99, extra118]
| 1, 1, _ => [extra121, extra93, extra108, extra109, extra111, extra105, extra107, extra102, extra119]
def base132X : Fin 2 → Fin 2 → Fin 20 → Int
| 0, 0, 0 => 3
| 0, 0, 1 => 3
| 0, 0, 2 => 3
| 0, 0, 3 => 3
| 0, 0, 4 => 1
| 0, 0, 5 => 1
| 0, 0, 6 => 1
| 0, 0, 7 => 1
| 0, 0, 8 => 1
| 0, 0, 9 => 1
| 0, 0, 10 => 1
| 0, 0, 11 => 1
| 0, 0, 12 => 1
| 0, 0, 13 => 1
| 0, 0, 14 => 1
| 0, 0, 15 => 1
| 0, 0, 16 => 1
| 0, 0, 17 => 1
| 0, 0, 18 => 1
| 0, 0, _ => 1
| 0, 1, 0 => 3
| 0, 1, 1 => 3
| 0, 1, 2 => 3
| 0, 1, 3 => 3
| 0, 1, 4 => 1
| 0, 1, 5 => 1
| 0, 1, 6 => 1
| 0, 1, 7 => 1
| 0, 1, 8 => 1
| 0, 1, 9 => 1
| 0, 1, 10 => 1
| 0, 1, 11 => 1
| 0, 1, 12 => 1
| 0, 1, 13 => 1
| 0, 1, 14 => 1
| 0, 1, 15 => 1
| 0, 1, 16 => 1
| 0, 1, 17 => 1
| 0, 1, 18 => 1
| 0, 1, _ => 1
| 1, 0, 0 => 3
| 1, 0, 1 => 3
| 1, 0, 2 => 3
| 1, 0, 3 => 3
| 1, 0, 4 => 1
| 1, 0, 5 => 1
| 1, 0, 6 => 1
| 1, 0, 7 => 1
| 1, 0, 8 => 1
| 1, 0, 9 => 1
| 1, 0, 10 => 1
| 1, 0, 11 => 1
| 1, 0, 12 => 1
| 1, 0, 13 => 1
| 1, 0, 14 => 1
| 1, 0, 15 => 1
| 1, 0, 16 => 1
| 1, 0, 17 => 1
| 1, 0, 18 => 1
| 1, 0, _ => 1
| 1, 1, 0 => 3
| 1, 1, 1 => 3
| 1, 1, 2 => 3
| 1, 1, 3 => 3
| 1, 1, 4 => 1
| 1, 1, 5 => 1
| 1, 1, 6 => 1
| 1, 1, 7 => 1
| 1, 1, 8 => 1
| 1, 1, 9 => 1
| 1, 1, 10 => 1
| 1, 1, 11 => 1
| 1, 1, 12 => 1
| 1, 1, 13 => 1
| 1, 1, 14 => 1
| 1, 1, 15 => 1
| 1, 1, 16 => 1
| 1, 1, 17 => 1
| 1, 1, 18 => 1
| 1, 1, _ => 1
theorem base132_ok : ∀ a b i, OK (base132 a b i) 0 (entrance a)
    (Frame.adjustPorts ⟨9,base132X a b i,base132X a b i⟩ (exitPort b)) 132 9 :=
  by decide +kernel

theorem base132_inj : ∀ a b i j, code (base132 a b i) = code (base132 a b j) → i=j :=
  by decide +kernel

def base196 : Fin 2 → Fin 2 → Fin 32 → List Layer
| 0, 0, 0 => [extra33, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 1 => [extra33, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 2 => [extra33, extra34, extra122, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, 3 => [extra33, extra34, extra122, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 0, 4 => [extra33, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 5 => [extra33, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 6 => [extra33, extra34, extra122, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, 7 => [extra33, extra34, extra122, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 0, 8 => [extra33, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 9 => [extra33, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 10 => [extra33, extra34, extra151, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, 11 => [extra33, extra34, extra151, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 0, 12 => [extra33, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 13 => [extra33, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 14 => [extra33, extra34, extra151, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, 15 => [extra33, extra34, extra151, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 0, 16 => [extra40, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 17 => [extra40, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 18 => [extra40, extra41, extra155, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, 19 => [extra40, extra41, extra155, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 0, 20 => [extra40, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 21 => [extra40, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 22 => [extra40, extra41, extra155, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, 23 => [extra40, extra41, extra155, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 0, 24 => [extra40, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 25 => [extra40, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 26 => [extra40, extra41, extra156, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, 27 => [extra40, extra41, extra156, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 0, 28 => [extra40, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 0, 0, 29 => [extra40, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 0, 0, 30 => [extra40, extra41, extra156, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 0, 0, _ => [extra40, extra41, extra156, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 0, 1, 0 => [extra33, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 1 => [extra33, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 2 => [extra33, extra34, extra122, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, 3 => [extra33, extra34, extra122, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 0, 1, 4 => [extra33, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 5 => [extra33, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 6 => [extra33, extra34, extra122, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, 7 => [extra33, extra34, extra122, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
| 0, 1, 8 => [extra33, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 9 => [extra33, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 10 => [extra33, extra34, extra151, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, 11 => [extra33, extra34, extra151, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 0, 1, 12 => [extra33, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 13 => [extra33, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 14 => [extra33, extra34, extra151, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, 15 => [extra33, extra34, extra151, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
| 0, 1, 16 => [extra40, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 17 => [extra40, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 18 => [extra40, extra41, extra155, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, 19 => [extra40, extra41, extra155, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 0, 1, 20 => [extra40, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 21 => [extra40, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 22 => [extra40, extra41, extra155, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, 23 => [extra40, extra41, extra155, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
| 0, 1, 24 => [extra40, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 25 => [extra40, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 26 => [extra40, extra41, extra156, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, 27 => [extra40, extra41, extra156, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 0, 1, 28 => [extra40, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 0, 1, 29 => [extra40, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 0, 1, 30 => [extra40, extra41, extra156, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 0, 1, _ => [extra40, extra41, extra156, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 0, 0 => [extra66, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 1 => [extra66, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 2 => [extra66, extra34, extra122, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, 3 => [extra66, extra34, extra122, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 0, 4 => [extra66, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 5 => [extra66, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 6 => [extra66, extra34, extra122, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, 7 => [extra66, extra34, extra122, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 0, 8 => [extra66, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 9 => [extra66, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 10 => [extra66, extra34, extra151, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, 11 => [extra66, extra34, extra151, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 0, 12 => [extra66, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 13 => [extra66, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 14 => [extra66, extra34, extra151, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, 15 => [extra66, extra34, extra151, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 0, 16 => [extra67, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 17 => [extra67, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 18 => [extra67, extra41, extra155, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, 19 => [extra67, extra41, extra155, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 0, 20 => [extra67, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 21 => [extra67, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 22 => [extra67, extra41, extra155, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, 23 => [extra67, extra41, extra155, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 0, 24 => [extra67, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 25 => [extra67, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 26 => [extra67, extra41, extra156, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, 27 => [extra67, extra41, extra156, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 0, 28 => [extra67, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra132]
| 1, 0, 29 => [extra67, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra135]
| 1, 0, 30 => [extra67, extra41, extra156, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra142]
| 1, 0, _ => [extra67, extra41, extra156, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra142]
| 1, 1, 0 => [extra66, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 1 => [extra66, extra34, extra122, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 2 => [extra66, extra34, extra122, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, 3 => [extra66, extra34, extra122, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 1, 4 => [extra66, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 5 => [extra66, extra34, extra122, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 6 => [extra66, extra34, extra122, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, 7 => [extra66, extra34, extra122, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 1, 8 => [extra66, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 9 => [extra66, extra34, extra151, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 10 => [extra66, extra34, extra151, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, 11 => [extra66, extra34, extra151, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 1, 12 => [extra66, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 13 => [extra66, extra34, extra151, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 14 => [extra66, extra34, extra151, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, 15 => [extra66, extra34, extra151, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 1, 16 => [extra67, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 17 => [extra67, extra41, extra155, extra123, extra124, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 18 => [extra67, extra41, extra155, extra123, extra124, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, 19 => [extra67, extra41, extra155, extra123, extra124, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 1, 20 => [extra67, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 21 => [extra67, extra41, extra155, extra123, extra146, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 22 => [extra67, extra41, extra155, extra123, extra146, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, 23 => [extra67, extra41, extra155, extra123, extra146, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 1, 24 => [extra67, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 25 => [extra67, extra41, extra156, extra152, extra153, extra125, extra126, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 26 => [extra67, extra41, extra156, extra152, extra153, extra125, extra136, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, 27 => [extra67, extra41, extra156, extra152, extra153, extra125, extra143, extra144, extra145, extra139, extra140, extra141, extra159]
| 1, 1, 28 => [extra67, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra130, extra131, extra157]
| 1, 1, 29 => [extra67, extra41, extra156, extra152, extra154, extra147, extra148, extra127, extra128, extra129, extra133, extra134, extra158]
| 1, 1, 30 => [extra67, extra41, extra156, extra152, extra154, extra147, extra149, extra137, extra138, extra139, extra140, extra141, extra159]
| 1, 1, _ => [extra67, extra41, extra156, extra152, extra154, extra147, extra150, extra144, extra145, extra139, extra140, extra141, extra159]
def base196X : Fin 2 → Fin 2 → Fin 32 → Int
| 0, 0, 0 => 3
| 0, 0, 1 => 3
| 0, 0, 2 => 3
| 0, 0, 3 => 3
| 0, 0, 4 => 3
| 0, 0, 5 => 3
| 0, 0, 6 => 3
| 0, 0, 7 => 3
| 0, 0, 8 => 3
| 0, 0, 9 => 3
| 0, 0, 10 => 3
| 0, 0, 11 => 3
| 0, 0, 12 => 3
| 0, 0, 13 => 3
| 0, 0, 14 => 3
| 0, 0, 15 => 3
| 0, 0, 16 => 3
| 0, 0, 17 => 3
| 0, 0, 18 => 3
| 0, 0, 19 => 3
| 0, 0, 20 => 3
| 0, 0, 21 => 3
| 0, 0, 22 => 3
| 0, 0, 23 => 3
| 0, 0, 24 => 3
| 0, 0, 25 => 3
| 0, 0, 26 => 3
| 0, 0, 27 => 3
| 0, 0, 28 => 3
| 0, 0, 29 => 3
| 0, 0, 30 => 3
| 0, 0, _ => 3
| 0, 1, 0 => 3
| 0, 1, 1 => 3
| 0, 1, 2 => 3
| 0, 1, 3 => 3
| 0, 1, 4 => 3
| 0, 1, 5 => 3
| 0, 1, 6 => 3
| 0, 1, 7 => 3
| 0, 1, 8 => 3
| 0, 1, 9 => 3
| 0, 1, 10 => 3
| 0, 1, 11 => 3
| 0, 1, 12 => 3
| 0, 1, 13 => 3
| 0, 1, 14 => 3
| 0, 1, 15 => 3
| 0, 1, 16 => 3
| 0, 1, 17 => 3
| 0, 1, 18 => 3
| 0, 1, 19 => 3
| 0, 1, 20 => 3
| 0, 1, 21 => 3
| 0, 1, 22 => 3
| 0, 1, 23 => 3
| 0, 1, 24 => 3
| 0, 1, 25 => 3
| 0, 1, 26 => 3
| 0, 1, 27 => 3
| 0, 1, 28 => 3
| 0, 1, 29 => 3
| 0, 1, 30 => 3
| 0, 1, _ => 3
| 1, 0, 0 => 3
| 1, 0, 1 => 3
| 1, 0, 2 => 3
| 1, 0, 3 => 3
| 1, 0, 4 => 3
| 1, 0, 5 => 3
| 1, 0, 6 => 3
| 1, 0, 7 => 3
| 1, 0, 8 => 3
| 1, 0, 9 => 3
| 1, 0, 10 => 3
| 1, 0, 11 => 3
| 1, 0, 12 => 3
| 1, 0, 13 => 3
| 1, 0, 14 => 3
| 1, 0, 15 => 3
| 1, 0, 16 => 3
| 1, 0, 17 => 3
| 1, 0, 18 => 3
| 1, 0, 19 => 3
| 1, 0, 20 => 3
| 1, 0, 21 => 3
| 1, 0, 22 => 3
| 1, 0, 23 => 3
| 1, 0, 24 => 3
| 1, 0, 25 => 3
| 1, 0, 26 => 3
| 1, 0, 27 => 3
| 1, 0, 28 => 3
| 1, 0, 29 => 3
| 1, 0, 30 => 3
| 1, 0, _ => 3
| 1, 1, 0 => 3
| 1, 1, 1 => 3
| 1, 1, 2 => 3
| 1, 1, 3 => 3
| 1, 1, 4 => 3
| 1, 1, 5 => 3
| 1, 1, 6 => 3
| 1, 1, 7 => 3
| 1, 1, 8 => 3
| 1, 1, 9 => 3
| 1, 1, 10 => 3
| 1, 1, 11 => 3
| 1, 1, 12 => 3
| 1, 1, 13 => 3
| 1, 1, 14 => 3
| 1, 1, 15 => 3
| 1, 1, 16 => 3
| 1, 1, 17 => 3
| 1, 1, 18 => 3
| 1, 1, 19 => 3
| 1, 1, 20 => 3
| 1, 1, 21 => 3
| 1, 1, 22 => 3
| 1, 1, 23 => 3
| 1, 1, 24 => 3
| 1, 1, 25 => 3
| 1, 1, 26 => 3
| 1, 1, 27 => 3
| 1, 1, 28 => 3
| 1, 1, 29 => 3
| 1, 1, 30 => 3
| 1, 1, _ => 3
theorem base196_ok : ∀ a b i, OK (base196 a b i) 0 (entrance a)
    (Frame.adjustPorts ⟨13,base196X a b i,base196X a b i⟩ (exitPort b)) 196 13 :=
  by decide +kernel

theorem base196_inj : ∀ a b i j, code (base196 a b i) = code (base196 a b j) → i=j :=
  by decide +kernel

def detour : Fin 2 → Fin 2 → Fin 1 → List Layer
| 0, 0, _ => [extra160, extra161, extra162, extra163, extra164, extra165]
| 0, 1, _ => [extra160, extra161, extra162, extra163, extra164, extra166]
| 1, 0, _ => [extra167, extra168, extra162, extra163, extra164, extra165]
| 1, 1, _ => [extra167, extra168, extra162, extra163, extra164, extra166]
def detourX : Fin 2 → Fin 2 → Fin 1 → Int
| 0, 0, _ => 2
| 0, 1, _ => 2
| 1, 0, _ => 2
| 1, 1, _ => 2
theorem detour_ok : ∀ a b, OK (detour a b 0) 0
    (Frame.adjustPorts ⟨0,0,5⟩ (exitPort a))
    (Frame.adjustPorts ⟨6,2,2⟩ (exitPort b)) 96 6 :=
  by decide +kernel

theorem detour_inj : ∀ a b j, code (detour a b 0) = code (detour j b 0) → a=j :=
  by decide +kernel

theorem inward_inj : ∀ a b j, code (inward a b) = code (inward j b) → a=j :=
  by decide +kernel

def lastWidth (c : Code) := (c.reverse.head?.getD []).length

theorem detour_last : ∀ a b, (code (detour a b 0)).reverse ≠ [] ∧
    lastWidth (code (detour a b 0)) = 18 := by decide +kernel

theorem inward_last : ∀ a b, (code (inward a b)).reverse ≠ [] ∧
    lastWidth (code (inward a b)) = 16 := by decide +kernel

theorem top_inj : ∀ a b, code (top a) = code (top b) → a=b := by decide +kernel

end Diagonal.Choice.Detour
