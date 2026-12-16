import DCert

namespace Diagonal.Choice.Detour.Network.Gate588
set_option maxRecDepth 8192
set_option maxHeartbeats 14000000

def pattern : Profile := ⟨fun i => i==2 || i==4 || i==5 || i==9 || i==14 || i==15, 16⟩

def table : Table
| 1 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 2 => [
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
| 3 => [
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
| 4 => [
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 5 => [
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
| 6 => [
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 7 => [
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
| 8 => [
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
| 9 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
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
| 10 => [
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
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
| 11 => [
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
| 12 => [
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 13 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 14 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 15 => [
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 16 => [
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩)]
| 17 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩)]
| 18 => [
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩)]
| 19 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩)]
| 20 => [
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩)]
| 21 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩)]
| 22 => [
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩)]
| 23 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩)]
| 24 => [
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
| 25 => [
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
| 26 => [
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
| 27 => [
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
| _ => []

def sw0 : Edge := ⟨1,4,0,0,0,false,[
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)))]⟩
def sw1 : Edge := ⟨4,5,0,0,0,false,[
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))))))]⟩
def sw2 : Edge := ⟨5,6,0,0,0,false,[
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
def sw3 : Edge := ⟨6,7,0,0,0,false,[
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.last ⟨⟨0,3,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))))),
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw4 : Edge := ⟨7,8,0,0,0,false,[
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
def sw5 : Edge := ⟨8,9,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true))),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))]⟩
def sw6 : Edge := ⟨9,10,0,0,0,false,[
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,4,Dir.W⟩,false⟩ false)))),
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
def sw7 : Edge := ⟨10,11,0,0,0,false,[
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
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
def sw8 : Edge := ⟨11,2,0,0,0,false,[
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
def sw9 : Edge := ⟨2,12,0,0,0,false,[
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw10 : Edge := ⟨12,13,0,0,0,false,[
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw11 : Edge := ⟨13,14,0,0,0,false,[
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw12 : Edge := ⟨14,15,0,0,0,false,[
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw13 : Edge := ⟨15,16,0,0,0,false,[
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.last ⟨⟨0,6,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩
def sw14 : Edge := ⟨16,17,0,0,0,false,[
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false))]⟩
def sw15 : Edge := ⟨17,18,0,0,0,false,[
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.last ⟨⟨0,6,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false]⟩
def sw16 : Edge := ⟨18,19,0,0,0,false,[
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,6,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)]⟩
def sw17 : Edge := ⟨19,20,0,0,0,false,[
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.last ⟨⟨0,5,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,4,Dir.N⟩,false⟩ true (.last ⟨⟨0,4,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false]⟩
def sw18 : Edge := ⟨20,21,0,0,0,false,[
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.last ⟨⟨0,5,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,5,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,4,Dir.W⟩,false⟩ false)]⟩
def sw19 : Edge := ⟨21,22,0,0,0,false,[
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,7,Dir.N⟩,false⟩ true (.more ⟨⟨0,7,Dir.S⟩,false⟩ false (.last ⟨⟨0,7,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false]⟩
def sw20 : Edge := ⟨22,23,0,0,0,false,[
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,7,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,7,Dir.W⟩,false⟩ false)]⟩
def sw21 : Edge := ⟨23,0,0,0,0,false,[
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false]⟩
def sw22 : Edge := ⟨2,24,0,0,0,false,[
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
def sw23 : Edge := ⟨24,2,0,0,0,false,[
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
def sw24 : Edge := ⟨2,25,0,0,0,false,[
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
def sw25 : Edge := ⟨25,3,0,0,0,false,[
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
def sw26 : Edge := ⟨3,26,0,0,0,false,[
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
def sw27 : Edge := ⟨26,2,0,0,0,false,[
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
def sw28 : Edge := ⟨3,27,0,0,0,false,[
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
def sw29 : Edge := ⟨27,3,0,0,0,false,[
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
def bank : List Edge := [
  sw0, sw1, sw2, sw3, sw4, sw5, sw6, sw7, sw8, sw9,
  sw10, sw11, sw12, sw13, sw14, sw15, sw16, sw17, sw18, sw19,
  sw20, sw21, sw22, sw23, sw24, sw25, sw26, sw27, sw28, sw29]
theorem checked : bank.all (Edge.test pattern table)=true := by decide +kernel
theorem certified : Valid pattern table bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩

theorem r0 : Rule bank 1 4 0 0 false 9 712 :=
  rule sw0 (List.getElem_mem (l:=bank) (n:=0) (by decide))
theorem r1 : Rule bank 4 5 0 0 false 17 196766 :=
  rule sw1 (List.getElem_mem (l:=bank) (n:=1) (by decide))
theorem r2 : Rule bank 5 6 0 0 false 16 74119 :=
  rule sw2 (List.getElem_mem (l:=bank) (n:=2) (by decide))
theorem r3 : Rule bank 6 7 0 0 false 16 74503 :=
  rule sw3 (List.getElem_mem (l:=bank) (n:=3) (by decide))
theorem r4 : Rule bank 7 8 0 0 false 21 3539491 :=
  rule sw4 (List.getElem_mem (l:=bank) (n:=4) (by decide))
theorem r5 : Rule bank 8 9 0 0 false 24 27398706 :=
  rule sw5 (List.getElem_mem (l:=bank) (n:=5) (by decide))
theorem r6 : Rule bank 9 10 0 0 false 30 1745494644 :=
  rule sw6 (List.getElem_mem (l:=bank) (n:=6) (by decide))
theorem r7 : Rule bank 10 11 0 0 false 26 102843728 :=
  rule sw7 (List.getElem_mem (l:=bank) (n:=7) (by decide))
theorem r8 : Rule bank 11 2 0 0 false 20 1190570 :=
  rule sw8 (List.getElem_mem (l:=bank) (n:=8) (by decide))
theorem r9 : Rule bank 2 12 0 0 false 22 4741654 :=
  rule sw9 (List.getElem_mem (l:=bank) (n:=9) (by decide))
theorem r10 : Rule bank 12 13 0 0 false 19 853571 :=
  rule sw10 (List.getElem_mem (l:=bank) (n:=10) (by decide))
theorem r11 : Rule bank 13 14 0 0 false 16 100753 :=
  rule sw11 (List.getElem_mem (l:=bank) (n:=11) (by decide))
theorem r12 : Rule bank 14 15 0 0 false 16 100549 :=
  rule sw12 (List.getElem_mem (l:=bank) (n:=12) (by decide))
theorem r13 : Rule bank 15 16 0 0 false 12 4837 :=
  rule sw13 (List.getElem_mem (l:=bank) (n:=13) (by decide))
theorem r14 : Rule bank 16 17 0 0 false 14 21330 :=
  rule sw14 (List.getElem_mem (l:=bank) (n:=14) (by decide))
theorem r15 : Rule bank 17 18 0 0 false 14 19338 :=
  rule sw15 (List.getElem_mem (l:=bank) (n:=15) (by decide))
theorem r16 : Rule bank 18 19 0 0 false 16 73222 :=
  rule sw16 (List.getElem_mem (l:=bank) (n:=16) (by decide))
theorem r17 : Rule bank 19 20 0 0 false 15 40198 :=
  rule sw17 (List.getElem_mem (l:=bank) (n:=17) (by decide))
theorem r18 : Rule bank 20 21 0 0 false 9 582 :=
  rule sw18 (List.getElem_mem (l:=bank) (n:=18) (by decide))
theorem r19 : Rule bank 21 22 0 0 false 7 138 :=
  rule sw19 (List.getElem_mem (l:=bank) (n:=19) (by decide))
theorem r20 : Rule bank 22 23 0 0 false 4 16 :=
  rule sw20 (List.getElem_mem (l:=bank) (n:=20) (by decide))
theorem r21 : Rule bank 23 0 0 0 false 2 4 :=
  rule sw21 (List.getElem_mem (l:=bank) (n:=21) (by decide))
theorem r22 : Rule bank 2 24 0 0 false 20 1190570 :=
  rule sw22 (List.getElem_mem (l:=bank) (n:=22) (by decide))
theorem r23 : Rule bank 24 2 0 0 false 20 1190570 :=
  rule sw23 (List.getElem_mem (l:=bank) (n:=23) (by decide))
theorem r24 : Rule bank 2 25 0 0 false 20 1223210 :=
  rule sw24 (List.getElem_mem (l:=bank) (n:=24) (by decide))
theorem r25 : Rule bank 25 3 0 0 false 20 1745450 :=
  rule sw25 (List.getElem_mem (l:=bank) (n:=25) (by decide))
theorem r26 : Rule bank 3 26 0 0 false 20 1616042 :=
  rule sw26 (List.getElem_mem (l:=bank) (n:=26) (by decide))
theorem r27 : Rule bank 26 2 0 0 false 20 1190570 :=
  rule sw27 (List.getElem_mem (l:=bank) (n:=27) (by decide))
theorem r28 : Rule bank 3 27 0 0 false 20 1745450 :=
  rule sw28 (List.getElem_mem (l:=bank) (n:=28) (by decide))
theorem r29 : Rule bank 27 3 0 0 false 20 1745450 :=
  rule sw29 (List.getElem_mem (l:=bank) (n:=29) (by decide))

theorem tail : Paths bank 2 0 166 1 := (onePath (lift r9 0 (by decide) (onePath (lift r10 0 (by decide) (onePath (lift r11 0 (by decide) (onePath (lift r12 0 (by decide) (onePath (lift r13 0 (by decide) (onePath (lift r14 0 (by decide) (onePath (lift r15 0 (by decide) (onePath (lift r16 0 (by decide) (onePath (lift r17 0 (by decide) (onePath (lift r18 0 (by decide) (onePath (lift r19 0 (by decide) (onePath (lift r20 0 (by decide) (onePath (lift r21 0 (by decide) done))))))))))))))))))))))))))

theorem middle (n : Nat) :
    Paths bank 2 0 (206+40*n) (2^n) ∧ Paths bank 3 0 (206+40*n) (2^n) := by
  induction n with
  | zero => exact ⟨(onePath (lift r22 0 (by decide) (onePath (lift r23 0 (by decide) tail)))), (onePath (lift r26 0 (by decide) (onePath (lift r27 0 (by decide) tail))))⟩
  | succ n ih =>
    rw [show 206+40*(n+1)=20+(20+(206+40*n)) by omega,
      show 2^(n+1)=2^n+2^n by rw [Nat.pow_succ];omega]
    exact ⟨forget (insert (lift r22 0 (by decide) (onePath (lift r23 0 (by decide) ih.1))) (single (lift r24 0 (by decide) (onePath (lift r25 0 (by decide) ih.2)))) (by decide)), forget (insert (lift r26 0 (by decide) (onePath (lift r27 0 (by decide) ih.1))) (single (lift r28 0 (by decide) (onePath (lift r29 0 (by decide) ih.2)))) (by decide))⟩

theorem series {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (n : Nat) :
    Many f m (388+40*n) (2^n) := by
  have a := multiplicity hm ext periodic certified (onePath (lift r0 0 (by decide) (onePath (lift r1 0 (by decide) (onePath (lift r2 0 (by decide) (onePath (lift r3 0 (by decide) (onePath (lift r4 0 (by decide) (onePath (lift r5 0 (by decide) (onePath (lift r6 0 (by decide) (onePath (lift r7 0 (by decide) (onePath (lift r8 0 (by decide) (middle n).1))))))))))))))))))
  rw [show 3+(9+(17+(16+(16+(21+(24+(30+(26+(20+(206+40*n))))))))))=388+40*n by omega] at a
  exact a

def exampleWord : Policy := fun i => pattern.opening (i%16)
theorem fits : pattern.Supports exampleWord := by
  constructor
  · have q : ∀ i : Fin 9, exampleWord i.val=opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩
  · have q : ∀ i : Fin 16, exampleWord i.val=pattern.opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩

theorem exampleSeries (n : Nat) : Many exampleWord 16 (388+40*n) (2^n) :=
  series (by decide) fits (by intro i; simp [exampleWord]) n

end Diagonal.Choice.Detour.Network.Gate588
#print axioms Diagonal.Choice.Detour.Network.Gate588.series
#print axioms Diagonal.Choice.Detour.Network.Gate588.exampleSeries

namespace Diagonal.Choice.Detour.Network.Gate808
set_option maxRecDepth 8192
set_option maxHeartbeats 14000000

def pattern : Profile := ⟨fun i => i==2 || i==4 || i==5 || i==9 || i==15 || i==16, 18⟩

def table : Table
| 1 => [
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩)]
| 2 => [
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 3 => [
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 4 => [
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 5 => [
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
| 6 => [
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 7 => [
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩),
  (⟨⟨0,5,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 8 => [
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 9 => [
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,8,Dir.S⟩,false⟩),
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 10 => [
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 11 => [
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,9,Dir.S⟩,false⟩),
  (⟨⟨0,10,Dir.E⟩,false⟩,⟨⟨-1,10,Dir.S⟩,false⟩),
  (⟨⟨0,11,Dir.E⟩,false⟩,⟨⟨-1,11,Dir.S⟩,false⟩),
  (⟨⟨0,12,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,9,Dir.E⟩,false⟩,⟨⟨-1,9,Dir.S⟩,false⟩),
  (⟨⟨0,10,Dir.E⟩,false⟩,⟨⟨-1,10,Dir.S⟩,false⟩),
  (⟨⟨0,11,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 12 => [
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,11,Dir.W⟩,false⟩),
  (⟨⟨0,12,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 13 => [
  (⟨⟨0,12,Dir.E⟩,false⟩,⟨⟨-1,12,Dir.S⟩,false⟩),
  (⟨⟨0,13,Dir.E⟩,false⟩,⟨⟨-1,13,Dir.S⟩,false⟩),
  (⟨⟨0,14,Dir.E⟩,false⟩,⟨⟨-1,14,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,12,Dir.E⟩,false⟩,⟨⟨-1,12,Dir.S⟩,false⟩),
  (⟨⟨0,13,Dir.E⟩,false⟩,⟨⟨-1,13,Dir.S⟩,false⟩),
  (⟨⟨0,14,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 14 => [
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 15 => [
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 16 => [
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 17 => [
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 18 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 19 => [
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 20 => [
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 21 => [
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩)]
| 22 => [
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,19,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 23 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,19,Dir.N⟩,false⟩,⟨⟨-1,18,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,0,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,-1,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,false⟩,⟨⟨-1,-2,Dir.W⟩,false⟩)]
| 24 => [
  (⟨⟨0,19,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,19,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,1,Dir.S⟩,false⟩),
  (⟨⟨0,2,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩)]
| 25 => [
  (⟨⟨0,19,Dir.N⟩,false⟩,⟨⟨-1,18,Dir.W⟩,false⟩),
  (⟨⟨0,19,Dir.N⟩,false⟩,⟨⟨-1,18,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,2,Dir.N⟩,false⟩,⟨⟨-1,1,Dir.W⟩,false⟩),
  (⟨⟨0,1,Dir.N⟩,false⟩,⟨⟨-1,0,Dir.W⟩,false⟩)]
| 26 => [
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,4,Dir.E⟩,false⟩,⟨⟨-1,3,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩),
  (⟨⟨0,3,Dir.E⟩,false⟩,⟨⟨-1,2,Dir.S⟩,false⟩)]
| 27 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,4,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,3,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩),
  (⟨⟨0,3,Dir.N⟩,false⟩,⟨⟨-1,2,Dir.W⟩,false⟩)]
| 28 => [
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,5,Dir.S⟩,false⟩),
  (⟨⟨0,6,Dir.E⟩,false⟩,⟨⟨-1,4,Dir.S⟩,false⟩)]
| 29 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,6,Dir.N⟩,false⟩,⟨⟨-1,5,Dir.W⟩,false⟩),
  (⟨⟨0,5,Dir.N⟩,false⟩,⟨⟨-1,4,Dir.W⟩,false⟩)]
| 30 => [
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,8,Dir.E⟩,false⟩,⟨⟨-1,7,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩),
  (⟨⟨0,7,Dir.E⟩,false⟩,⟨⟨-1,6,Dir.S⟩,false⟩)]
| 31 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,8,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,7,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩),
  (⟨⟨0,7,Dir.N⟩,false⟩,⟨⟨-1,6,Dir.W⟩,false⟩)]
| 32 => [
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,10,Dir.S⟩,false⟩),
  (⟨⟨0,11,Dir.E⟩,false⟩,⟨⟨-1,9,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,9,Dir.S⟩,false⟩),
  (⟨⟨0,10,Dir.E⟩,false⟩,⟨⟨-1,8,Dir.S⟩,false⟩)]
| 33 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,10,Dir.W⟩,false⟩),
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,10,Dir.W⟩,false⟩),
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,10,Dir.N⟩,false⟩,⟨⟨-1,9,Dir.W⟩,false⟩),
  (⟨⟨0,9,Dir.N⟩,false⟩,⟨⟨-1,8,Dir.W⟩,false⟩)]
| 34 => [
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,11,Dir.S⟩,false⟩),
  (⟨⟨0,12,Dir.E⟩,false⟩,⟨⟨-1,11,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,10,Dir.S⟩,false⟩),
  (⟨⟨0,11,Dir.E⟩,false⟩,⟨⟨-1,10,Dir.S⟩,false⟩)]
| 35 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,12,Dir.W⟩,false⟩),
  (⟨⟨0,12,Dir.N⟩,false⟩,⟨⟨-1,11,Dir.W⟩,false⟩),
  (⟨⟨0,12,Dir.N⟩,false⟩,⟨⟨-1,11,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,11,Dir.W⟩,false⟩),
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,10,Dir.W⟩,false⟩),
  (⟨⟨0,11,Dir.N⟩,false⟩,⟨⟨-1,10,Dir.W⟩,false⟩)]
| 36 => [
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,19,Dir.E⟩,false⟩,⟨⟨-1,18,Dir.S⟩,false⟩),
  (⟨⟨0,19,Dir.E⟩,false⟩,⟨⟨-1,14,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,13,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,13,Dir.S⟩,false⟩),
  (⟨⟨0,14,Dir.E⟩,false⟩,⟨⟨-1,12,Dir.S⟩,false⟩)]
| 37 => [
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,18,Dir.W⟩,false⟩),
  (⟨⟨0,19,Dir.N⟩,false⟩,⟨⟨-1,18,Dir.W⟩,false⟩),
  (⟨⟨0,19,Dir.N⟩,false⟩,⟨⟨-1,18,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,13,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,13,Dir.W⟩,false⟩),
  (⟨⟨0,14,Dir.N⟩,false⟩,⟨⟨-1,13,Dir.W⟩,false⟩),
  (⟨⟨0,13,Dir.N⟩,false⟩,⟨⟨-1,12,Dir.W⟩,false⟩)]
| 38 => [
  (⟨⟨0,19,Dir.E⟩,false⟩,⟨⟨-1,19,Dir.S⟩,false⟩),
  (⟨⟨0,19,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,18,Dir.E⟩,false⟩,⟨⟨-1,14,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,14,Dir.S⟩,false⟩)]
| 39 => [
  (⟨⟨0,19,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,16,Dir.N⟩,false⟩,⟨⟨-1,15,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩),
  (⟨⟨0,15,Dir.N⟩,false⟩,⟨⟨-1,14,Dir.W⟩,false⟩)]
| 40 => [
  (⟨⟨0,20,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩)]
| 41 => [
  (⟨⟨0,20,Dir.N⟩,false⟩,⟨⟨-1,19,Dir.W⟩,false⟩),
  (⟨⟨0,19,Dir.N⟩,false⟩,⟨⟨-1,18,Dir.W⟩,false⟩),
  (⟨⟨0,18,Dir.N⟩,false⟩,⟨⟨-1,17,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩),
  (⟨⟨0,17,Dir.N⟩,false⟩,⟨⟨-1,16,Dir.W⟩,false⟩)]
| 42 => [
  (⟨⟨0,20,Dir.E⟩,false⟩,⟨⟨-1,19,Dir.S⟩,false⟩),
  (⟨⟨0,20,Dir.E⟩,false⟩,⟨⟨-1,19,Dir.S⟩,false⟩)]
| 43 => [
  (⟨⟨0,20,Dir.N⟩,false⟩,⟨⟨-1,19,Dir.W⟩,false⟩),
  (⟨⟨0,20,Dir.N⟩,false⟩,⟨⟨-1,19,Dir.W⟩,false⟩)]
| 44 => [
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 45 => [
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 46 => [
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| 47 => [
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,17,Dir.E⟩,false⟩,⟨⟨-1,17,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,1,Dir.E⟩,false⟩,⟨⟨-1,0,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,15,Dir.S⟩,false⟩),
  (⟨⟨0,16,Dir.E⟩,false⟩,⟨⟨-1,16,Dir.S⟩,false⟩),
  (⟨⟨0,15,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-1,Dir.S⟩,false⟩)]
| _ => []

def sw0 : Edge := ⟨1,4,0,0,0,false,[
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)))]⟩
def sw1 : Edge := ⟨4,5,0,0,0,false,[
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,1,Dir.N⟩,false⟩ true (.last ⟨⟨0,2,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))))))]⟩
def sw2 : Edge := ⟨5,6,0,0,0,false,[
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
def sw3 : Edge := ⟨6,7,0,0,0,false,[
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.last ⟨⟨0,3,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,3,Dir.N⟩,false⟩ true (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .more ⟨⟨0,2,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.more ⟨⟨0,4,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw4 : Edge := ⟨7,8,0,0,0,false,[
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,5,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,3,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,4,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw5 : Edge := ⟨8,9,0,0,0,false,[
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.last ⟨⟨0,6,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,6,Dir.N⟩,false⟩ true (.more ⟨⟨0,7,Dir.S⟩,false⟩ false (.more ⟨⟨0,8,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))))),
  .more ⟨⟨0,5,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.more ⟨⟨0,7,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw6 : Edge := ⟨9,10,0,0,0,false,[
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,7,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,8,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,9,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,6,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,7,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw7 : Edge := ⟨10,11,0,0,0,false,[
  .more ⟨⟨0,8,Dir.N⟩,false⟩ true (.last ⟨⟨0,9,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,9,Dir.N⟩,false⟩ true (.more ⟨⟨0,10,Dir.S⟩,false⟩ false (.more ⟨⟨0,11,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,8,Dir.N⟩,false⟩ true (.more ⟨⟨0,9,Dir.S⟩,false⟩ false (.more ⟨⟨0,10,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw8 : Edge := ⟨11,12,0,0,0,false,[
  .last ⟨⟨0,9,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,10,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,11,Dir.E⟩,false⟩ false (.last ⟨⟨0,11,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,12,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,9,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,10,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,11,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw9 : Edge := ⟨12,13,0,0,0,false,[
  .more ⟨⟨0,11,Dir.N⟩,false⟩ true (.last ⟨⟨0,12,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,12,Dir.N⟩,false⟩ true (.more ⟨⟨0,13,Dir.S⟩,false⟩ false (.more ⟨⟨0,14,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,11,Dir.N⟩,false⟩ true (.more ⟨⟨0,12,Dir.S⟩,false⟩ false (.more ⟨⟨0,13,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw10 : Edge := ⟨13,14,0,0,0,false,[
  .last ⟨⟨0,12,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,13,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,14,Dir.E⟩,false⟩ false (.last ⟨⟨0,14,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,12,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,13,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,14,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw11 : Edge := ⟨14,15,0,0,0,false,[
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.last ⟨⟨0,15,Dir.S⟩,false⟩ true),
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))))]⟩
def sw12 : Edge := ⟨15,16,0,0,0,false,[
  .last ⟨⟨0,15,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.last ⟨⟨0,15,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.last ⟨⟨0,15,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw13 : Edge := ⟨16,17,0,0,0,false,[
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw14 : Edge := ⟨17,18,0,0,0,false,[
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.last ⟨⟨0,17,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw15 : Edge := ⟨18,19,0,0,0,false,[
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw16 : Edge := ⟨19,2,0,0,0,false,[
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw17 : Edge := ⟨3,20,0,0,0,false,[
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw18 : Edge := ⟨20,21,0,0,0,false,[
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false))),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.last ⟨⟨0,15,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw19 : Edge := ⟨21,22,0,0,0,false,[
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.more ⟨⟨0,18,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true))))))),
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,15,Dir.S⟩,false⟩ true))))))),
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw20 : Edge := ⟨22,23,0,0,0,false,[
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.last ⟨⟨0,17,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.last ⟨⟨0,17,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,18,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,19,Dir.E⟩,false⟩ false (.more ⟨⟨0,18,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,0,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,15,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.last ⟨⟨0,15,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw21 : Edge := ⟨23,24,0,0,0,false,[
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,19,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,18,Dir.N⟩,false⟩ true (.more ⟨⟨0,18,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false]⟩
def sw22 : Edge := ⟨24,25,0,0,0,false,[
  .more ⟨⟨0,19,Dir.E⟩,false⟩ false (.last ⟨⟨0,18,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,19,Dir.E⟩,false⟩ false (.more ⟨⟨0,18,Dir.W⟩,false⟩ true (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.last ⟨⟨0,17,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.more ⟨⟨0,2,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.last ⟨⟨0,17,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,2,Dir.E⟩,false⟩ false (.more ⟨⟨0,1,Dir.W⟩,false⟩ true (.last ⟨⟨0,0,Dir.W⟩,false⟩ false))]⟩
def sw23 : Edge := ⟨25,26,0,0,0,false,[
  .last ⟨⟨0,19,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,19,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.last ⟨⟨0,18,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,3,Dir.S⟩,false⟩ false (.last ⟨⟨0,3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,2,Dir.S⟩,false⟩ false (.last ⟨⟨0,2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false]⟩
def sw24 : Edge := ⟨26,27,0,0,0,false,[
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.last ⟨⟨0,17,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,18,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.more ⟨⟨0,4,Dir.W⟩,false⟩ true (.last ⟨⟨0,3,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,4,Dir.E⟩,false⟩ false (.last ⟨⟨0,3,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.more ⟨⟨0,3,Dir.W⟩,false⟩ true (.last ⟨⟨0,2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,3,Dir.E⟩,false⟩ false (.last ⟨⟨0,2,Dir.W⟩,false⟩ false)]⟩
def sw25 : Edge := ⟨27,28,0,0,0,false,[
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.last ⟨⟨0,18,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.last ⟨⟨0,5,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,4,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,5,Dir.S⟩,false⟩ false (.last ⟨⟨0,4,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,3,Dir.N⟩,false⟩ false]⟩
def sw26 : Edge := ⟨28,29,0,0,0,false,[
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.last ⟨⟨0,17,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,18,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,6,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.more ⟨⟨0,6,Dir.W⟩,false⟩ true (.last ⟨⟨0,5,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,5,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,6,Dir.E⟩,false⟩ false (.more ⟨⟨0,5,Dir.W⟩,false⟩ true (.last ⟨⟨0,4,Dir.W⟩,false⟩ false))]⟩
def sw27 : Edge := ⟨29,30,0,0,0,false,[
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.last ⟨⟨0,18,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,7,Dir.S⟩,false⟩ false (.last ⟨⟨0,7,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,6,Dir.S⟩,false⟩ false (.last ⟨⟨0,6,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,5,Dir.N⟩,false⟩ false]⟩
def sw28 : Edge := ⟨30,31,0,0,0,false,[
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.last ⟨⟨0,17,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,18,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.more ⟨⟨0,8,Dir.W⟩,false⟩ true (.last ⟨⟨0,7,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,8,Dir.E⟩,false⟩ false (.last ⟨⟨0,7,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.more ⟨⟨0,7,Dir.W⟩,false⟩ true (.last ⟨⟨0,6,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,7,Dir.E⟩,false⟩ false (.last ⟨⟨0,6,Dir.W⟩,false⟩ false)]⟩
def sw29 : Edge := ⟨31,32,0,0,0,false,[
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.last ⟨⟨0,18,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,10,Dir.S⟩,false⟩ false (.last ⟨⟨0,9,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,8,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,9,Dir.S⟩,false⟩ false (.last ⟨⟨0,8,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,7,Dir.N⟩,false⟩ false]⟩
def sw30 : Edge := ⟨32,33,0,0,0,false,[
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.last ⟨⟨0,17,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,18,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,10,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,11,Dir.E⟩,false⟩ false (.more ⟨⟨0,10,Dir.W⟩,false⟩ true (.last ⟨⟨0,9,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,9,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,10,Dir.E⟩,false⟩ false (.more ⟨⟨0,9,Dir.W⟩,false⟩ true (.last ⟨⟨0,8,Dir.W⟩,false⟩ false))]⟩
def sw31 : Edge := ⟨33,34,0,0,0,false,[
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.last ⟨⟨0,18,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,11,Dir.S⟩,false⟩ false (.last ⟨⟨0,11,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,11,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,10,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,10,Dir.S⟩,false⟩ false (.last ⟨⟨0,10,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,10,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,9,Dir.N⟩,false⟩ false]⟩
def sw32 : Edge := ⟨34,35,0,0,0,false,[
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.last ⟨⟨0,17,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,18,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.more ⟨⟨0,12,Dir.W⟩,false⟩ true (.last ⟨⟨0,11,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,12,Dir.E⟩,false⟩ false (.last ⟨⟨0,11,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.more ⟨⟨0,11,Dir.W⟩,false⟩ true (.last ⟨⟨0,10,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,11,Dir.E⟩,false⟩ false (.last ⟨⟨0,10,Dir.W⟩,false⟩ false)]⟩
def sw33 : Edge := ⟨35,36,0,0,0,false,[
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.last ⟨⟨0,18,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,17,Dir.S⟩,false⟩ false (.more ⟨⟨0,18,Dir.S⟩,false⟩ false (.more ⟨⟨0,18,Dir.S⟩,false⟩ false (.more ⟨⟨0,14,Dir.S⟩,false⟩ false (.last ⟨⟨0,13,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,12,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,12,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.last ⟨⟨0,17,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.more ⟨⟨0,13,Dir.S⟩,false⟩ false (.last ⟨⟨0,12,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,11,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,11,Dir.N⟩,false⟩ false]⟩
def sw34 : Edge := ⟨36,37,0,0,0,false,[
  .last ⟨⟨0,18,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.last ⟨⟨0,18,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,19,Dir.E⟩,false⟩ false (.last ⟨⟨0,18,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,19,Dir.E⟩,false⟩ false (.more ⟨⟨0,18,Dir.W⟩,false⟩ true (.last ⟨⟨0,14,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,13,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,13,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,14,Dir.E⟩,false⟩ false (.more ⟨⟨0,13,Dir.W⟩,false⟩ true (.last ⟨⟨0,12,Dir.W⟩,false⟩ false))]⟩
def sw35 : Edge := ⟨37,38,0,0,0,false,[
  .more ⟨⟨0,18,Dir.N⟩,false⟩ true (.last ⟨⟨0,19,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,19,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,19,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,18,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,15,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,14,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,17,Dir.N⟩,false⟩ true (.more ⟨⟨0,14,Dir.S⟩,false⟩ false (.last ⟨⟨0,14,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,14,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,13,Dir.N⟩,false⟩ false]⟩
def sw36 : Edge := ⟨38,39,0,0,0,false,[
  .last ⟨⟨0,19,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,19,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.last ⟨⟨0,15,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,18,Dir.E⟩,false⟩ false (.more ⟨⟨0,17,Dir.W⟩,false⟩ true (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,14,Dir.W⟩,false⟩ false))))),
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.last ⟨⟨0,14,Dir.W⟩,false⟩ false)]⟩
def sw37 : Edge := ⟨39,40,0,0,0,false,[
  .more ⟨⟨0,19,Dir.N⟩,false⟩ true (.last ⟨⟨0,17,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.last ⟨⟨0,16,Dir.S⟩,false⟩ true),
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false]⟩
def sw38 : Edge := ⟨40,41,0,0,0,false,[
  .more ⟨⟨0,20,Dir.E⟩,false⟩ false (.more ⟨⟨0,19,Dir.W⟩,false⟩ true (.more ⟨⟨0,18,Dir.W⟩,false⟩ true (.last ⟨⟨0,17,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)]⟩
def sw39 : Edge := ⟨41,42,0,0,0,false,[
  .last ⟨⟨0,20,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,19,Dir.N⟩,false⟩ true (.more ⟨⟨0,19,Dir.S⟩,false⟩ false (.last ⟨⟨0,19,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,18,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false]⟩
def sw40 : Edge := ⟨42,43,0,0,0,false,[
  .more ⟨⟨0,20,Dir.E⟩,false⟩ false (.last ⟨⟨0,19,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,20,Dir.E⟩,false⟩ false (.last ⟨⟨0,19,Dir.W⟩,false⟩ false)]⟩
def sw41 : Edge := ⟨43,0,0,0,0,false,[
  .last ⟨⟨0,20,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,20,Dir.N⟩,false⟩ false]⟩
def sw42 : Edge := ⟨2,44,0,0,0,false,[
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw43 : Edge := ⟨44,2,0,0,0,false,[
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw44 : Edge := ⟨2,45,0,0,0,false,[
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false]⟩
def sw45 : Edge := ⟨45,3,0,0,0,false,[
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def sw46 : Edge := ⟨3,46,0,0,0,false,[
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))))]⟩
def sw47 : Edge := ⟨46,2,0,0,0,false,[
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)]⟩
def sw48 : Edge := ⟨3,47,0,0,0,false,[
  .last ⟨⟨0,17,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,16,Dir.N⟩,false⟩ true (.more ⟨⟨0,16,Dir.S⟩,false⟩ false (.last ⟨⟨0,17,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,-1,Dir.S⟩,false⟩ false (.more ⟨⟨0,0,Dir.S⟩,false⟩ false (.last ⟨⟨0,0,Dir.S⟩,false⟩ true)))),
  .last ⟨⟨0,0,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,16,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,15,Dir.N⟩,false⟩ true (.more ⟨⟨0,15,Dir.S⟩,false⟩ false (.last ⟨⟨0,16,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,15,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,14,Dir.N⟩,false⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-1,Dir.S⟩,false⟩ true))]⟩
def sw49 : Edge := ⟨47,3,0,0,0,false,[
  .more ⟨⟨0,17,Dir.E⟩,false⟩ false (.more ⟨⟨0,16,Dir.W⟩,false⟩ true (.last ⟨⟨0,16,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,17,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,0,Dir.E⟩,false⟩ false (.last ⟨⟨0,-1,Dir.W⟩,false⟩ false),
  .last ⟨⟨0,0,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,false⟩ false (.last ⟨⟨0,0,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,16,Dir.E⟩,false⟩ false (.more ⟨⟨0,15,Dir.W⟩,false⟩ true (.last ⟨⟨0,15,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,16,Dir.E⟩,false⟩ true,
  .more ⟨⟨0,15,Dir.E⟩,false⟩ false (.more ⟨⟨0,14,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,-1,Dir.E⟩,false⟩ true]⟩
def bank : List Edge := [
  sw0, sw1, sw2, sw3, sw4, sw5, sw6, sw7, sw8, sw9,
  sw10, sw11, sw12, sw13, sw14, sw15, sw16, sw17, sw18, sw19,
  sw20, sw21, sw22, sw23, sw24, sw25, sw26, sw27, sw28, sw29,
  sw30, sw31, sw32, sw33, sw34, sw35, sw36, sw37, sw38, sw39,
  sw40, sw41, sw42, sw43, sw44, sw45, sw46, sw47, sw48, sw49]
theorem checked : bank.all (Edge.test pattern table)=true := by decide +kernel
theorem certified : Valid pattern table bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩

theorem r0 : Rule bank 1 4 0 0 false 9 712 :=
  rule sw0 (List.getElem_mem (l:=bank) (n:=0) (by decide))
theorem r1 : Rule bank 4 5 0 0 false 17 196766 :=
  rule sw1 (List.getElem_mem (l:=bank) (n:=1) (by decide))
theorem r2 : Rule bank 5 6 0 0 false 16 74119 :=
  rule sw2 (List.getElem_mem (l:=bank) (n:=2) (by decide))
theorem r3 : Rule bank 6 7 0 0 false 16 73927 :=
  rule sw3 (List.getElem_mem (l:=bank) (n:=3) (by decide))
theorem r4 : Rule bank 7 8 0 0 false 16 74179 :=
  rule sw4 (List.getElem_mem (l:=bank) (n:=4) (by decide))
theorem r5 : Rule bank 8 9 0 0 false 16 74503 :=
  rule sw5 (List.getElem_mem (l:=bank) (n:=5) (by decide))
theorem r6 : Rule bank 9 10 0 0 false 16 104707 :=
  rule sw6 (List.getElem_mem (l:=bank) (n:=6) (by decide))
theorem r7 : Rule bank 10 11 0 0 false 16 100615 :=
  rule sw7 (List.getElem_mem (l:=bank) (n:=7) (by decide))
theorem r8 : Rule bank 11 12 0 0 false 16 104707 :=
  rule sw8 (List.getElem_mem (l:=bank) (n:=8) (by decide))
theorem r9 : Rule bank 12 13 0 0 false 16 100615 :=
  rule sw9 (List.getElem_mem (l:=bank) (n:=9) (by decide))
theorem r10 : Rule bank 13 14 0 0 false 16 104707 :=
  rule sw10 (List.getElem_mem (l:=bank) (n:=10) (by decide))
theorem r11 : Rule bank 14 15 0 0 false 16 98887 :=
  rule sw11 (List.getElem_mem (l:=bank) (n:=11) (by decide))
theorem r12 : Rule bank 15 16 0 0 false 21 2384035 :=
  rule sw12 (List.getElem_mem (l:=bank) (n:=12) (by decide))
theorem r13 : Rule bank 16 17 0 0 false 23 9507034 :=
  rule sw13 (List.getElem_mem (l:=bank) (n:=13) (by decide))
theorem r14 : Rule bank 17 18 0 0 false 28 304097944 :=
  rule sw14 (List.getElem_mem (l:=bank) (n:=14) (by decide))
theorem r15 : Rule bank 18 19 0 0 false 25 38021800 :=
  rule sw15 (List.getElem_mem (l:=bank) (n:=15) (by decide))
theorem r16 : Rule bank 19 2 0 0 false 20 1190570 :=
  rule sw16 (List.getElem_mem (l:=bank) (n:=16) (by decide))
theorem r17 : Rule bank 3 20 0 0 false 20 1616042 :=
  rule sw17 (List.getElem_mem (l:=bank) (n:=17) (by decide))
theorem r18 : Rule bank 20 21 0 0 false 20 1193140 :=
  rule sw18 (List.getElem_mem (l:=bank) (n:=18) (by decide))
theorem r19 : Rule bank 21 22 0 0 false 30 1233200644 :=
  rule sw19 (List.getElem_mem (l:=bank) (n:=19) (by decide))
theorem r20 : Rule bank 22 23 0 0 false 36 105311510851 :=
  rule sw20 (List.getElem_mem (l:=bank) (n:=20) (by decide))
theorem r21 : Rule bank 23 24 0 0 false 24 19563176 :=
  rule sw21 (List.getElem_mem (l:=bank) (n:=21) (by decide))
theorem r22 : Rule bank 24 25 0 0 false 24 21595288 :=
  rule sw22 (List.getElem_mem (l:=bank) (n:=22) (by decide))
theorem r23 : Rule bank 25 26 0 0 false 24 19563176 :=
  rule sw23 (List.getElem_mem (l:=bank) (n:=23) (by decide))
theorem r24 : Rule bank 26 27 0 0 false 20 1157226 :=
  rule sw24 (List.getElem_mem (l:=bank) (n:=24) (by decide))
theorem r25 : Rule bank 27 28 0 0 false 20 1222826 :=
  rule sw25 (List.getElem_mem (l:=bank) (n:=25) (by decide))
theorem r26 : Rule bank 28 29 0 0 false 20 1354026 :=
  rule sw26 (List.getElem_mem (l:=bank) (n:=26) (by decide))
theorem r27 : Rule bank 29 30 0 0 false 20 1222826 :=
  rule sw27 (List.getElem_mem (l:=bank) (n:=27) (by decide))
theorem r28 : Rule bank 30 31 0 0 false 20 1157226 :=
  rule sw28 (List.getElem_mem (l:=bank) (n:=28) (by decide))
theorem r29 : Rule bank 31 32 0 0 false 20 1222826 :=
  rule sw29 (List.getElem_mem (l:=bank) (n:=29) (by decide))
theorem r30 : Rule bank 32 33 0 0 false 20 1354026 :=
  rule sw30 (List.getElem_mem (l:=bank) (n:=30) (by decide))
theorem r31 : Rule bank 33 34 0 0 false 20 1222826 :=
  rule sw31 (List.getElem_mem (l:=bank) (n:=31) (by decide))
theorem r32 : Rule bank 34 35 0 0 false 20 1157226 :=
  rule sw32 (List.getElem_mem (l:=bank) (n:=32) (by decide))
theorem r33 : Rule bank 35 36 0 0 false 22 4809238 :=
  rule sw33 (List.getElem_mem (l:=bank) (n:=33) (by decide))
theorem r34 : Rule bank 36 37 0 0 false 19 668803 :=
  rule sw34 (List.getElem_mem (l:=bank) (n:=34) (by decide))
theorem r35 : Rule bank 37 38 0 0 false 14 19027 :=
  rule sw35 (List.getElem_mem (l:=bank) (n:=35) (by decide))
theorem r36 : Rule bank 38 39 0 0 false 14 18309 :=
  rule sw36 (List.getElem_mem (l:=bank) (n:=36) (by decide))
theorem r37 : Rule bank 39 40 0 0 false 13 10051 :=
  rule sw37 (List.getElem_mem (l:=bank) (n:=37) (by decide))
theorem r38 : Rule bank 40 41 0 0 false 9 582 :=
  rule sw38 (List.getElem_mem (l:=bank) (n:=38) (by decide))
theorem r39 : Rule bank 41 42 0 0 false 7 138 :=
  rule sw39 (List.getElem_mem (l:=bank) (n:=39) (by decide))
theorem r40 : Rule bank 42 43 0 0 false 4 16 :=
  rule sw40 (List.getElem_mem (l:=bank) (n:=40) (by decide))
theorem r41 : Rule bank 43 0 0 0 false 2 4 :=
  rule sw41 (List.getElem_mem (l:=bank) (n:=41) (by decide))
theorem r42 : Rule bank 2 44 0 0 false 20 1190570 :=
  rule sw42 (List.getElem_mem (l:=bank) (n:=42) (by decide))
theorem r43 : Rule bank 44 2 0 0 false 20 1190570 :=
  rule sw43 (List.getElem_mem (l:=bank) (n:=43) (by decide))
theorem r44 : Rule bank 2 45 0 0 false 20 1223210 :=
  rule sw44 (List.getElem_mem (l:=bank) (n:=44) (by decide))
theorem r45 : Rule bank 45 3 0 0 false 20 1745450 :=
  rule sw45 (List.getElem_mem (l:=bank) (n:=45) (by decide))
theorem r46 : Rule bank 3 46 0 0 false 20 1616042 :=
  rule sw46 (List.getElem_mem (l:=bank) (n:=46) (by decide))
theorem r47 : Rule bank 46 2 0 0 false 20 1190570 :=
  rule sw47 (List.getElem_mem (l:=bank) (n:=47) (by decide))
theorem r48 : Rule bank 3 47 0 0 false 20 1745450 :=
  rule sw48 (List.getElem_mem (l:=bank) (n:=48) (by decide))
theorem r49 : Rule bank 47 3 0 0 false 20 1745450 :=
  rule sw49 (List.getElem_mem (l:=bank) (n:=49) (by decide))

theorem tail : Paths bank 3 0 462 1 := (onePath (lift r17 0 (by decide) (onePath (lift r18 0 (by decide) (onePath (lift r19 0 (by decide) (onePath (lift r20 0 (by decide) (onePath (lift r21 0 (by decide) (onePath (lift r22 0 (by decide) (onePath (lift r23 0 (by decide) (onePath (lift r24 0 (by decide) (onePath (lift r25 0 (by decide) (onePath (lift r26 0 (by decide) (onePath (lift r27 0 (by decide) (onePath (lift r28 0 (by decide) (onePath (lift r29 0 (by decide) (onePath (lift r30 0 (by decide) (onePath (lift r31 0 (by decide) (onePath (lift r32 0 (by decide) (onePath (lift r33 0 (by decide) (onePath (lift r34 0 (by decide) (onePath (lift r35 0 (by decide) (onePath (lift r36 0 (by decide) (onePath (lift r37 0 (by decide) (onePath (lift r38 0 (by decide) (onePath (lift r39 0 (by decide) (onePath (lift r40 0 (by decide) (onePath (lift r41 0 (by decide) done))))))))))))))))))))))))))))))))))))))))))))))))))

theorem middle (n : Nat) :
    Paths bank 2 0 (502+40*n) (2^n) ∧ Paths bank 3 0 (502+40*n) (2^n) := by
  induction n with
  | zero => exact ⟨(onePath (lift r44 0 (by decide) (onePath (lift r45 0 (by decide) tail)))), (onePath (lift r48 0 (by decide) (onePath (lift r49 0 (by decide) tail))))⟩
  | succ n ih =>
    rw [show 502+40*(n+1)=20+(20+(502+40*n)) by omega,
      show 2^(n+1)=2^n+2^n by rw [Nat.pow_succ];omega]
    exact ⟨forget (insert (lift r42 0 (by decide) (onePath (lift r43 0 (by decide) ih.1))) (single (lift r44 0 (by decide) (onePath (lift r45 0 (by decide) ih.2)))) (by decide)), forget (insert (lift r46 0 (by decide) (onePath (lift r47 0 (by decide) ih.1))) (single (lift r48 0 (by decide) (onePath (lift r49 0 (by decide) ih.2)))) (by decide))⟩

theorem series {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (n : Nat) :
    Many f m (808+40*n) (2^n) := by
  have a := multiplicity hm ext periodic certified (onePath (lift r0 0 (by decide) (onePath (lift r1 0 (by decide) (onePath (lift r2 0 (by decide) (onePath (lift r3 0 (by decide) (onePath (lift r4 0 (by decide) (onePath (lift r5 0 (by decide) (onePath (lift r6 0 (by decide) (onePath (lift r7 0 (by decide) (onePath (lift r8 0 (by decide) (onePath (lift r9 0 (by decide) (onePath (lift r10 0 (by decide) (onePath (lift r11 0 (by decide) (onePath (lift r12 0 (by decide) (onePath (lift r13 0 (by decide) (onePath (lift r14 0 (by decide) (onePath (lift r15 0 (by decide) (onePath (lift r16 0 (by decide) (middle n).1))))))))))))))))))))))))))))))))))
  rw [show 3+(9+(17+(16+(16+(16+(16+(16+(16+(16+(16+(16+(16+(21+(23+(28+(25+(20+(502+40*n))))))))))))))))))=808+40*n by omega] at a
  exact a

def exampleWord : Policy := fun i => pattern.opening (i%18)
theorem fits : pattern.Supports exampleWord := by
  constructor
  · have q : ∀ i : Fin 9, exampleWord i.val=opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩
  · have q : ∀ i : Fin 18, exampleWord i.val=pattern.opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩

theorem exampleSeries (n : Nat) : Many exampleWord 18 (808+40*n) (2^n) :=
  series (by decide) fits (by intro i; simp [exampleWord]) n

end Diagonal.Choice.Detour.Network.Gate808
#print axioms Diagonal.Choice.Detour.Network.Gate808.series
#print axioms Diagonal.Choice.Detour.Network.Gate808.exampleSeries
