import DCert

/-! Concrete edge templates shared among three longer opening families. -/
namespace Diagonal.Choice.Detour.Network
set_option maxRecDepth 8192
set_option maxHeartbeats 40000000
def chart : Table
| 1 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 2 => [
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩)]
| 3 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 4 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,0,Dir.W⟩,true⟩),
  (⟨⟨0,1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 5 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 6 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 7 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 8 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 9 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 10 => [
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 11 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| 12 => [
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 13 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩)]
| 14 => [
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 15 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,3,Dir.S⟩,true⟩),
  (⟨⟨0,4,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 16 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,0,Dir.W⟩,true⟩),
  (⟨⟨0,1,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 17 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 18 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 19 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 20 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-7,Dir.N⟩,false⟩,⟨⟨-1,-8,Dir.W⟩,false⟩)]
| 21 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,3,Dir.S⟩,true⟩),
  (⟨⟨0,4,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 23 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 24 => [
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 25 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 26 => [
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 27 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 28 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 29 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩)]
| 30 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| 31 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 32 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 33 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-7,Dir.N⟩,false⟩,⟨⟨-1,-8,Dir.W⟩,false⟩)]
| 34 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 35 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩)]
| 36 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 37 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 38 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 40 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 41 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 42 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 43 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 44 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 45 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 46 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 47 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 48 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 49 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 54 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 55 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 58 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 59 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 60 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| 61 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 69 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-7,Dir.N⟩,false⟩,⟨⟨-1,-8,Dir.W⟩,false⟩),
  (⟨⟨0,-7,Dir.N⟩,false⟩,⟨⟨-1,-8,Dir.W⟩,false⟩)]
| 70 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 71 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 74 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 75 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 76 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| 77 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩)]
| 80 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 81 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 82 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 83 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-7,Dir.N⟩,false⟩,⟨⟨-1,-8,Dir.W⟩,false⟩),
  (⟨⟨0,-7,Dir.N⟩,false⟩,⟨⟨-1,-8,Dir.W⟩,false⟩)]
| 90 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 91 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 94 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 95 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 98 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 99 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩)]
| 140 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 142 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,true⟩),
  (⟨⟨0,-2,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,true⟩),
  (⟨⟨0,-3,Dir.E⟩,true⟩,⟨⟨-1,-5,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-6,Dir.S⟩,false⟩)]
| 143 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 239 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,2,Dir.S⟩,true⟩),
  (⟨⟨0,3,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 373 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,true⟩),
  (⟨⟨0,-2,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 374 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 377 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 385 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,true⟩),
  (⟨⟨0,-2,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,true⟩),
  (⟨⟨0,-3,Dir.E⟩,true⟩,⟨⟨-1,-5,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-6,Dir.S⟩,false⟩)]
| 386 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,true⟩),
  (⟨⟨0,-4,Dir.N⟩,true⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 463 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 464 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩)]
| 518 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| 519 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 520 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 521 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,1,Dir.N⟩,true⟩,⟨⟨-1,0,Dir.W⟩,true⟩),
  (⟨⟨0,1,Dir.N⟩,true⟩,⟨⟨-1,0,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 522 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩)]
| 523 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 524 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 525 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-1,Dir.W⟩,true⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-2,Dir.W⟩,true⟩),
  (⟨⟨0,-2,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,true⟩),
  (⟨⟨0,-3,Dir.N⟩,true⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-5,Dir.N⟩,false⟩,⟨⟨-1,-6,Dir.W⟩,false⟩),
  (⟨⟨0,-6,Dir.N⟩,false⟩,⟨⟨-1,-7,Dir.W⟩,false⟩)]
| 600 => [
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩)]
| 601 => [
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 602 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 603 => [
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩)]
| 604 => [
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩)]
| 605 => [
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,8,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩)]
| 606 => [
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩)]
| 607 => [
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩)]
| 608 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩)]
| 620 => [
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,10,Dir.W⟩,false⟩),
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩)]
| 621 => [
  (⟨⟨0,10,Dir.E⟩,false⟩,⟨⟨-1,8,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,8,Dir.S⟩,false⟩),
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| 622 => [
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩)]
| 623 => [
  (⟨⟨0,11,Dir.E⟩,false⟩,⟨⟨-1,10,Dir.S⟩,false⟩),
  (⟨⟨0,11,Dir.E⟩,false⟩,⟨⟨-1,8,Dir.S⟩,false⟩),
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,9,Dir.S⟩,false⟩),
  (⟨⟨0,10,Dir.E⟩,false⟩,⟨⟨-1,9,Dir.S⟩,false⟩),
  (⟨⟨0,10,Dir.E⟩,false⟩,⟨⟨-1,9,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 624 => [
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,10,Dir.W⟩,false⟩),
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,10,Dir.W⟩,false⟩),
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 625 => [
  (⟨⟨0,10,Dir.E⟩,false⟩,⟨⟨-1,10,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩)]
