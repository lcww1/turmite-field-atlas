import DCert

/-! Interfaces reconstructed from the two fresh 372/1092 records. -/
namespace Diagonal.Choice.Detour.Network.Forty
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

def pattern : Profile := ⟨fun i => i==2 || i==4 || i==5 || i==9, 15⟩

def table : Table
| 1 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 2 => [
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 3 => [
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 4 => [
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 5 => [
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 6 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 7 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 8 => [
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 9 => [
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 10 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 11 => [
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 12 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 13 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 14 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 15 => [
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 16 => [
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 17 => [
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,8,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩)]
| 18 => [
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩)]
| 19 => [
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩)]
| 20 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩)]
| 21 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩)]
| 22 => [
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩)]
| 23 => [
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩)]
| 24 => [
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩)]
| 25 => [
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 26 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 27 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 28 => [
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 29 => [
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 30 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 31 => [
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 32 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 33 => [
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 34 => [
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 35 => [
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩)]
| 36 => [
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩)]
| 37 => [
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩)]
| _ => []

def sw0 : Edge := ⟨1,2,0,0,0,false,[
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)))]⟩
def sw1 : Edge := ⟨2,3,0,0,0,false,[
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))))))]⟩
def sw2 : Edge := ⟨3,4,0,0,0,false,[
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw3 : Edge := ⟨4,5,0,0,0,false,[
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.last ⟨⟨0,3,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw4 : Edge := ⟨4,25,0,0,0,false,[
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.last ⟨⟨0,3,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))))),
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw5 : Edge := ⟨5,6,0,0,0,false,[
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw6 : Edge := ⟨6,7,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw7 : Edge := ⟨6,27,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw8 : Edge := ⟨7,8,0,0,0,false,[
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw9 : Edge := ⟨8,9,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw10 : Edge := ⟨8,11,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))]⟩
def sw11 : Edge := ⟨8,29,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))]⟩
def sw12 : Edge := ⟨8,31,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))]⟩
def sw13 : Edge := ⟨9,10,0,0,0,false,[
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw14 : Edge := ⟨10,9,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw15 : Edge := ⟨10,11,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw16 : Edge := ⟨10,29,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw17 : Edge := ⟨10,31,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw18 : Edge := ⟨11,12,0,0,0,false,[
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw19 : Edge := ⟨12,13,0,0,0,false,[
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.last ⟨⟨0,6,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.more ⟨⟨0,7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))]⟩
def sw20 : Edge := ⟨13,14,0,0,0,false,[
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,7,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw21 : Edge := ⟨14,15,0,0,0,false,[
  .more ⟨⟨0,8,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw22 : Edge := ⟨15,16,0,0,0,false,[
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.more ⟨⟨0,8,Dir.W⟩,false⟩ true (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw23 : Edge := ⟨16,17,0,0,0,false,[
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,8,Dir.N⟩,false⟩ true (.last ⟨⟨0,8,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩
def sw24 : Edge := ⟨17,18,0,0,0,false,[
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.last ⟨⟨0,8,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false))]⟩
def sw25 : Edge := ⟨18,19,0,0,0,false,[
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.last ⟨⟨0,7,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false]⟩
def sw26 : Edge := ⟨19,20,0,0,0,false,[
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,7,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)]⟩
def sw27 : Edge := ⟨20,21,0,0,0,false,[
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.last ⟨⟨0,6,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false]⟩
def sw28 : Edge := ⟨21,22,0,0,0,false,[
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.last ⟨⟨0,4,Dir.W⟩,false⟩ false)))]⟩
def sw29 : Edge := ⟨22,23,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.last ⟨⟨0,6,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false]⟩
def sw30 : Edge := ⟨23,24,0,0,0,false,[
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,6,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,6,Dir.W⟩,false⟩ false)]⟩
def sw31 : Edge := ⟨24,0,0,0,0,false,[
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false]⟩
def sw32 : Edge := ⟨25,26,0,0,0,false,[
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw33 : Edge := ⟨26,7,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))]⟩
def sw34 : Edge := ⟨26,27,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw35 : Edge := ⟨27,28,0,0,0,false,[
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,4,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw36 : Edge := ⟨28,9,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw37 : Edge := ⟨28,11,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw38 : Edge := ⟨28,29,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw39 : Edge := ⟨28,31,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw40 : Edge := ⟨29,30,0,0,0,false,[
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw41 : Edge := ⟨30,9,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw42 : Edge := ⟨30,11,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))]⟩
def sw43 : Edge := ⟨30,29,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))]⟩
def sw44 : Edge := ⟨30,31,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))]⟩
def sw45 : Edge := ⟨31,32,0,0,0,false,[
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw46 : Edge := ⟨32,13,0,0,0,false,[
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.last ⟨⟨0,6,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.more ⟨⟨0,7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw47 : Edge := ⟨2,33,0,0,0,false,[
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))))]⟩
def sw48 : Edge := ⟨33,34,0,0,0,false,[
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw49 : Edge := ⟨34,35,0,0,0,false,[
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,3,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.last ⟨⟨0,0,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩
def sw50 : Edge := ⟨35,36,0,0,0,false,[
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false))]⟩
def sw51 : Edge := ⟨36,37,0,0,0,false,[
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,1,Dir.S⟩,false⟩ true))))))))]⟩
def sw52 : Edge := ⟨37,4,0,0,2,false,[
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,2,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)]⟩
def bank : List Edge := [
  sw0, sw1, sw2, sw3, sw4, sw5, sw6, sw7, sw8, sw9,
  sw10, sw11, sw12, sw13, sw14, sw15, sw16, sw17, sw18, sw19,
  sw20, sw21, sw22, sw23, sw24, sw25, sw26, sw27, sw28, sw29,
  sw30, sw31, sw32, sw33, sw34, sw35, sw36, sw37, sw38, sw39,
  sw40, sw41, sw42, sw43, sw44, sw45, sw46, sw47, sw48, sw49,
  sw50, sw51, sw52]