| 626 => [
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩)]
| 627 => [
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩)]
| 628 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩)]
| 629 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩)]
| 630 => [
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩)]
| 640 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 641 => [
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩)]
| 642 => [
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| 643 => [
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩)]
| 644 => [
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 645 => [
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 646 => [
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩)]
| 647 => [
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩)]
| _ => []

def rowCore0 : Edge := ⟨1,2,0,0,1,false,[
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)))]⟩

def rowCore1 : Edge := ⟨2,3,0,0,0,false,[
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.last ⟨⟨0,1,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.last ⟨⟨0,1,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))))))))]⟩

def rowCore2 : Edge := ⟨2,23,0,0,0,false,[
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.last ⟨⟨0,1,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.last ⟨⟨0,1,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))))))]⟩

def rowCore3 : Edge := ⟨3,4,0,1,0,false,[
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)]⟩

def rowCore4 : Edge := ⟨4,5,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore5 : Edge := ⟨4,15,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,4,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore6 : Edge := ⟨4,17,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore7 : Edge := ⟨4,21,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,4,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore8 : Edge := ⟨4,28,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore9 : Edge := ⟨4,34,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore10 : Edge := ⟨4,42,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore11 : Edge := ⟨4,48,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore12 : Edge := ⟨4,58,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore13 : Edge := ⟨4,70,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore14 : Edge := ⟨4,90,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore15 : Edge := ⟨4,94,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore16 : Edge := ⟨4,377,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore17 : Edge := ⟨5,6,1,1,3,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore18 : Edge := ⟨6,7,1,0,1,false,[
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.last ⟨⟨0,0,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore19 : Edge := ⟨6,7,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore20 : Edge := ⟨6,36,1,0,1,false,[
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.last ⟨⟨0,0,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore21 : Edge := ⟨6,36,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,4,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore22 : Edge := ⟨6,40,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore23 : Edge := ⟨6,80,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,4,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore24 : Edge := ⟨6,98,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore25 : Edge := ⟨6,373,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore26 : Edge := ⟨6,463,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore27 : Edge := ⟨7,8,0,1,1,false,[
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore28 : Edge := ⟨7,8,1,2,1,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore29 : Edge := ⟨8,9,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore30 : Edge := ⟨9,10,1,0,2,false,[
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore31 : Edge := ⟨9,69,4,1,4,true,[
  .more ⟨⟨0,5,Dir.E⟩,true⟩ false (.more ⟨⟨0,4,Dir.W⟩,true⟩ true (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,3,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore32 : Edge := ⟨10,11,0,0,-1,false,[
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-4,Dir.N⟩,false⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,-4,Dir.N⟩,false⟩ true (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore33 : Edge := ⟨11,12,0,0,1,false,[
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)]⟩

def rowCore34 : Edge := ⟨12,13,0,0,-1,false,[
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore35 : Edge := ⟨13,14,0,0,1,false,[
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false)]⟩

def rowCore36 : Edge := ⟨14,0,0,0,0,false,[
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩

def rowCore37 : Edge := ⟨15,16,1,3,1,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,4,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,true⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore38 : Edge := ⟨16,5,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))]⟩

def rowCore39 : Edge := ⟨16,15,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,4,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))]⟩

def rowCore40 : Edge := ⟨16,17,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))]⟩

def rowCore41 : Edge := ⟨16,21,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,4,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))))]⟩

def rowCore42 : Edge := ⟨16,28,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))]⟩

def rowCore43 : Edge := ⟨16,34,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))))]⟩

def rowCore44 : Edge := ⟨16,42,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))))]⟩

def rowCore45 : Edge := ⟨16,48,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))]⟩

def rowCore46 : Edge := ⟨16,58,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))]⟩

def rowCore47 : Edge := ⟨16,70,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))]⟩

def rowCore48 : Edge := ⟨16,90,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))]⟩

def rowCore49 : Edge := ⟨16,94,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))]⟩

def rowCore50 : Edge := ⟨16,377,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))]⟩

def rowCore51 : Edge := ⟨17,18,2,2,3,true,[
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,true⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore52 : Edge := ⟨18,19,3,2,1,true,[
  .more ⟨⟨0,3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore53 : Edge := ⟨18,385,4,2,2,true,[
  .more ⟨⟨0,4,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore54 : Edge := ⟨19,20,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore55 : Edge := ⟨20,9,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false]⟩

def rowCore56 : Edge := ⟨21,4,1,4,0,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,4,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,true⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)]⟩

def rowCore57 : Edge := ⟨23,24,0,0,1,false,[
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore58 : Edge := ⟨24,25,0,0,-1,false,[
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.last ⟨⟨0,1,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.last ⟨⟨0,0,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore59 : Edge := ⟨25,26,0,0,1,false,[
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false))]⟩

def rowCore60 : Edge := ⟨26,27,0,0,0,false,[
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,2,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))))))]⟩

def rowCore61 : Edge := ⟨27,4,0,1,1,false,[
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩

def rowCore62 : Edge := ⟨28,29,1,2,2,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore63 : Edge := ⟨29,30,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))]⟩

def rowCore64 : Edge := ⟨29,60,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))]⟩

def rowCore65 : Edge := ⟨29,76,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))))]⟩

def rowCore66 : Edge := ⟨30,31,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,3,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-3,Dir.E⟩,false⟩ true]⟩

def rowCore67 : Edge := ⟨31,32,2,1,0,true,[
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowCore68 : Edge := ⟨31,142,3,1,1,true,[
  .last ⟨⟨0,3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-2,Dir.S⟩,true⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowCore69 : Edge := ⟨32,33,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore70 : Edge := ⟨33,9,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false]⟩

def rowCore71 : Edge := ⟨34,35,1,3,1,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)]⟩

def rowCore72 : Edge := ⟨35,30,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false]⟩

def rowCore73 : Edge := ⟨35,60,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false]⟩

def rowCore74 : Edge := ⟨35,76,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false]⟩

def rowCore75 : Edge := ⟨36,37,0,2,1,false,[
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore76 : Edge := ⟨36,37,1,3,1,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore77 : Edge := ⟨37,38,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore78 : Edge := ⟨37,54,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore79 : Edge := ⟨37,74,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore80 : Edge := ⟨37,140,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore81 : Edge := ⟨37,239,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,3,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore82 : Edge := ⟨38,6,1,2,2,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore83 : Edge := ⟨40,41,2,1,2,true,[
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore84 : Edge := ⟨41,9,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowCore85 : Edge := ⟨42,43,1,4,0,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)]⟩

def rowCore86 : Edge := ⟨43,44,0,0,0,true,[
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore87 : Edge := ⟨43,46,0,0,0,true,[
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowCore88 : Edge := ⟨44,45,2,1,2,true,[
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)]⟩

def rowCore89 : Edge := ⟨45,30,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore90 : Edge := ⟨45,60,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore91 : Edge := ⟨45,76,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore92 : Edge := ⟨46,47,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore93 : Edge := ⟨47,30,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))]⟩

def rowCore94 : Edge := ⟨47,60,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))]⟩

def rowCore95 : Edge := ⟨47,76,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowCore96 : Edge := ⟨48,49,1,3,1,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore97 : Edge := ⟨49,44,0,1,-1,true,[
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))))]⟩

def rowCore98 : Edge := ⟨49,46,0,1,-1,true,[
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))]⟩

def rowCore99 : Edge := ⟨54,55,2,1,2,true,[
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore100 : Edge := ⟨55,32,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore101 : Edge := ⟨55,142,3,1,2,true,[
  .more ⟨⟨0,3,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore102 : Edge := ⟨58,59,2,1,3,true,[
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore103 : Edge := ⟨59,30,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))]⟩

def rowCore104 : Edge := ⟨59,60,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))]⟩

def rowCore105 : Edge := ⟨59,76,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowCore106 : Edge := ⟨60,61,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,3,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,-3,Dir.E⟩,false⟩ true]⟩

def rowCore107 : Edge := ⟨61,30,1,2,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true)))]⟩

def rowCore108 : Edge := ⟨61,60,1,2,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true))]⟩

def rowCore109 : Edge := ⟨61,76,1,2,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true))))]⟩