theorem checked : bank.all (Edge.test pattern table)=true := by decide +kernel
theorem certified : Valid pattern table bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩
theorem separate : bank.Pairwise Distinct := by decide +kernel

theorem r0 : Rule bank 1 2 0 0 false 9 712 :=
  rule sw0 (List.getElem_mem (l:=bank) (n:=0) (by decide))
theorem r1 : Rule bank 2 3 0 0 false 17 196766 :=
  rule sw1 (List.getElem_mem (l:=bank) (n:=1) (by decide))
theorem r2 : Rule bank 3 4 0 0 false 16 74119 :=
  rule sw2 (List.getElem_mem (l:=bank) (n:=2) (by decide))
theorem r3 : Rule bank 4 5 0 0 false 16 73927 :=
  rule sw3 (List.getElem_mem (l:=bank) (n:=3) (by decide))
theorem r4 : Rule bank 4 25 0 0 false 16 74503 :=
  rule sw4 (List.getElem_mem (l:=bank) (n:=4) (by decide))
theorem r5 : Rule bank 5 6 0 0 false 21 2384035 :=
  rule sw5 (List.getElem_mem (l:=bank) (n:=5) (by decide))
theorem r6 : Rule bank 6 7 0 0 false 23 9716506 :=
  rule sw6 (List.getElem_mem (l:=bank) (n:=6) (by decide))
theorem r7 : Rule bank 6 27 0 0 false 23 9507034 :=
  rule sw7 (List.getElem_mem (l:=bank) (n:=7) (by decide))
theorem r8 : Rule bank 7 8 0 0 false 28 436373656 :=
  rule sw8 (List.getElem_mem (l:=bank) (n:=8) (by decide))
theorem r9 : Rule bank 8 9 0 0 false 25 51421864 :=
  rule sw9 (List.getElem_mem (l:=bank) (n:=9) (by decide))
theorem r10 : Rule bank 8 11 0 0 false 27 210116696 :=
  rule sw10 (List.getElem_mem (l:=bank) (n:=10) (by decide))
theorem r11 : Rule bank 8 29 0 0 false 25 54692008 :=
  rule sw11 (List.getElem_mem (l:=bank) (n:=11) (by decide))
theorem r12 : Rule bank 8 31 0 0 false 27 203524184 :=
  rule sw12 (List.getElem_mem (l:=bank) (n:=12) (by decide))
theorem r13 : Rule bank 9 10 0 0 false 20 1190570 :=
  rule sw13 (List.getElem_mem (l:=bank) (n:=13) (by decide))
theorem r14 : Rule bank 10 9 0 0 false 20 1190570 :=
  rule sw14 (List.getElem_mem (l:=bank) (n:=14) (by decide))
theorem r15 : Rule bank 10 11 0 0 false 22 4810774 :=
  rule sw15 (List.getElem_mem (l:=bank) (n:=15) (by decide))
theorem r16 : Rule bank 10 29 0 0 false 20 1223210 :=
  rule sw16 (List.getElem_mem (l:=bank) (n:=16) (by decide))
theorem r17 : Rule bank 10 31 0 0 false 22 4741654 :=
  rule sw17 (List.getElem_mem (l:=bank) (n:=17) (by decide))
theorem r18 : Rule bank 11 12 0 0 false 19 837763 :=
  rule sw18 (List.getElem_mem (l:=bank) (n:=18) (by decide))
theorem r19 : Rule bank 12 13 0 0 false 17 198931 :=
  rule sw19 (List.getElem_mem (l:=bank) (n:=19) (by decide))
theorem r20 : Rule bank 13 14 0 0 false 14 18535 :=
  rule sw20 (List.getElem_mem (l:=bank) (n:=20) (by decide))
theorem r21 : Rule bank 14 15 0 0 false 10 1177 :=
  rule sw21 (List.getElem_mem (l:=bank) (n:=21) (by decide))
theorem r22 : Rule bank 15 16 0 0 false 14 25230 :=
  rule sw22 (List.getElem_mem (l:=bank) (n:=22) (by decide))
theorem r23 : Rule bank 16 17 0 0 false 13 9518 :=
  rule sw23 (List.getElem_mem (l:=bank) (n:=23) (by decide))
theorem r24 : Rule bank 17 18 0 0 false 16 85144 :=
  rule sw24 (List.getElem_mem (l:=bank) (n:=24) (by decide))
theorem r25 : Rule bank 18 19 0 0 false 16 75868 :=
  rule sw25 (List.getElem_mem (l:=bank) (n:=25) (by decide))
theorem r26 : Rule bank 19 20 0 0 false 16 71800 :=
  rule sw26 (List.getElem_mem (l:=bank) (n:=26) (by decide))
theorem r27 : Rule bank 20 21 0 0 false 15 39144 :=
  rule sw27 (List.getElem_mem (l:=bank) (n:=27) (by decide))
theorem r28 : Rule bank 21 22 0 0 false 9 708 :=
  rule sw28 (List.getElem_mem (l:=bank) (n:=28) (by decide))
theorem r29 : Rule bank 22 23 0 0 false 7 168 :=
  rule sw29 (List.getElem_mem (l:=bank) (n:=29) (by decide))
theorem r30 : Rule bank 23 24 0 0 false 4 16 :=
  rule sw30 (List.getElem_mem (l:=bank) (n:=30) (by decide))
theorem r31 : Rule bank 24 0 0 0 false 2 4 :=
  rule sw31 (List.getElem_mem (l:=bank) (n:=31) (by decide))
theorem r32 : Rule bank 25 26 0 0 false 21 3539491 :=
  rule sw32 (List.getElem_mem (l:=bank) (n:=32) (by decide))
theorem r33 : Rule bank 26 7 0 0 false 23 13699354 :=
  rule sw33 (List.getElem_mem (l:=bank) (n:=33) (by decide))
theorem r34 : Rule bank 26 27 0 0 false 23 12862042 :=
  rule sw34 (List.getElem_mem (l:=bank) (n:=34) (by decide))
theorem r35 : Rule bank 27 28 0 0 false 28 304097944 :=
  rule sw35 (List.getElem_mem (l:=bank) (n:=35) (by decide))
theorem r36 : Rule bank 28 9 0 0 false 25 38021800 :=
  rule sw36 (List.getElem_mem (l:=bank) (n:=36) (by decide))
theorem r37 : Rule bank 28 11 0 0 false 27 153198680 :=
  rule sw37 (List.getElem_mem (l:=bank) (n:=37) (by decide))
theorem r38 : Rule bank 28 29 0 0 false 25 38840488 :=
  rule sw38 (List.getElem_mem (l:=bank) (n:=38) (by decide))