def rowCore110 : Edge := ⟨69,32,2,1,-1,true,[
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false]⟩

def rowCore111 : Edge := ⟨69,142,3,1,0,true,[
  .last ⟨⟨0,3,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,true⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false]⟩

def rowCore112 : Edge := ⟨70,71,1,1,2,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)]⟩

def rowCore113 : Edge := ⟨71,30,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore114 : Edge := ⟨71,60,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore115 : Edge := ⟨71,76,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore116 : Edge := ⟨74,75,1,1,2,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore117 : Edge := ⟨75,32,2,1,1,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore118 : Edge := ⟨75,142,3,1,2,true,[
  .more ⟨⟨0,3,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore119 : Edge := ⟨76,77,2,1,2,true,[
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-3,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)]⟩

def rowCore120 : Edge := ⟨77,30,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false]⟩

def rowCore121 : Edge := ⟨77,60,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false]⟩

def rowCore122 : Edge := ⟨77,76,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false]⟩

def rowCore123 : Edge := ⟨80,81,1,3,1,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore124 : Edge := ⟨81,82,2,2,0,true,[
  .more ⟨⟨0,2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowCore125 : Edge := ⟨82,83,4,1,4,true,[
  .more ⟨⟨0,5,Dir.E⟩,true⟩ false (.more ⟨⟨0,4,Dir.W⟩,true⟩ true (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore126 : Edge := ⟨83,32,2,1,-1,true,[
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false]⟩

def rowCore127 : Edge := ⟨83,142,3,1,0,true,[
  .last ⟨⟨0,3,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,true⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-7,Dir.N⟩,false⟩ false]⟩

def rowCore128 : Edge := ⟨90,91,1,2,2,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)]⟩

def rowCore129 : Edge := ⟨91,30,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore130 : Edge := ⟨91,60,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore131 : Edge := ⟨91,76,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowCore132 : Edge := ⟨94,95,1,1,3,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore133 : Edge := ⟨95,30,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))]⟩

def rowCore134 : Edge := ⟨95,60,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))]⟩

def rowCore135 : Edge := ⟨95,76,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowCore136 : Edge := ⟨98,99,1,1,1,true,[
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,0,Dir.W⟩,true⟩ false)),
  .more ⟨⟨0,1,Dir.E⟩,true⟩ false (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-1,Dir.W⟩,true⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)))]⟩

def rowCore137 : Edge := ⟨99,30,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))]⟩

def rowCore138 : Edge := ⟨99,60,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))]⟩

def rowCore139 : Edge := ⟨99,76,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))))]⟩

def rowCore140 : Edge := ⟨140,31,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore141 : Edge := ⟨142,143,1,1,1,true,[
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.more ⟨⟨0,-1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,true⟩ false)))),
  .more ⟨⟨0,-1,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,true⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,true⟩ false (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,true⟩ false (.last ⟨⟨0,0,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,0,Dir.E⟩,true⟩ false (.more ⟨⟨0,-1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-6,Dir.W⟩,false⟩ false)))]⟩

def rowCore142 : Edge := ⟨143,30,1,1,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true)))]⟩

def rowCore143 : Edge := ⟨143,60,1,1,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true))]⟩

def rowCore144 : Edge := ⟨143,76,1,1,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true))))]⟩

def rowCore145 : Edge := ⟨239,18,1,2,2,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowCore146 : Edge := ⟨373,374,1,1,1,true,[
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-1,Dir.W⟩,true⟩ false))),
  .more ⟨⟨0,0,Dir.E⟩,true⟩ false (.more ⟨⟨0,-1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,true⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,true⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,true⟩ false (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.more ⟨⟨0,-1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false)))]⟩

def rowCore147 : Edge := ⟨374,30,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))]⟩

def rowCore148 : Edge := ⟨374,60,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))]⟩

def rowCore149 : Edge := ⟨374,76,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowCore150 : Edge := ⟨377,75,2,1,3,true,[
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true]⟩

def rowCore151 : Edge := ⟨385,386,2,2,1,true,[
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-1,Dir.W⟩,true⟩ false)))),
  .more ⟨⟨0,0,Dir.E⟩,true⟩ false (.more ⟨⟨0,-1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-2,Dir.W⟩,true⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,true⟩ false (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,true⟩ false (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.more ⟨⟨0,-1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-6,Dir.W⟩,false⟩ false)))]⟩

def rowCore152 : Edge := ⟨386,30,1,1,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true)))]⟩