theorem r39 : Rule bank 28 31 0 0 false 27 151545944 :=
  rule sw39 (List.getElem_mem (l:=bank) (n:=39) (by decide))
theorem r40 : Rule bank 29 30 0 0 false 20 1745450 :=
  rule sw40 (List.getElem_mem (l:=bank) (n:=40) (by decide))
theorem r41 : Rule bank 30 9 0 0 false 20 1616042 :=
  rule sw41 (List.getElem_mem (l:=bank) (n:=41) (by decide))
theorem r42 : Rule bank 30 11 0 0 false 22 6653974 :=
  rule sw42 (List.getElem_mem (l:=bank) (n:=42) (by decide))
theorem r43 : Rule bank 30 29 0 0 false 20 1745450 :=
  rule sw43 (List.getElem_mem (l:=bank) (n:=43) (by decide))
theorem r44 : Rule bank 30 31 0 0 false 22 6382102 :=
  rule sw44 (List.getElem_mem (l:=bank) (n:=44) (by decide))
theorem r45 : Rule bank 31 32 0 0 false 19 593539 :=
  rule sw45 (List.getElem_mem (l:=bank) (n:=45) (by decide))
theorem r46 : Rule bank 32 13 0 0 false 17 148243 :=
  rule sw46 (List.getElem_mem (l:=bank) (n:=46) (by decide))
theorem r47 : Rule bank 2 33 0 0 false 15 49310 :=
  rule sw47 (List.getElem_mem (l:=bank) (n:=47) (by decide))
theorem r48 : Rule bank 33 34 0 0 false 18 401957 :=
  rule sw48 (List.getElem_mem (l:=bank) (n:=48) (by decide))
theorem r49 : Rule bank 34 35 0 0 false 12 5062 :=
  rule sw49 (List.getElem_mem (l:=bank) (n:=49) (by decide))
theorem r50 : Rule bank 35 36 0 0 false 6 84 :=
  rule sw50 (List.getElem_mem (l:=bank) (n:=50) (by decide))
theorem r51 : Rule bank 36 37 0 0 false 14 24637 :=
  rule sw51 (List.getElem_mem (l:=bank) (n:=51) (by decide))
theorem r52 : Rule bank 37 4 0 0 false 16 74119 :=
  rule sw52 (List.getElem_mem (l:=bank) (n:=52) (by decide))

theorem tail : Paths bank 11 0 172 1 ∧ Paths bank 31 0 172 1 :=
  ⟨(onePath (lift r18 0 (by decide) (onePath (lift r19 0 (by decide) (onePath (lift r20 0 (by decide) (onePath (lift r21 0 (by decide) (onePath (lift r22 0 (by decide) (onePath (lift r23 0 (by decide) (onePath (lift r24 0 (by decide) (onePath (lift r25 0 (by decide) (onePath (lift r26 0 (by decide) (onePath (lift r27 0 (by decide) (onePath (lift r28 0 (by decide) (onePath (lift r29 0 (by decide) (onePath (lift r30 0 (by decide) (onePath (lift r31 0 (by decide) done)))))))))))))))))))))))))))),
   (onePath (lift r45 0 (by decide) (onePath (lift r46 0 (by decide) (onePath (lift r20 0 (by decide) (onePath (lift r21 0 (by decide) (onePath (lift r22 0 (by decide) (onePath (lift r23 0 (by decide) (onePath (lift r24 0 (by decide) (onePath (lift r25 0 (by decide) (onePath (lift r26 0 (by decide) (onePath (lift r27 0 (by decide) (onePath (lift r28 0 (by decide) (onePath (lift r29 0 (by decide) (onePath (lift r30 0 (by decide) (onePath (lift r31 0 (by decide) done))))))))))))))))))))))))))))⟩