def rowCore153 : Edge := ⟨386,60,1,1,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true))]⟩

def rowCore154 : Edge := ⟨386,76,1,1,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.last ⟨⟨0,-2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-3,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-3,Dir.N⟩,true⟩ true (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true))))]⟩

def rowCore155 : Edge := ⟨463,464,1,1,1,true,[
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowCore156 : Edge := ⟨464,9,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false]⟩

def rowLeft0 : Edge := ⟨9,600,8,0,0,false,[
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.more ⟨⟨0,8,Dir.W⟩,false⟩ true (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,7,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowLeft1 : Edge := ⟨600,601,0,0,0,false,[
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.last ⟨⟨0,6,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowLeft2 : Edge := ⟨601,602,0,0,0,false,[
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.last ⟨⟨0,6,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,6,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))]⟩

def rowLeft3 : Edge := ⟨602,603,0,0,0,false,[
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.more ⟨⟨0,7,Dir.S⟩,false⟩ false (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.last ⟨⟨0,7,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩

def rowLeft4 : Edge := ⟨603,604,0,0,0,false,[
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,6,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,7,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.last ⟨⟨0,6,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,7,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.last ⟨⟨0,5,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false)]⟩

def rowLeft5 : Edge := ⟨604,605,0,0,0,false,[
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.last ⟨⟨0,8,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,3,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false]⟩

def rowLeft6 : Edge := ⟨605,606,0,0,0,false,[
  .last ⟨⟨0,8,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)))]⟩

def rowLeft7 : Edge := ⟨606,607,0,0,0,false,[
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false]⟩

def rowLeft8 : Edge := ⟨607,608,0,0,0,false,[
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false)]⟩

def rowLeft9 : Edge := ⟨608,0,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false]⟩

def rowRight0 : Edge := ⟨32,620,10,0,0,false,[
  .more ⟨⟨0,11,Dir.E⟩,false⟩ false (.more ⟨⟨0,10,Dir.W⟩,false⟩ true (.more ⟨⟨0,9,Dir.W⟩,false⟩ true (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,10,Dir.E⟩,false⟩ false (.last ⟨⟨0,9,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.more ⟨⟨0,8,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowRight1 : Edge := ⟨620,621,0,0,0,false,[
  .last ⟨⟨0,11,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,10,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,9,Dir.N⟩,false⟩ true (.last ⟨⟨0,8,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,10,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,8,Dir.N⟩,false⟩ true (.more ⟨⟨0,8,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false]⟩

def rowRight2 : Edge := ⟨621,622,0,0,0,false,[
  .more ⟨⟨0,10,Dir.E⟩,false⟩ false (.last ⟨⟨0,8,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.last ⟨⟨0,8,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.more ⟨⟨0,8,Dir.W⟩,false⟩ true (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)]⟩

def rowRight3 : Edge := ⟨622,623,0,0,0,false,[
  .more ⟨⟨0,10,Dir.N⟩,false⟩ true (.more ⟨⟨0,10,Dir.S⟩,false⟩ false (.more ⟨⟨0,8,Dir.S⟩,false⟩ false (.more ⟨⟨0,9,Dir.S⟩,false⟩ false (.more ⟨⟨0,9,Dir.S⟩,false⟩ false (.last ⟨⟨0,9,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.last ⟨⟨0,7,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false]⟩

def rowRight4 : Edge := ⟨623,624,0,0,0,false,[
  .more ⟨⟨0,11,Dir.E⟩,false⟩ false (.last ⟨⟨0,10,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,11,Dir.E⟩,false⟩ false (.more ⟨⟨0,10,Dir.W⟩,false⟩ true (.more ⟨⟨0,9,Dir.W⟩,false⟩ true (.last ⟨⟨0,8,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.last ⟨⟨0,9,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,10,Dir.E⟩,false⟩ false (.last ⟨⟨0,9,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,10,Dir.E⟩,false⟩ false (.last ⟨⟨0,9,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,7,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false))]⟩

def rowRight5 : Edge := ⟨624,625,0,0,0,false,[
  .last ⟨⟨0,11,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,11,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,10,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,9,Dir.N⟩,false⟩ true (.last ⟨⟨0,10,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,10,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,10,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.last ⟨⟨0,6,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩

def rowRight6 : Edge := ⟨625,626,0,0,0,false,[
  .last ⟨⟨0,10,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,6,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)]⟩

def rowRight7 : Edge := ⟨626,627,0,0,0,false,[
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.last ⟨⟨0,3,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false]⟩

def rowRight8 : Edge := ⟨627,628,0,0,0,false,[
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false)))]⟩

def rowRight9 : Edge := ⟨628,629,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false]⟩

def rowRight10 : Edge := ⟨629,630,0,0,0,false,[
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false)]⟩

def rowRight11 : Edge := ⟨630,0,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false]⟩

def rowReturn0 : Edge := ⟨29,518,1,2,-1,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))))]⟩

def rowReturn1 : Edge := ⟨35,518,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false]⟩

def rowReturn2 : Edge := ⟨45,518,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowReturn3 : Edge := ⟨47,518,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowReturn4 : Edge := ⟨59,518,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowReturn5 : Edge := ⟨61,518,1,2,-3,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-7,Dir.S⟩,false⟩ false (.last ⟨⟨0,-6,Dir.S⟩,false⟩ true))))]⟩

def rowReturn6 : Edge := ⟨71,518,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowReturn7 : Edge := ⟨77,518,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false]⟩

def rowReturn8 : Edge := ⟨91,518,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false]⟩

def rowReturn9 : Edge := ⟨95,518,1,2,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowReturn10 : Edge := ⟨99,518,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,0,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))))]⟩

def rowReturn11 : Edge := ⟨374,518,1,1,-2,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.last ⟨⟨0,-1,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,-2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-6,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))))]⟩

def rowReturn12 : Edge := ⟨518,519,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,3,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,3,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-3,Dir.E⟩,false⟩ true]⟩

def rowReturn13 : Edge := ⟨519,520,2,1,0,true,[
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.last ⟨⟨0,2,Dir.S⟩,true⟩ true)))),
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.last ⟨⟨0,0,Dir.S⟩,true⟩ true)),
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowReturn14 : Edge := ⟨520,521,2,1,2,true,[
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,2,Dir.W⟩,true⟩ false)),
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,3,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.last ⟨⟨0,3,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,1,Dir.W⟩,true⟩ false))),
  .more ⟨⟨0,1,Dir.E⟩,true⟩ false (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowReturn15 : Edge := ⟨521,522,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.last ⟨⟨0,1,Dir.S⟩,true⟩ true)),
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.last ⟨⟨0,0,Dir.S⟩,true⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowReturn16 : Edge := ⟨522,523,3,1,3,true,[
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.last ⟨⟨0,3,Dir.W⟩,true⟩ false)),
  .last ⟨⟨0,4,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,2,Dir.W⟩,true⟩ false)),
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)]⟩

def rowReturn17 : Edge := ⟨523,524,2,1,0,true,[
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.last ⟨⟨0,2,Dir.S⟩,true⟩ true)),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.last ⟨⟨0,1,Dir.S⟩,true⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowReturn18 : Edge := ⟨524,525,2,1,2,true,[
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,2,Dir.W⟩,true⟩ false)),
  .last ⟨⟨0,3,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.more ⟨⟨0,1,Dir.W⟩,true⟩ true (.last ⟨⟨0,1,Dir.W⟩,true⟩ false)),
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,true⟩ false (.more ⟨⟨0,0,Dir.W⟩,true⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowReturn19 : Edge := ⟨525,522,1,1,-1,true,[
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.last ⟨⟨0,1,Dir.S⟩,true⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-1,Dir.S⟩,true⟩ false (.last ⟨⟨0,0,Dir.S⟩,true⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,true⟩ true (.more ⟨⟨0,-5,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowReturn20 : Edge := ⟨523,640,1,0,0,false,[
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.last ⟨⟨0,1,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.last ⟨⟨0,0,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩

def rowReturn21 : Edge := ⟨640,641,0,0,0,false,[
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩

def rowReturn22 : Edge := ⟨641,642,0,0,0,false,[
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false]⟩

def rowReturn23 : Edge := ⟨642,643,0,0,0,false,[
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)]⟩

def rowReturn24 : Edge := ⟨643,644,0,0,0,false,[
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.last ⟨⟨0,0,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,-1,Dir.N⟩,false⟩ true (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false]⟩

def rowReturn25 : Edge := ⟨644,645,0,0,0,false,[
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩

def rowReturn26 : Edge := ⟨645,646,0,0,0,false,[
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩

def rowReturn27 : Edge := ⟨646,647,0,0,0,false,[
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)]⟩

def rowReturn28 : Edge := ⟨647,0,0,0,0,false,[
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false]⟩

end Diagonal.Choice.Detour.Network