theorem middle (n : Nat) :
    (Paths bank 10 0 (194+40*n) (2*2^n) ∧ Paths bank 30 0 (194+40*n) (2*2^n)) ∧
    (Paths bank 8 0 (199+40*n) (2*2^n) ∧ Paths bank 28 0 (199+40*n) (2*2^n)) := by
  induction n with
  | zero =>
    rw [show 2*2^(0:Nat)=(1:Nat)+1 by decide]
    exact ⟨⟨forget (insert (lift r17 0 (by decide) tail.2) (single (lift r15 0 (by decide) tail.1)) (by decide)),
      forget (insert (lift r44 0 (by decide) tail.2) (single (lift r42 0 (by decide) tail.1)) (by decide))⟩,
      ⟨forget (insert (lift r12 0 (by decide) tail.2) (single (lift r10 0 (by decide) tail.1)) (by decide)),
      forget (insert (lift r39 0 (by decide) tail.2) (single (lift r37 0 (by decide) tail.1)) (by decide))⟩⟩
  | succ n ih =>
    have a := (onePath (lift r13 0 (by decide) ih.1.1))
    have b := (onePath (lift r40 0 (by decide) ih.1.2))
    rw [show 194+40*(n+1)=20+(20+(194+40*n)) by omega,
      show 199+40*(n+1)=25+(20+(194+40*n)) by omega,
      show 2*2^(n+1)=2*2^n+2*2^n by rw [Nat.pow_succ];omega]
    exact ⟨⟨forget (insert (lift r14 0 (by decide) a) (single (lift r16 0 (by decide) b)) (by decide)),
      forget (insert (lift r41 0 (by decide) a) (single (lift r43 0 (by decide) b)) (by decide))⟩,
      ⟨forget (insert (lift r9 0 (by decide) a) (single (lift r11 0 (by decide) b)) (by decide)),
      forget (insert (lift r36 0 (by decide) a) (single (lift r38 0 (by decide) b)) (by decide))⟩⟩

theorem core (n : Nat) : Paths bank 4 0 (287+40*n) (8*2^n) := by
  have a := (onePath (lift r8 0 (by decide) (middle n).2.1))
  have b := (onePath (lift r35 0 (by decide) (middle n).2.2))
  have c := forget (insert (lift r7 0 (by decide) b) (single (lift r6 0 (by decide) a)) (by decide))
  have d := forget (insert (lift r34 0 (by decide) b) (single (lift r33 0 (by decide) a)) (by decide))
  have x := (onePath (lift r5 0 (by decide) c))
  have y := (onePath (lift r32 0 (by decide) d))
  rw [show 287+40*n=16+(21+(23+(28+(199+40*n)))) by omega,
      show 8*2^n=2*2^n+2*2^n+(2*2^n+2*2^n) by omega]
  exact forget (insert (lift r3 0 (by decide) x) (single (lift r4 0 (by decide) y)) (by decide))

theorem two_series {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (n : Nat) :
    Many f m (332+40*n) (8*2^n) ∧ Many f m (380+40*n) (8*2^n) := by
  have a := multiplicity hm ext periodic certified (onePath (lift r0 0 (by decide) (onePath (lift r1 0 (by decide) (onePath (lift r2 0 (by decide) (core n)))))))
  have b := multiplicity hm ext periodic certified (onePath (lift r0 0 (by decide) (onePath (lift r47 0 (by decide) (onePath (lift r48 0 (by decide) (onePath (lift r49 0 (by decide) (onePath (lift r50 0 (by decide) (onePath (lift r51 0 (by decide) (onePath (lift r52 0 (by decide) (core n)))))))))))))))
  constructor
  · rw [show 3+(9+(17+(16+(287+40*n))))=332+40*n by omega] at a
    exact a
  · rw [show 3+(9+(15+(18+(12+(6+(14+(16+(287+40*n))))))))=380+40*n by omega] at b
    exact b

def word13 : Policy := fun i => pattern.opening (i%13)
theorem fits : pattern.Supports word13 := by
  constructor
  · have q : ∀ i : Fin 9, word13 i.val=opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩
  · have q : ∀ i : Fin 15, word13 i.val=pattern.opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩

theorem thirteen (n : Nat) :
    Many word13 13 (332+40*n) (8*2^n) ∧ Many word13 13 (380+40*n) (8*2^n) :=
  two_series (by decide) fits (by intro i; simp [word13]) n

end Diagonal.Choice.Detour.Network.Forty
#print axioms Diagonal.Choice.Detour.Network.Forty.two_series
#print axioms Diagonal.Choice.Detour.Network.Forty.thirteen
