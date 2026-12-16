import DCounters
import DSigns
/-!
# Transparent row choices

A zero-based option designates a target interface by its low bit. The
other bits select the internal route between the two interfaces. We use
the two or eight choices with unit horizontal origin shift per target.
-/
namespace Diagonal.Choice
open Dir
def bit {n : Nat} (i : Fin n) : Fin 2 := ⟨i.val%2,by omega⟩
def offset (p : Bool) : Nat := if p then 48 else 0
def prefixDepth (p : Bool) : Nat := if p then 12 else 8
def prefixX (p : Bool) : Int := if p then 10 else 8
def prefixCost (p : Bool) : Nat := 106+offset p
def shortDepth (p : Bool) : Nat := if p then 18 else 14
def nextDepth (p : Bool) : Nat := if p then 22 else 18

def entrance : Fin 2 → List Request
| 0 => [
  (⟨⟨0,0,N⟩,true⟩,⟨⟨-1,0,W⟩,true⟩),
  (⟨⟨0,1,N⟩,true⟩,⟨⟨-1,-9,W⟩,false⟩),
  (⟨⟨0,-8,N⟩,false⟩,⟨⟨-1,-9,W⟩,false⟩),
  (⟨⟨0,-7,N⟩,false⟩,⟨⟨-1,-8,W⟩,false⟩),
  (⟨⟨0,0,N⟩,true⟩,⟨⟨-1,-10,W⟩,false⟩)]
| 1 => [
  (⟨⟨0,0,N⟩,true⟩,⟨⟨-1,0,W⟩,true⟩),
  (⟨⟨0,1,N⟩,true⟩,⟨⟨-1,-9,W⟩,false⟩),
  (⟨⟨0,0,N⟩,true⟩,⟨⟨-1,-10,W⟩,false⟩),
  (⟨⟨0,-9,N⟩,false⟩,⟨⟨-1,-10,W⟩,false⟩),
  (⟨⟨0,-8,N⟩,false⟩,⟨⟨-1,-9,W⟩,false⟩)]

def exitPort : Fin 2 → List Request
| 0 => [
  (⟨⟨0,1,E⟩,true⟩,⟨⟨-1,0,S⟩,true⟩),
  (⟨⟨0,0,E⟩,true⟩,⟨⟨-1,-10,S⟩,false⟩),
  (⟨⟨0,-9,E⟩,false⟩,⟨⟨-1,-10,S⟩,false⟩),
  (⟨⟨0,-9,E⟩,false⟩,⟨⟨-1,-9,S⟩,false⟩),
  (⟨⟨0,-8,E⟩,false⟩,⟨⟨-1,-9,S⟩,false⟩),
  (⟨⟨0,0,E⟩,true⟩,⟨⟨-1,-11,S⟩,false⟩),
  (⟨⟨0,-10,E⟩,false⟩,⟨⟨-1,-10,S⟩,false⟩)]
| 1 => [
  (⟨⟨0,1,E⟩,true⟩,⟨⟨-1,0,S⟩,true⟩),
  (⟨⟨0,0,E⟩,true⟩,⟨⟨-1,-10,S⟩,false⟩),
  (⟨⟨0,-9,E⟩,false⟩,⟨⟨-1,-9,S⟩,false⟩),
  (⟨⟨0,0,E⟩,true⟩,⟨⟨-1,-11,S⟩,false⟩),
  (⟨⟨0,-10,E⟩,false⟩,⟨⟨-1,-11,S⟩,false⟩),
  (⟨⟨0,-10,E⟩,false⟩,⟨⟨-1,-10,S⟩,false⟩),
  (⟨⟨0,-9,E⟩,false⟩,⟨⟨-1,-10,S⟩,false⟩)]

def piece0 : Layer := [
  .more ⟨⟨1,1,E⟩,false⟩ false (.last ⟨⟨1,0,W⟩,false⟩ false),
  .more ⟨⟨1,1,E⟩,false⟩ false (.more ⟨⟨1,1,W⟩,false⟩ true (.last ⟨⟨1,1,W⟩,false⟩ false)),
  .more ⟨⟨1,2,E⟩,false⟩ false (.more ⟨⟨1,1,W⟩,false⟩ true (.more ⟨⟨1,0,W⟩,false⟩ true (.last ⟨⟨1,-2,W⟩,false⟩ false)))]

def piece1 : Layer := [
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .last ⟨⟨2,2,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,0,N⟩,false⟩ true (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,2,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,0,S⟩,false⟩ false (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.last ⟨⟨2,-1,S⟩,false⟩ true)))))))))]

def piece2 : Layer := [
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

def piece3 : Layer := [
  .more ⟨⟨4,2,N⟩,false⟩ true (.last ⟨⟨4,3,S⟩,false⟩ true),
  .more ⟨⟨4,3,N⟩,false⟩ true (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.last ⟨⟨4,0,S⟩,false⟩ true)))),
  .more ⟨⟨4,2,N⟩,false⟩ true (.more ⟨⟨4,3,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.last ⟨⟨4,-1,S⟩,false⟩ true)))),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false]

def piece4 : Layer := [
  .last ⟨⟨5,3,E⟩,false⟩ true,
  .last ⟨⟨5,4,E⟩,false⟩ true,
  .more ⟨⟨5,5,E⟩,false⟩ false (.more ⟨⟨5,0,W⟩,false⟩ true (.last ⟨⟨5,-1,W⟩,false⟩ false)),
  .more ⟨⟨5,0,E⟩,false⟩ false (.last ⟨⟨5,-1,W⟩,false⟩ false),
  .last ⟨⟨5,0,E⟩,false⟩ true,
  .more ⟨⟨5,3,E⟩,false⟩ false (.last ⟨⟨5,3,W⟩,false⟩ false),
  .more ⟨⟨5,4,E⟩,false⟩ false (.more ⟨⟨5,-1,W⟩,false⟩ true (.last ⟨⟨5,-2,W⟩,false⟩ false)),
  .more ⟨⟨5,-1,E⟩,false⟩ false (.last ⟨⟨5,-2,W⟩,false⟩ false),
  .last ⟨⟨5,-1,E⟩,false⟩ true]

def piece5 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,2,S⟩,false⟩ false (.last ⟨⟨6,1,S⟩,false⟩ true))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .more ⟨⟨6,3,N⟩,false⟩ true (.last ⟨⟨6,4,S⟩,false⟩ true),
  .more ⟨⟨6,4,N⟩,false⟩ true (.more ⟨⟨6,5,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true))),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,-1,N⟩,false⟩ false]

def piece6 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .more ⟨⟨7,7,E⟩,false⟩ false (.last ⟨⟨7,2,W⟩,false⟩ false),
  .more ⟨⟨7,3,E⟩,false⟩ false (.more ⟨⟨7,2,W⟩,false⟩ true (.last ⟨⟨7,1,W⟩,false⟩ false)),
  .last ⟨⟨7,4,E⟩,false⟩ true,
  .last ⟨⟨7,5,E⟩,false⟩ true,
  .more ⟨⟨7,6,E⟩,false⟩ false (.more ⟨⟨7,5,W⟩,false⟩ true (.last ⟨⟨7,1,W⟩,false⟩ false)),
  .more ⟨⟨7,2,E⟩,false⟩ false (.more ⟨⟨7,1,W⟩,false⟩ true (.last ⟨⟨7,0,W⟩,false⟩ false))]

def piece7 : Layer := [
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,3,S⟩,false⟩ false (.last ⟨⟨8,3,S⟩,false⟩ true)),
  .last ⟨⟨8,3,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .more ⟨⟨8,6,N⟩,false⟩ true (.last ⟨⟨8,6,S⟩,false⟩ true),
  .more ⟨⟨8,5,N⟩,false⟩ true (.more ⟨⟨8,2,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)),
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .last ⟨⟨8,1,N⟩,false⟩ false]

def piece8 : Layer := [
  .more ⟨⟨9,8,E⟩,false⟩ false (.more ⟨⟨9,7,W⟩,false⟩ true (.more ⟨⟨9,4,W⟩,false⟩ true (.last ⟨⟨9,3,W⟩,false⟩ false))),
  .more ⟨⟨9,4,E⟩,false⟩ false (.last ⟨⟨9,3,W⟩,false⟩ false),
  .more ⟨⟨9,7,E⟩,false⟩ false (.last ⟨⟨9,6,W⟩,false⟩ false),
  .more ⟨⟨9,6,E⟩,false⟩ false (.more ⟨⟨9,5,W⟩,false⟩ true (.more ⟨⟨9,4,W⟩,false⟩ true (.more ⟨⟨9,4,W⟩,false⟩ true (.more ⟨⟨9,3,W⟩,false⟩ true (.last ⟨⟨9,2,W⟩,false⟩ false))))),
  .more ⟨⟨9,3,E⟩,false⟩ false (.last ⟨⟨9,2,W⟩,false⟩ false)]

def piece9 : Layer := [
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

def piece10 : Layer := [
  .more ⟨⟨11,8,E⟩,false⟩ false (.more ⟨⟨11,7,W⟩,false⟩ true (.more ⟨⟨11,6,W⟩,false⟩ true (.last ⟨⟨11,5,W⟩,false⟩ false))),
  .more ⟨⟨11,5,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false),
  .last ⟨⟨11,5,E⟩,false⟩ true,
  .more ⟨⟨11,5,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false)]

def piece11 : Layer := [
  .last ⟨⟨12,8,N⟩,false⟩ false,
  .more ⟨⟨12,7,N⟩,false⟩ true (.more ⟨⟨12,7,S⟩,false⟩ false (.last ⟨⟨12,7,S⟩,false⟩ true)),
  .last ⟨⟨12,6,N⟩,false⟩ false,
  .last ⟨⟨12,5,N⟩,false⟩ false,
  .last ⟨⟨12,5,N⟩,false⟩ false]

def piece12 : Layer := [
  .more ⟨⟨13,8,E⟩,false⟩ false (.last ⟨⟨13,7,W⟩,false⟩ false),
  .more ⟨⟨13,8,E⟩,false⟩ false (.last ⟨⟨13,7,W⟩,false⟩ false)]

def piece13 : Layer := [
  .last ⟨⟨14,8,N⟩,false⟩ false,
  .last ⟨⟨14,8,N⟩,false⟩ false]

def piece14 : Layer := [
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .more ⟨⟨2,1,N⟩,false⟩ true (.last ⟨⟨2,2,S⟩,false⟩ true),
  .last ⟨⟨2,2,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,false⟩ false,
  .more ⟨⟨2,0,N⟩,false⟩ true (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,-1,S⟩,false⟩ false (.more ⟨⟨2,0,S⟩,false⟩ false (.more ⟨⟨2,1,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.more ⟨⟨2,-2,S⟩,false⟩ false (.last ⟨⟨2,-1,S⟩,false⟩ true)))))))]

def piece15 : Layer := [
  .last ⟨⟨3,2,E⟩,false⟩ true,
  .more ⟨⟨3,2,E⟩,false⟩ false (.more ⟨⟨3,1,W⟩,false⟩ true (.last ⟨⟨3,2,W⟩,false⟩ false)),
  .more ⟨⟨3,1,E⟩,false⟩ false (.more ⟨⟨3,0,W⟩,false⟩ true (.last ⟨⟨3,-1,W⟩,false⟩ false)),
  .more ⟨⟨3,0,E⟩,false⟩ false (.last ⟨⟨3,-1,W⟩,false⟩ false),
  .last ⟨⟨3,0,E⟩,false⟩ true,
  .more ⟨⟨3,1,E⟩,false⟩ false (.last ⟨⟨3,1,W⟩,false⟩ false),
  .more ⟨⟨3,2,E⟩,false⟩ false (.more ⟨⟨3,-1,W⟩,false⟩ true (.last ⟨⟨3,-2,W⟩,false⟩ false)),
  .more ⟨⟨3,-1,E⟩,false⟩ false (.last ⟨⟨3,-2,W⟩,false⟩ false),
  .last ⟨⟨3,-1,E⟩,false⟩ true]

def piece16 : Layer := [
  .last ⟨⟨4,2,N⟩,false⟩ false,
  .more ⟨⟨4,1,N⟩,false⟩ true (.last ⟨⟨4,3,S⟩,false⟩ true),
  .last ⟨⟨4,1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false,
  .more ⟨⟨4,1,N⟩,false⟩ true (.last ⟨⟨4,2,S⟩,false⟩ true),
  .more ⟨⟨4,2,N⟩,false⟩ true (.last ⟨⟨4,0,S⟩,false⟩ true),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,-1,N⟩,false⟩ false]

def piece17 : Layer := [
  .more ⟨⟨5,2,E⟩,false⟩ false (.last ⟨⟨5,3,W⟩,false⟩ false),
  .last ⟨⟨5,2,E⟩,false⟩ true,
  .more ⟨⟨5,3,E⟩,false⟩ false (.more ⟨⟨5,3,W⟩,false⟩ true (.last ⟨⟨5,0,W⟩,false⟩ false))]

def piece18 : Layer := [
  .more ⟨⟨6,2,N⟩,false⟩ true (.more ⟨⟨6,3,S⟩,false⟩ false (.last ⟨⟨6,4,S⟩,false⟩ true)),
  .more ⟨⟨6,3,N⟩,false⟩ true (.last ⟨⟨6,4,S⟩,false⟩ true),
  .more ⟨⟨6,3,N⟩,false⟩ true (.more ⟨⟨6,4,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.more ⟨⟨6,2,S⟩,false⟩ false (.more ⟨⟨6,3,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.last ⟨⟨6,1,S⟩,false⟩ true))))))))]

def piece19 : Layer := [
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

def piece20 : Layer := [
  .more ⟨⟨8,4,N⟩,false⟩ true (.last ⟨⟨8,5,S⟩,false⟩ true),
  .more ⟨⟨8,5,N⟩,false⟩ true (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)))),
  .more ⟨⟨8,4,N⟩,false⟩ true (.more ⟨⟨8,5,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.last ⟨⟨8,1,S⟩,false⟩ true)))),
  .last ⟨⟨8,1,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false]

def piece21 : Layer := [
  .last ⟨⟨9,5,E⟩,false⟩ true,
  .last ⟨⟨9,6,E⟩,false⟩ true,
  .more ⟨⟨9,7,E⟩,false⟩ false (.more ⟨⟨9,2,W⟩,false⟩ true (.last ⟨⟨9,1,W⟩,false⟩ false)),
  .more ⟨⟨9,2,E⟩,false⟩ false (.last ⟨⟨9,1,W⟩,false⟩ false),
  .last ⟨⟨9,2,E⟩,false⟩ true,
  .more ⟨⟨9,5,E⟩,false⟩ false (.last ⟨⟨9,5,W⟩,false⟩ false),
  .more ⟨⟨9,6,E⟩,false⟩ false (.more ⟨⟨9,1,W⟩,false⟩ true (.last ⟨⟨9,0,W⟩,false⟩ false)),
  .more ⟨⟨9,1,E⟩,false⟩ false (.last ⟨⟨9,0,W⟩,false⟩ false),
  .last ⟨⟨9,1,E⟩,false⟩ true]

def piece22 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,4,S⟩,false⟩ false (.last ⟨⟨10,3,S⟩,false⟩ true))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .more ⟨⟨10,5,N⟩,false⟩ true (.last ⟨⟨10,6,S⟩,false⟩ true),
  .more ⟨⟨10,6,N⟩,false⟩ true (.more ⟨⟨10,7,S⟩,false⟩ false (.more ⟨⟨10,3,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true))),
  .last ⟨⟨10,1,N⟩,false⟩ false,
  .last ⟨⟨10,1,N⟩,false⟩ false]

def piece23 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .more ⟨⟨11,9,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false),
  .more ⟨⟨11,5,E⟩,false⟩ false (.more ⟨⟨11,4,W⟩,false⟩ true (.last ⟨⟨11,3,W⟩,false⟩ false)),
  .last ⟨⟨11,6,E⟩,false⟩ true,
  .last ⟨⟨11,7,E⟩,false⟩ true,
  .more ⟨⟨11,8,E⟩,false⟩ false (.more ⟨⟨11,7,W⟩,false⟩ true (.last ⟨⟨11,3,W⟩,false⟩ false)),
  .more ⟨⟨11,4,E⟩,false⟩ false (.more ⟨⟨11,3,W⟩,false⟩ true (.last ⟨⟨11,2,W⟩,false⟩ false))]

def piece24 : Layer := [
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,5,S⟩,false⟩ false (.last ⟨⟨12,5,S⟩,false⟩ true)),
  .last ⟨⟨12,5,N⟩,false⟩ false,
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .more ⟨⟨12,8,N⟩,false⟩ true (.last ⟨⟨12,8,S⟩,false⟩ true),
  .more ⟨⟨12,7,N⟩,false⟩ true (.more ⟨⟨12,4,S⟩,false⟩ false (.last ⟨⟨12,4,S⟩,false⟩ true)),
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .last ⟨⟨12,3,N⟩,false⟩ false]

def piece25 : Layer := [
  .more ⟨⟨13,10,E⟩,false⟩ false (.more ⟨⟨13,9,W⟩,false⟩ true (.more ⟨⟨13,6,W⟩,false⟩ true (.last ⟨⟨13,5,W⟩,false⟩ false))),
  .more ⟨⟨13,6,E⟩,false⟩ false (.last ⟨⟨13,5,W⟩,false⟩ false),
  .more ⟨⟨13,9,E⟩,false⟩ false (.last ⟨⟨13,8,W⟩,false⟩ false),
  .more ⟨⟨13,8,E⟩,false⟩ false (.more ⟨⟨13,7,W⟩,false⟩ true (.more ⟨⟨13,6,W⟩,false⟩ true (.more ⟨⟨13,6,W⟩,false⟩ true (.more ⟨⟨13,5,W⟩,false⟩ true (.last ⟨⟨13,4,W⟩,false⟩ false))))),
  .more ⟨⟨13,5,E⟩,false⟩ false (.last ⟨⟨13,4,W⟩,false⟩ false)]

def piece26 : Layer := [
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

def piece27 : Layer := [
  .more ⟨⟨15,10,E⟩,false⟩ false (.more ⟨⟨15,9,W⟩,false⟩ true (.more ⟨⟨15,8,W⟩,false⟩ true (.last ⟨⟨15,7,W⟩,false⟩ false))),
  .more ⟨⟨15,7,E⟩,false⟩ false (.last ⟨⟨15,6,W⟩,false⟩ false),
  .last ⟨⟨15,7,E⟩,false⟩ true,
  .more ⟨⟨15,7,E⟩,false⟩ false (.last ⟨⟨15,6,W⟩,false⟩ false)]

def piece28 : Layer := [
  .last ⟨⟨16,10,N⟩,false⟩ false,
  .more ⟨⟨16,9,N⟩,false⟩ true (.more ⟨⟨16,9,S⟩,false⟩ false (.last ⟨⟨16,9,S⟩,false⟩ true)),
  .last ⟨⟨16,8,N⟩,false⟩ false,
  .last ⟨⟨16,7,N⟩,false⟩ false,
  .last ⟨⟨16,7,N⟩,false⟩ false]

def piece29 : Layer := [
  .more ⟨⟨17,10,E⟩,false⟩ false (.last ⟨⟨17,9,W⟩,false⟩ false),
  .more ⟨⟨17,10,E⟩,false⟩ false (.last ⟨⟨17,9,W⟩,false⟩ false)]

def piece30 : Layer := [
  .last ⟨⟨18,10,N⟩,false⟩ false,
  .last ⟨⟨18,10,N⟩,false⟩ false]

def short : Bool → List Layer
| false => [piece0, piece1, piece2, piece3, piece4, piece5, piece6, piece7, piece8, piece9, piece10, piece11, piece12, piece13]
| true => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece20, piece21, piece22, piece23, piece24, piece25, piece26, piece27, piece28, piece29, piece30]

def piece31 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,2,S⟩,false⟩ false (.last ⟨⟨6,1,S⟩,false⟩ true)))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .more ⟨⟨6,3,N⟩,false⟩ true (.last ⟨⟨6,4,S⟩,false⟩ true),
  .more ⟨⟨6,4,N⟩,false⟩ true (.more ⟨⟨6,5,S⟩,false⟩ false (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,-1,N⟩,false⟩ false]

def piece32 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.last ⟨⟨7,2,W⟩,false⟩ false),
  .more ⟨⟨7,3,E⟩,false⟩ false (.more ⟨⟨7,2,W⟩,false⟩ true (.last ⟨⟨7,1,W⟩,false⟩ false)),
  .last ⟨⟨7,4,E⟩,false⟩ true,
  .last ⟨⟨7,5,E⟩,false⟩ true,
  .more ⟨⟨7,6,E⟩,false⟩ false (.last ⟨⟨7,6,W⟩,false⟩ false),
  .more ⟨⟨7,7,E⟩,false⟩ false (.last ⟨⟨7,1,W⟩,false⟩ false),
  .more ⟨⟨7,2,E⟩,false⟩ false (.more ⟨⟨7,1,W⟩,false⟩ true (.last ⟨⟨7,0,W⟩,false⟩ false))]

def piece33 : Layer := [
  .more ⟨⟨8,8,N⟩,false⟩ true (.more ⟨⟨8,9,S⟩,false⟩ false (.more ⟨⟨8,10,S⟩,false⟩ false (.more ⟨⟨8,3,S⟩,false⟩ false (.last ⟨⟨8,3,S⟩,false⟩ true)))),
  .last ⟨⟨8,3,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .more ⟨⟨8,6,N⟩,false⟩ true (.last ⟨⟨8,7,S⟩,false⟩ true),
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,8,S⟩,false⟩ false (.more ⟨⟨8,9,S⟩,false⟩ false (.more ⟨⟨8,2,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)))),
  .last ⟨⟨8,2,N⟩,false⟩ false,
  .last ⟨⟨8,1,N⟩,false⟩ false]

def piece34 : Layer := [
  .last ⟨⟨9,9,E⟩,false⟩ true,
  .last ⟨⟨9,10,E⟩,false⟩ true,
  .more ⟨⟨9,11,E⟩,false⟩ false (.more ⟨⟨9,4,W⟩,false⟩ true (.last ⟨⟨9,3,W⟩,false⟩ false)),
  .more ⟨⟨9,4,E⟩,false⟩ false (.last ⟨⟨9,3,W⟩,false⟩ false),
  .last ⟨⟨9,7,E⟩,false⟩ true,
  .last ⟨⟨9,8,E⟩,false⟩ true,
  .more ⟨⟨9,9,E⟩,false⟩ false (.last ⟨⟨9,9,W⟩,false⟩ false),
  .more ⟨⟨9,10,E⟩,false⟩ false (.more ⟨⟨9,3,W⟩,false⟩ true (.last ⟨⟨9,2,W⟩,false⟩ false)),
  .more ⟨⟨9,3,E⟩,false⟩ false (.last ⟨⟨9,2,W⟩,false⟩ false)]

def piece35 : Layer := [
  .more ⟨⟨10,11,N⟩,false⟩ true (.more ⟨⟨10,6,S⟩,false⟩ false (.last ⟨⟨10,5,S⟩,false⟩ true)),
  .last ⟨⟨10,4,N⟩,false⟩ false,
  .last ⟨⟨10,4,N⟩,false⟩ false,
  .more ⟨⟨10,9,N⟩,false⟩ true (.last ⟨⟨10,10,S⟩,false⟩ true),
  .more ⟨⟨10,10,N⟩,false⟩ true (.more ⟨⟨10,5,S⟩,false⟩ false (.last ⟨⟨10,4,S⟩,false⟩ true)),
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false]

def piece36 : Layer := [
  .more ⟨⟨11,12,E⟩,false⟩ false (.more ⟨⟨11,11,W⟩,false⟩ true (.last ⟨⟨11,6,W⟩,false⟩ false)),
  .more ⟨⟨11,7,E⟩,false⟩ false (.more ⟨⟨11,6,W⟩,false⟩ true (.last ⟨⟨11,5,W⟩,false⟩ false)),
  .last ⟨⟨11,10,E⟩,false⟩ true,
  .more ⟨⟨11,11,E⟩,false⟩ false (.more ⟨⟨11,10,W⟩,false⟩ true (.more ⟨⟨11,9,W⟩,false⟩ true (.last ⟨⟨11,5,W⟩,false⟩ false))),
  .more ⟨⟨11,6,E⟩,false⟩ false (.more ⟨⟨11,5,W⟩,false⟩ true (.last ⟨⟨11,4,W⟩,false⟩ false))]

def piece37 : Layer := [
  .last ⟨⟨12,12,N⟩,false⟩ false,
  .more ⟨⟨12,11,N⟩,false⟩ true (.more ⟨⟨12,7,S⟩,false⟩ false (.last ⟨⟨12,7,S⟩,false⟩ true)),
  .last ⟨⟨12,7,N⟩,false⟩ false,
  .last ⟨⟨12,6,N⟩,false⟩ false,
  .last ⟨⟨12,11,N⟩,false⟩ false,
  .more ⟨⟨12,10,N⟩,false⟩ true (.last ⟨⟨12,10,S⟩,false⟩ true),
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,6,S⟩,false⟩ false (.last ⟨⟨12,6,S⟩,false⟩ true)),
  .last ⟨⟨12,6,N⟩,false⟩ false,
  .last ⟨⟨12,5,N⟩,false⟩ false]

def piece38 : Layer := [
  .more ⟨⟨13,12,E⟩,false⟩ false (.more ⟨⟨13,11,W⟩,false⟩ true (.more ⟨⟨13,8,W⟩,false⟩ true (.last ⟨⟨13,7,W⟩,false⟩ false))),
  .more ⟨⟨13,8,E⟩,false⟩ false (.last ⟨⟨13,7,W⟩,false⟩ false),
  .more ⟨⟨13,11,E⟩,false⟩ false (.last ⟨⟨13,10,W⟩,false⟩ false),
  .more ⟨⟨13,10,E⟩,false⟩ false (.more ⟨⟨13,9,W⟩,false⟩ true (.more ⟨⟨13,8,W⟩,false⟩ true (.more ⟨⟨13,8,W⟩,false⟩ true (.more ⟨⟨13,7,W⟩,false⟩ true (.last ⟨⟨13,6,W⟩,false⟩ false))))),
  .more ⟨⟨13,7,E⟩,false⟩ false (.last ⟨⟨13,6,W⟩,false⟩ false)]

def piece39 : Layer := [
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

def piece40 : Layer := [
  .more ⟨⟨15,12,E⟩,false⟩ false (.more ⟨⟨15,11,W⟩,false⟩ true (.more ⟨⟨15,10,W⟩,false⟩ true (.last ⟨⟨15,9,W⟩,false⟩ false))),
  .more ⟨⟨15,9,E⟩,false⟩ false (.last ⟨⟨15,8,W⟩,false⟩ false),
  .last ⟨⟨15,9,E⟩,false⟩ true,
  .more ⟨⟨15,9,E⟩,false⟩ false (.last ⟨⟨15,8,W⟩,false⟩ false)]

def piece41 : Layer := [
  .last ⟨⟨16,12,N⟩,false⟩ false,
  .more ⟨⟨16,11,N⟩,false⟩ true (.more ⟨⟨16,11,S⟩,false⟩ false (.last ⟨⟨16,11,S⟩,false⟩ true)),
  .last ⟨⟨16,10,N⟩,false⟩ false,
  .last ⟨⟨16,9,N⟩,false⟩ false,
  .last ⟨⟨16,9,N⟩,false⟩ false]

def piece42 : Layer := [
  .more ⟨⟨17,12,E⟩,false⟩ false (.last ⟨⟨17,11,W⟩,false⟩ false),
  .more ⟨⟨17,12,E⟩,false⟩ false (.last ⟨⟨17,11,W⟩,false⟩ false)]

def piece43 : Layer := [
  .last ⟨⟨18,12,N⟩,false⟩ false,
  .last ⟨⟨18,12,N⟩,false⟩ false]

def piece44 : Layer := [
  .more ⟨⟨4,2,N⟩,false⟩ true (.last ⟨⟨4,3,S⟩,false⟩ true),
  .more ⟨⟨4,3,N⟩,false⟩ true (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,5,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.more ⟨⟨4,0,S⟩,false⟩ false (.last ⟨⟨4,0,S⟩,false⟩ true)))))),
  .more ⟨⟨4,2,N⟩,false⟩ true (.more ⟨⟨4,3,S⟩,false⟩ false (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.last ⟨⟨4,-1,S⟩,false⟩ true)))),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false]

def piece45 : Layer := [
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

def piece46 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true))))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,1,N⟩,false⟩ false,
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true)))]

def piece47 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.more ⟨⟨7,7,W⟩,false⟩ true (.last ⟨⟨7,-1,W⟩,false⟩ false)),
  .more ⟨⟨7,0,E⟩,false⟩ false (.last ⟨⟨7,-1,W⟩,false⟩ false),
  .last ⟨⟨7,0,E⟩,false⟩ true,
  .more ⟨⟨7,1,E⟩,false⟩ false (.last ⟨⟨7,0,W⟩,false⟩ false),
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .more ⟨⟨7,7,E⟩,false⟩ false (.last ⟨⟨7,-2,W⟩,false⟩ false),
  .last ⟨⟨7,-1,E⟩,false⟩ true]

def piece48 : Layer := [
  .more ⟨⟨8,8,N⟩,false⟩ true (.last ⟨⟨8,8,S⟩,false⟩ true),
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,-1,S⟩,false⟩ false (.more ⟨⟨8,-1,S⟩,false⟩ false (.last ⟨⟨8,0,S⟩,false⟩ true))),
  .last ⟨⟨8,0,N⟩,false⟩ false,
  .last ⟨⟨8,1,N⟩,false⟩ false,
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,-2,S⟩,false⟩ false (.more ⟨⟨8,-2,S⟩,false⟩ false (.last ⟨⟨8,-1,S⟩,false⟩ true)))]

def piece49 : Layer := [
  .more ⟨⟨9,9,E⟩,false⟩ false (.last ⟨⟨9,8,W⟩,false⟩ false),
  .more ⟨⟨9,8,E⟩,false⟩ false (.more ⟨⟨9,0,W⟩,false⟩ true (.last ⟨⟨9,-1,W⟩,false⟩ false)),
  .more ⟨⟨9,0,E⟩,false⟩ false (.last ⟨⟨9,-1,W⟩,false⟩ false),
  .last ⟨⟨9,0,E⟩,false⟩ true,
  .more ⟨⟨9,8,E⟩,false⟩ false (.more ⟨⟨9,7,W⟩,false⟩ true (.more ⟨⟨9,6,W⟩,false⟩ true (.more ⟨⟨9,-1,W⟩,false⟩ true (.last ⟨⟨9,-2,W⟩,false⟩ false)))),
  .more ⟨⟨9,-1,E⟩,false⟩ false (.last ⟨⟨9,-2,W⟩,false⟩ false),
  .last ⟨⟨9,-1,E⟩,false⟩ true]

def piece50 : Layer := [
  .last ⟨⟨10,9,N⟩,false⟩ false,
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,2,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true)),
  .last ⟨⟨10,0,N⟩,false⟩ false,
  .last ⟨⟨10,0,N⟩,false⟩ false,
  .last ⟨⟨10,8,N⟩,false⟩ false,
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,7,S⟩,false⟩ true),
  .more ⟨⟨10,6,N⟩,false⟩ true (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,0,S⟩,false⟩ true)),
  .last ⟨⟨10,-1,N⟩,false⟩ false,
  .last ⟨⟨10,-1,N⟩,false⟩ false]

def piece51 : Layer := [
  .more ⟨⟨11,9,E⟩,false⟩ false (.more ⟨⟨11,8,W⟩,false⟩ true (.more ⟨⟨11,7,W⟩,false⟩ true (.last ⟨⟨11,2,W⟩,false⟩ false))),
  .more ⟨⟨11,3,E⟩,false⟩ false (.more ⟨⟨11,2,W⟩,false⟩ true (.last ⟨⟨11,1,W⟩,false⟩ false)),
  .more ⟨⟨11,8,E⟩,false⟩ false (.last ⟨⟨11,7,W⟩,false⟩ false),
  .more ⟨⟨11,7,E⟩,false⟩ false (.more ⟨⟨11,6,W⟩,false⟩ true (.more ⟨⟨11,5,W⟩,false⟩ true (.last ⟨⟨11,1,W⟩,false⟩ false))),
  .more ⟨⟨11,2,E⟩,false⟩ false (.more ⟨⟨11,1,W⟩,false⟩ true (.last ⟨⟨11,0,W⟩,false⟩ false))]

def piece52 : Layer := [
  .last ⟨⟨12,9,N⟩,false⟩ false,
  .last ⟨⟨12,8,N⟩,false⟩ false,
  .more ⟨⟨12,7,N⟩,false⟩ true (.more ⟨⟨12,3,S⟩,false⟩ false (.last ⟨⟨12,3,S⟩,false⟩ true)),
  .last ⟨⟨12,3,N⟩,false⟩ false,
  .last ⟨⟨12,2,N⟩,false⟩ false,
  .last ⟨⟨12,8,N⟩,false⟩ false,
  .last ⟨⟨12,7,N⟩,false⟩ false,
  .more ⟨⟨12,6,N⟩,false⟩ true (.last ⟨⟨12,6,S⟩,false⟩ true),
  .more ⟨⟨12,5,N⟩,false⟩ true (.more ⟨⟨12,2,S⟩,false⟩ false (.last ⟨⟨12,2,S⟩,false⟩ true)),
  .last ⟨⟨12,2,N⟩,false⟩ false,
  .last ⟨⟨12,1,N⟩,false⟩ false]

def piece53 : Layer := [
  .more ⟨⟨13,8,E⟩,false⟩ false (.more ⟨⟨13,7,W⟩,false⟩ true (.more ⟨⟨13,4,W⟩,false⟩ true (.last ⟨⟨13,3,W⟩,false⟩ false))),
  .more ⟨⟨13,4,E⟩,false⟩ false (.last ⟨⟨13,3,W⟩,false⟩ false),
  .more ⟨⟨13,7,E⟩,false⟩ false (.last ⟨⟨13,6,W⟩,false⟩ false),
  .more ⟨⟨13,6,E⟩,false⟩ false (.more ⟨⟨13,5,W⟩,false⟩ true (.more ⟨⟨13,4,W⟩,false⟩ true (.more ⟨⟨13,4,W⟩,false⟩ true (.more ⟨⟨13,3,W⟩,false⟩ true (.last ⟨⟨13,2,W⟩,false⟩ false))))),
  .more ⟨⟨13,3,E⟩,false⟩ false (.last ⟨⟨13,2,W⟩,false⟩ false)]

def piece54 : Layer := [
  .last ⟨⟨14,8,N⟩,false⟩ false,
  .more ⟨⟨14,7,N⟩,false⟩ true (.last ⟨⟨14,5,S⟩,false⟩ true),
  .last ⟨⟨14,4,N⟩,false⟩ false,
  .last ⟨⟨14,4,N⟩,false⟩ false,
  .last ⟨⟨14,7,N⟩,false⟩ false,
  .last ⟨⟨14,6,N⟩,false⟩ false,
  .last ⟨⟨14,5,N⟩,false⟩ false,
  .more ⟨⟨14,4,N⟩,false⟩ true (.more ⟨⟨14,4,S⟩,false⟩ false (.last ⟨⟨14,5,S⟩,false⟩ true)),
  .more ⟨⟨14,4,N⟩,false⟩ true (.last ⟨⟨14,4,S⟩,false⟩ true),
  .last ⟨⟨14,3,N⟩,false⟩ false,
  .last ⟨⟨14,3,N⟩,false⟩ false]

def piece55 : Layer := [
  .more ⟨⟨15,8,E⟩,false⟩ false (.more ⟨⟨15,7,W⟩,false⟩ true (.more ⟨⟨15,6,W⟩,false⟩ true (.last ⟨⟨15,5,W⟩,false⟩ false))),
  .more ⟨⟨15,5,E⟩,false⟩ false (.last ⟨⟨15,4,W⟩,false⟩ false),
  .last ⟨⟨15,5,E⟩,false⟩ true,
  .more ⟨⟨15,5,E⟩,false⟩ false (.last ⟨⟨15,4,W⟩,false⟩ false)]

def piece56 : Layer := [
  .last ⟨⟨16,8,N⟩,false⟩ false,
  .more ⟨⟨16,7,N⟩,false⟩ true (.more ⟨⟨16,7,S⟩,false⟩ false (.last ⟨⟨16,7,S⟩,false⟩ true)),
  .last ⟨⟨16,6,N⟩,false⟩ false,
  .last ⟨⟨16,5,N⟩,false⟩ false,
  .last ⟨⟨16,5,N⟩,false⟩ false]

def piece57 : Layer := [
  .more ⟨⟨17,8,E⟩,false⟩ false (.last ⟨⟨17,7,W⟩,false⟩ false),
  .more ⟨⟨17,8,E⟩,false⟩ false (.last ⟨⟨17,7,W⟩,false⟩ false)]

def piece58 : Layer := [
  .last ⟨⟨18,8,N⟩,false⟩ false,
  .last ⟨⟨18,8,N⟩,false⟩ false]

def piece59 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,1,N⟩,false⟩ false,
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true)))))]

def piece60 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.more ⟨⟨7,7,W⟩,false⟩ true (.last ⟨⟨7,-1,W⟩,false⟩ false)),
  .last ⟨⟨7,0,E⟩,false⟩ true,
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .more ⟨⟨7,7,E⟩,false⟩ false (.last ⟨⟨7,-2,W⟩,false⟩ false),
  .more ⟨⟨7,-1,E⟩,false⟩ false (.last ⟨⟨7,-2,W⟩,false⟩ false),
  .last ⟨⟨7,-1,E⟩,false⟩ true,
  .more ⟨⟨7,0,E⟩,false⟩ false (.last ⟨⟨7,-1,W⟩,false⟩ false)]

def piece61 : Layer := [
  .more ⟨⟨8,8,N⟩,false⟩ true (.last ⟨⟨8,8,S⟩,false⟩ true),
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,-1,S⟩,false⟩ false (.more ⟨⟨8,-1,S⟩,false⟩ false (.last ⟨⟨8,0,S⟩,false⟩ true))),
  .more ⟨⟨8,7,N⟩,false⟩ true (.more ⟨⟨8,-2,S⟩,false⟩ false (.more ⟨⟨8,-2,S⟩,false⟩ false (.last ⟨⟨8,-1,S⟩,false⟩ true))),
  .last ⟨⟨8,-1,N⟩,false⟩ false,
  .last ⟨⟨8,0,N⟩,false⟩ false]

def piece62 : Layer := [
  .more ⟨⟨4,2,N⟩,false⟩ true (.last ⟨⟨4,3,S⟩,false⟩ true),
  .more ⟨⟨4,3,N⟩,false⟩ true (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,5,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.last ⟨⟨4,0,S⟩,false⟩ true)))),
  .more ⟨⟨4,2,N⟩,false⟩ true (.more ⟨⟨4,3,S⟩,false⟩ false (.more ⟨⟨4,4,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.more ⟨⟨4,-2,S⟩,false⟩ false (.more ⟨⟨4,-1,S⟩,false⟩ false (.last ⟨⟨4,-1,S⟩,false⟩ true)))))),
  .last ⟨⟨4,-1,N⟩,false⟩ false,
  .last ⟨⟨4,0,N⟩,false⟩ false]

def piece63 : Layer := [
  .last ⟨⟨5,3,E⟩,false⟩ true,
  .last ⟨⟨5,4,E⟩,false⟩ true,
  .more ⟨⟨5,5,E⟩,false⟩ false (.last ⟨⟨5,5,W⟩,false⟩ false),
  .more ⟨⟨5,6,E⟩,false⟩ false (.last ⟨⟨5,-1,W⟩,false⟩ false),
  .last ⟨⟨5,0,E⟩,false⟩ true,
  .last ⟨⟨5,3,E⟩,false⟩ true,
  .last ⟨⟨5,4,E⟩,false⟩ true,
  .more ⟨⟨5,5,E⟩,false⟩ false (.last ⟨⟨5,-2,W⟩,false⟩ false),
  .more ⟨⟨5,-1,E⟩,false⟩ false (.last ⟨⟨5,-2,W⟩,false⟩ false),
  .last ⟨⟨5,-1,E⟩,false⟩ true,
  .more ⟨⟨5,0,E⟩,false⟩ false (.last ⟨⟨5,-1,W⟩,false⟩ false)]

def piece64 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true))))),
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true))),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false]

def piece65 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,4,S⟩,false⟩ false (.last ⟨⟨10,3,S⟩,false⟩ true)))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .more ⟨⟨10,5,N⟩,false⟩ true (.last ⟨⟨10,6,S⟩,false⟩ true),
  .more ⟨⟨10,6,N⟩,false⟩ true (.more ⟨⟨10,7,S⟩,false⟩ false (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,3,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true)))),
  .last ⟨⟨10,1,N⟩,false⟩ false,
  .last ⟨⟨10,1,N⟩,false⟩ false]

def piece66 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.last ⟨⟨11,4,W⟩,false⟩ false),
  .more ⟨⟨11,5,E⟩,false⟩ false (.more ⟨⟨11,4,W⟩,false⟩ true (.last ⟨⟨11,3,W⟩,false⟩ false)),
  .last ⟨⟨11,6,E⟩,false⟩ true,
  .last ⟨⟨11,7,E⟩,false⟩ true,
  .more ⟨⟨11,8,E⟩,false⟩ false (.last ⟨⟨11,8,W⟩,false⟩ false),
  .more ⟨⟨11,9,E⟩,false⟩ false (.last ⟨⟨11,3,W⟩,false⟩ false),
  .more ⟨⟨11,4,E⟩,false⟩ false (.more ⟨⟨11,3,W⟩,false⟩ true (.last ⟨⟨11,2,W⟩,false⟩ false))]

def piece67 : Layer := [
  .more ⟨⟨12,10,N⟩,false⟩ true (.more ⟨⟨12,11,S⟩,false⟩ false (.more ⟨⟨12,12,S⟩,false⟩ false (.more ⟨⟨12,5,S⟩,false⟩ false (.last ⟨⟨12,5,S⟩,false⟩ true)))),
  .last ⟨⟨12,5,N⟩,false⟩ false,
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .more ⟨⟨12,8,N⟩,false⟩ true (.last ⟨⟨12,9,S⟩,false⟩ true),
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,10,S⟩,false⟩ false (.more ⟨⟨12,11,S⟩,false⟩ false (.more ⟨⟨12,4,S⟩,false⟩ false (.last ⟨⟨12,4,S⟩,false⟩ true)))),
  .last ⟨⟨12,4,N⟩,false⟩ false,
  .last ⟨⟨12,3,N⟩,false⟩ false]

def piece68 : Layer := [
  .last ⟨⟨13,11,E⟩,false⟩ true,
  .last ⟨⟨13,12,E⟩,false⟩ true,
  .more ⟨⟨13,13,E⟩,false⟩ false (.more ⟨⟨13,6,W⟩,false⟩ true (.last ⟨⟨13,5,W⟩,false⟩ false)),
  .more ⟨⟨13,6,E⟩,false⟩ false (.last ⟨⟨13,5,W⟩,false⟩ false),
  .last ⟨⟨13,9,E⟩,false⟩ true,
  .last ⟨⟨13,10,E⟩,false⟩ true,
  .more ⟨⟨13,11,E⟩,false⟩ false (.last ⟨⟨13,11,W⟩,false⟩ false),
  .more ⟨⟨13,12,E⟩,false⟩ false (.more ⟨⟨13,5,W⟩,false⟩ true (.last ⟨⟨13,4,W⟩,false⟩ false)),
  .more ⟨⟨13,5,E⟩,false⟩ false (.last ⟨⟨13,4,W⟩,false⟩ false)]

def piece69 : Layer := [
  .more ⟨⟨14,13,N⟩,false⟩ true (.more ⟨⟨14,8,S⟩,false⟩ false (.last ⟨⟨14,7,S⟩,false⟩ true)),
  .last ⟨⟨14,6,N⟩,false⟩ false,
  .last ⟨⟨14,6,N⟩,false⟩ false,
  .more ⟨⟨14,11,N⟩,false⟩ true (.last ⟨⟨14,12,S⟩,false⟩ true),
  .more ⟨⟨14,12,N⟩,false⟩ true (.more ⟨⟨14,7,S⟩,false⟩ false (.last ⟨⟨14,6,S⟩,false⟩ true)),
  .last ⟨⟨14,5,N⟩,false⟩ false,
  .last ⟨⟨14,5,N⟩,false⟩ false]

def piece70 : Layer := [
  .more ⟨⟨15,14,E⟩,false⟩ false (.more ⟨⟨15,13,W⟩,false⟩ true (.last ⟨⟨15,8,W⟩,false⟩ false)),
  .more ⟨⟨15,9,E⟩,false⟩ false (.more ⟨⟨15,8,W⟩,false⟩ true (.last ⟨⟨15,7,W⟩,false⟩ false)),
  .last ⟨⟨15,12,E⟩,false⟩ true,
  .more ⟨⟨15,13,E⟩,false⟩ false (.more ⟨⟨15,12,W⟩,false⟩ true (.more ⟨⟨15,11,W⟩,false⟩ true (.last ⟨⟨15,7,W⟩,false⟩ false))),
  .more ⟨⟨15,8,E⟩,false⟩ false (.more ⟨⟨15,7,W⟩,false⟩ true (.last ⟨⟨15,6,W⟩,false⟩ false))]

def piece71 : Layer := [
  .last ⟨⟨16,14,N⟩,false⟩ false,
  .more ⟨⟨16,13,N⟩,false⟩ true (.more ⟨⟨16,9,S⟩,false⟩ false (.last ⟨⟨16,9,S⟩,false⟩ true)),
  .last ⟨⟨16,9,N⟩,false⟩ false,
  .last ⟨⟨16,8,N⟩,false⟩ false,
  .last ⟨⟨16,13,N⟩,false⟩ false,
  .more ⟨⟨16,12,N⟩,false⟩ true (.last ⟨⟨16,12,S⟩,false⟩ true),
  .more ⟨⟨16,11,N⟩,false⟩ true (.more ⟨⟨16,8,S⟩,false⟩ false (.last ⟨⟨16,8,S⟩,false⟩ true)),
  .last ⟨⟨16,8,N⟩,false⟩ false,
  .last ⟨⟨16,7,N⟩,false⟩ false]

def piece72 : Layer := [
  .more ⟨⟨17,14,E⟩,false⟩ false (.more ⟨⟨17,13,W⟩,false⟩ true (.more ⟨⟨17,10,W⟩,false⟩ true (.last ⟨⟨17,9,W⟩,false⟩ false))),
  .more ⟨⟨17,10,E⟩,false⟩ false (.last ⟨⟨17,9,W⟩,false⟩ false),
  .more ⟨⟨17,13,E⟩,false⟩ false (.last ⟨⟨17,12,W⟩,false⟩ false),
  .more ⟨⟨17,12,E⟩,false⟩ false (.more ⟨⟨17,11,W⟩,false⟩ true (.more ⟨⟨17,10,W⟩,false⟩ true (.more ⟨⟨17,10,W⟩,false⟩ true (.more ⟨⟨17,9,W⟩,false⟩ true (.last ⟨⟨17,8,W⟩,false⟩ false))))),
  .more ⟨⟨17,9,E⟩,false⟩ false (.last ⟨⟨17,8,W⟩,false⟩ false)]

def piece73 : Layer := [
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

def piece74 : Layer := [
  .more ⟨⟨19,14,E⟩,false⟩ false (.more ⟨⟨19,13,W⟩,false⟩ true (.more ⟨⟨19,12,W⟩,false⟩ true (.last ⟨⟨19,11,W⟩,false⟩ false))),
  .more ⟨⟨19,11,E⟩,false⟩ false (.last ⟨⟨19,10,W⟩,false⟩ false),
  .last ⟨⟨19,11,E⟩,false⟩ true,
  .more ⟨⟨19,11,E⟩,false⟩ false (.last ⟨⟨19,10,W⟩,false⟩ false)]

def piece75 : Layer := [
  .last ⟨⟨20,14,N⟩,false⟩ false,
  .more ⟨⟨20,13,N⟩,false⟩ true (.more ⟨⟨20,13,S⟩,false⟩ false (.last ⟨⟨20,13,S⟩,false⟩ true)),
  .last ⟨⟨20,12,N⟩,false⟩ false,
  .last ⟨⟨20,11,N⟩,false⟩ false,
  .last ⟨⟨20,11,N⟩,false⟩ false]

def piece76 : Layer := [
  .more ⟨⟨21,14,E⟩,false⟩ false (.last ⟨⟨21,13,W⟩,false⟩ false),
  .more ⟨⟨21,14,E⟩,false⟩ false (.last ⟨⟨21,13,W⟩,false⟩ false)]

def piece77 : Layer := [
  .last ⟨⟨22,14,N⟩,false⟩ false,
  .last ⟨⟨22,14,N⟩,false⟩ false]

def piece78 : Layer := [
  .more ⟨⟨8,4,N⟩,false⟩ true (.last ⟨⟨8,5,S⟩,false⟩ true),
  .more ⟨⟨8,5,N⟩,false⟩ true (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,7,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.more ⟨⟨8,2,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)))))),
  .more ⟨⟨8,4,N⟩,false⟩ true (.more ⟨⟨8,5,S⟩,false⟩ false (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.last ⟨⟨8,1,S⟩,false⟩ true)))),
  .last ⟨⟨8,1,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false]

def piece79 : Layer := [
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

def piece80 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,2,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true))))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true)))]

def piece81 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.more ⟨⟨11,9,W⟩,false⟩ true (.last ⟨⟨11,1,W⟩,false⟩ false)),
  .more ⟨⟨11,2,E⟩,false⟩ false (.last ⟨⟨11,1,W⟩,false⟩ false),
  .last ⟨⟨11,2,E⟩,false⟩ true,
  .more ⟨⟨11,3,E⟩,false⟩ false (.last ⟨⟨11,2,W⟩,false⟩ false),
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .more ⟨⟨11,9,E⟩,false⟩ false (.last ⟨⟨11,0,W⟩,false⟩ false),
  .last ⟨⟨11,1,E⟩,false⟩ true]

def piece82 : Layer := [
  .more ⟨⟨12,10,N⟩,false⟩ true (.last ⟨⟨12,10,S⟩,false⟩ true),
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,1,S⟩,false⟩ false (.more ⟨⟨12,1,S⟩,false⟩ false (.last ⟨⟨12,2,S⟩,false⟩ true))),
  .last ⟨⟨12,2,N⟩,false⟩ false,
  .last ⟨⟨12,3,N⟩,false⟩ false,
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,0,S⟩,false⟩ false (.more ⟨⟨12,0,S⟩,false⟩ false (.last ⟨⟨12,1,S⟩,false⟩ true)))]

def piece83 : Layer := [
  .more ⟨⟨13,11,E⟩,false⟩ false (.last ⟨⟨13,10,W⟩,false⟩ false),
  .more ⟨⟨13,10,E⟩,false⟩ false (.more ⟨⟨13,2,W⟩,false⟩ true (.last ⟨⟨13,1,W⟩,false⟩ false)),
  .more ⟨⟨13,2,E⟩,false⟩ false (.last ⟨⟨13,1,W⟩,false⟩ false),
  .last ⟨⟨13,2,E⟩,false⟩ true,
  .more ⟨⟨13,10,E⟩,false⟩ false (.more ⟨⟨13,9,W⟩,false⟩ true (.more ⟨⟨13,8,W⟩,false⟩ true (.more ⟨⟨13,1,W⟩,false⟩ true (.last ⟨⟨13,0,W⟩,false⟩ false)))),
  .more ⟨⟨13,1,E⟩,false⟩ false (.last ⟨⟨13,0,W⟩,false⟩ false),
  .last ⟨⟨13,1,E⟩,false⟩ true]

def piece84 : Layer := [
  .last ⟨⟨14,11,N⟩,false⟩ false,
  .more ⟨⟨14,10,N⟩,false⟩ true (.more ⟨⟨14,4,S⟩,false⟩ false (.last ⟨⟨14,3,S⟩,false⟩ true)),
  .last ⟨⟨14,2,N⟩,false⟩ false,
  .last ⟨⟨14,2,N⟩,false⟩ false,
  .last ⟨⟨14,10,N⟩,false⟩ false,
  .more ⟨⟨14,9,N⟩,false⟩ true (.last ⟨⟨14,9,S⟩,false⟩ true),
  .more ⟨⟨14,8,N⟩,false⟩ true (.more ⟨⟨14,3,S⟩,false⟩ false (.last ⟨⟨14,2,S⟩,false⟩ true)),
  .last ⟨⟨14,1,N⟩,false⟩ false,
  .last ⟨⟨14,1,N⟩,false⟩ false]

def piece85 : Layer := [
  .more ⟨⟨15,11,E⟩,false⟩ false (.more ⟨⟨15,10,W⟩,false⟩ true (.more ⟨⟨15,9,W⟩,false⟩ true (.last ⟨⟨15,4,W⟩,false⟩ false))),
  .more ⟨⟨15,5,E⟩,false⟩ false (.more ⟨⟨15,4,W⟩,false⟩ true (.last ⟨⟨15,3,W⟩,false⟩ false)),
  .more ⟨⟨15,10,E⟩,false⟩ false (.last ⟨⟨15,9,W⟩,false⟩ false),
  .more ⟨⟨15,9,E⟩,false⟩ false (.more ⟨⟨15,8,W⟩,false⟩ true (.more ⟨⟨15,7,W⟩,false⟩ true (.last ⟨⟨15,3,W⟩,false⟩ false))),
  .more ⟨⟨15,4,E⟩,false⟩ false (.more ⟨⟨15,3,W⟩,false⟩ true (.last ⟨⟨15,2,W⟩,false⟩ false))]

def piece86 : Layer := [
  .last ⟨⟨16,11,N⟩,false⟩ false,
  .last ⟨⟨16,10,N⟩,false⟩ false,
  .more ⟨⟨16,9,N⟩,false⟩ true (.more ⟨⟨16,5,S⟩,false⟩ false (.last ⟨⟨16,5,S⟩,false⟩ true)),
  .last ⟨⟨16,5,N⟩,false⟩ false,
  .last ⟨⟨16,4,N⟩,false⟩ false,
  .last ⟨⟨16,10,N⟩,false⟩ false,
  .last ⟨⟨16,9,N⟩,false⟩ false,
  .more ⟨⟨16,8,N⟩,false⟩ true (.last ⟨⟨16,8,S⟩,false⟩ true),
  .more ⟨⟨16,7,N⟩,false⟩ true (.more ⟨⟨16,4,S⟩,false⟩ false (.last ⟨⟨16,4,S⟩,false⟩ true)),
  .last ⟨⟨16,4,N⟩,false⟩ false,
  .last ⟨⟨16,3,N⟩,false⟩ false]

def piece87 : Layer := [
  .more ⟨⟨17,10,E⟩,false⟩ false (.more ⟨⟨17,9,W⟩,false⟩ true (.more ⟨⟨17,6,W⟩,false⟩ true (.last ⟨⟨17,5,W⟩,false⟩ false))),
  .more ⟨⟨17,6,E⟩,false⟩ false (.last ⟨⟨17,5,W⟩,false⟩ false),
  .more ⟨⟨17,9,E⟩,false⟩ false (.last ⟨⟨17,8,W⟩,false⟩ false),
  .more ⟨⟨17,8,E⟩,false⟩ false (.more ⟨⟨17,7,W⟩,false⟩ true (.more ⟨⟨17,6,W⟩,false⟩ true (.more ⟨⟨17,6,W⟩,false⟩ true (.more ⟨⟨17,5,W⟩,false⟩ true (.last ⟨⟨17,4,W⟩,false⟩ false))))),
  .more ⟨⟨17,5,E⟩,false⟩ false (.last ⟨⟨17,4,W⟩,false⟩ false)]

def piece88 : Layer := [
  .last ⟨⟨18,10,N⟩,false⟩ false,
  .more ⟨⟨18,9,N⟩,false⟩ true (.last ⟨⟨18,7,S⟩,false⟩ true),
  .last ⟨⟨18,6,N⟩,false⟩ false,
  .last ⟨⟨18,6,N⟩,false⟩ false,
  .last ⟨⟨18,9,N⟩,false⟩ false,
  .last ⟨⟨18,8,N⟩,false⟩ false,
  .last ⟨⟨18,7,N⟩,false⟩ false,
  .more ⟨⟨18,6,N⟩,false⟩ true (.more ⟨⟨18,6,S⟩,false⟩ false (.last ⟨⟨18,7,S⟩,false⟩ true)),
  .more ⟨⟨18,6,N⟩,false⟩ true (.last ⟨⟨18,6,S⟩,false⟩ true),
  .last ⟨⟨18,5,N⟩,false⟩ false,
  .last ⟨⟨18,5,N⟩,false⟩ false]

def piece89 : Layer := [
  .more ⟨⟨19,10,E⟩,false⟩ false (.more ⟨⟨19,9,W⟩,false⟩ true (.more ⟨⟨19,8,W⟩,false⟩ true (.last ⟨⟨19,7,W⟩,false⟩ false))),
  .more ⟨⟨19,7,E⟩,false⟩ false (.last ⟨⟨19,6,W⟩,false⟩ false),
  .last ⟨⟨19,7,E⟩,false⟩ true,
  .more ⟨⟨19,7,E⟩,false⟩ false (.last ⟨⟨19,6,W⟩,false⟩ false)]

def piece90 : Layer := [
  .last ⟨⟨20,10,N⟩,false⟩ false,
  .more ⟨⟨20,9,N⟩,false⟩ true (.more ⟨⟨20,9,S⟩,false⟩ false (.last ⟨⟨20,9,S⟩,false⟩ true)),
  .last ⟨⟨20,8,N⟩,false⟩ false,
  .last ⟨⟨20,7,N⟩,false⟩ false,
  .last ⟨⟨20,7,N⟩,false⟩ false]

def piece91 : Layer := [
  .more ⟨⟨21,10,E⟩,false⟩ false (.last ⟨⟨21,9,W⟩,false⟩ false),
  .more ⟨⟨21,10,E⟩,false⟩ false (.last ⟨⟨21,9,W⟩,false⟩ false)]

def piece92 : Layer := [
  .last ⟨⟨22,10,N⟩,false⟩ false,
  .last ⟨⟨22,10,N⟩,false⟩ false]

def piece93 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true)))))]

def piece94 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.more ⟨⟨11,9,W⟩,false⟩ true (.last ⟨⟨11,1,W⟩,false⟩ false)),
  .last ⟨⟨11,2,E⟩,false⟩ true,
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .more ⟨⟨11,9,E⟩,false⟩ false (.last ⟨⟨11,0,W⟩,false⟩ false),
  .more ⟨⟨11,1,E⟩,false⟩ false (.last ⟨⟨11,0,W⟩,false⟩ false),
  .last ⟨⟨11,1,E⟩,false⟩ true,
  .more ⟨⟨11,2,E⟩,false⟩ false (.last ⟨⟨11,1,W⟩,false⟩ false)]

def piece95 : Layer := [
  .more ⟨⟨12,10,N⟩,false⟩ true (.last ⟨⟨12,10,S⟩,false⟩ true),
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,1,S⟩,false⟩ false (.more ⟨⟨12,1,S⟩,false⟩ false (.last ⟨⟨12,2,S⟩,false⟩ true))),
  .more ⟨⟨12,9,N⟩,false⟩ true (.more ⟨⟨12,0,S⟩,false⟩ false (.more ⟨⟨12,0,S⟩,false⟩ false (.last ⟨⟨12,1,S⟩,false⟩ true))),
  .last ⟨⟨12,1,N⟩,false⟩ false,
  .last ⟨⟨12,2,N⟩,false⟩ false]

def piece96 : Layer := [
  .more ⟨⟨8,4,N⟩,false⟩ true (.last ⟨⟨8,5,S⟩,false⟩ true),
  .more ⟨⟨8,5,N⟩,false⟩ true (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,7,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.last ⟨⟨8,2,S⟩,false⟩ true)))),
  .more ⟨⟨8,4,N⟩,false⟩ true (.more ⟨⟨8,5,S⟩,false⟩ false (.more ⟨⟨8,6,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.more ⟨⟨8,0,S⟩,false⟩ false (.more ⟨⟨8,1,S⟩,false⟩ false (.last ⟨⟨8,1,S⟩,false⟩ true)))))),
  .last ⟨⟨8,1,N⟩,false⟩ false,
  .last ⟨⟨8,2,N⟩,false⟩ false]

def piece97 : Layer := [
  .last ⟨⟨9,5,E⟩,false⟩ true,
  .last ⟨⟨9,6,E⟩,false⟩ true,
  .more ⟨⟨9,7,E⟩,false⟩ false (.last ⟨⟨9,7,W⟩,false⟩ false),
  .more ⟨⟨9,8,E⟩,false⟩ false (.last ⟨⟨9,1,W⟩,false⟩ false),
  .last ⟨⟨9,2,E⟩,false⟩ true,
  .last ⟨⟨9,5,E⟩,false⟩ true,
  .last ⟨⟨9,6,E⟩,false⟩ true,
  .more ⟨⟨9,7,E⟩,false⟩ false (.last ⟨⟨9,0,W⟩,false⟩ false),
  .more ⟨⟨9,1,E⟩,false⟩ false (.last ⟨⟨9,0,W⟩,false⟩ false),
  .last ⟨⟨9,1,E⟩,false⟩ true,
  .more ⟨⟨9,2,E⟩,false⟩ false (.last ⟨⟨9,1,W⟩,false⟩ false)]

def piece98 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,2,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true))))),
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true))),
  .last ⟨⟨10,1,N⟩,false⟩ false,
  .last ⟨⟨10,2,N⟩,false⟩ false]

def next : Bool → Fin 4 → List Layer
| false, 0 => [piece0, piece1, piece2, piece3, piece4, piece31, piece32, piece33, piece34, piece35, piece36, piece37, piece38, piece39, piece40, piece41, piece42, piece43]
| false, 1 => [piece0, piece1, piece2, piece44, piece45, piece46, piece47, piece48, piece49, piece50, piece51, piece52, piece53, piece54, piece55, piece56, piece57, piece58]
| false, 2 => [piece0, piece1, piece2, piece44, piece45, piece59, piece60, piece61, piece49, piece50, piece51, piece52, piece53, piece54, piece55, piece56, piece57, piece58]
| false, 3 => [piece0, piece1, piece2, piece62, piece63, piece64, piece47, piece48, piece49, piece50, piece51, piece52, piece53, piece54, piece55, piece56, piece57, piece58]
| true, 0 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece20, piece21, piece65, piece66, piece67, piece68, piece69, piece70, piece71, piece72, piece73, piece74, piece75, piece76, piece77]
| true, 1 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece78, piece79, piece80, piece81, piece82, piece83, piece84, piece85, piece86, piece87, piece88, piece89, piece90, piece91, piece92]
| true, 2 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece78, piece79, piece93, piece94, piece95, piece83, piece84, piece85, piece86, piece87, piece88, piece89, piece90, piece91, piece92]
| true, 3 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece96, piece97, piece98, piece81, piece82, piece83, piece84, piece85, piece86, piece87, piece88, piece89, piece90, piece91, piece92]

def piece99 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,8,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,1,N⟩,false⟩ false,
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true))))]

def piece100 : Layer := [
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.last ⟨⟨7,8,W⟩,false⟩ false),
  .more ⟨⟨7,9,E⟩,false⟩ false (.last ⟨⟨7,-1,W⟩,false⟩ false),
  .more ⟨⟨7,0,E⟩,false⟩ false (.last ⟨⟨7,-1,W⟩,false⟩ false),
  .last ⟨⟨7,0,E⟩,false⟩ true,
  .more ⟨⟨7,1,E⟩,false⟩ false (.last ⟨⟨7,0,W⟩,false⟩ false),
  .last ⟨⟨7,6,E⟩,false⟩ true,
  .last ⟨⟨7,7,E⟩,false⟩ true,
  .more ⟨⟨7,8,E⟩,false⟩ false (.last ⟨⟨7,-2,W⟩,false⟩ false),
  .last ⟨⟨7,-1,E⟩,false⟩ true]

def piece101 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,8,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))),
  .last ⟨⟨6,0,N⟩,false⟩ false,
  .last ⟨⟨6,1,N⟩,false⟩ false,
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true))))))]

def piece102 : Layer := [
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

def piece103 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,8,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.more ⟨⟨6,0,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))))),
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true)))),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false]

def piece104 : Layer := [
  .more ⟨⟨6,5,N⟩,false⟩ true (.last ⟨⟨6,6,S⟩,false⟩ true),
  .more ⟨⟨6,6,N⟩,false⟩ true (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,8,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,0,S⟩,false⟩ true)))),
  .more ⟨⟨6,5,N⟩,false⟩ true (.more ⟨⟨6,6,S⟩,false⟩ false (.more ⟨⟨6,7,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-2,S⟩,false⟩ false (.more ⟨⟨6,-1,S⟩,false⟩ false (.last ⟨⟨6,-1,S⟩,false⟩ true)))))),
  .last ⟨⟨6,-1,N⟩,false⟩ false,
  .last ⟨⟨6,0,N⟩,false⟩ false]

def piece105 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,10,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,2,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true)))))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true))))]

def piece106 : Layer := [
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.last ⟨⟨11,10,W⟩,false⟩ false),
  .more ⟨⟨11,11,E⟩,false⟩ false (.last ⟨⟨11,1,W⟩,false⟩ false),
  .more ⟨⟨11,2,E⟩,false⟩ false (.last ⟨⟨11,1,W⟩,false⟩ false),
  .last ⟨⟨11,2,E⟩,false⟩ true,
  .more ⟨⟨11,3,E⟩,false⟩ false (.last ⟨⟨11,2,W⟩,false⟩ false),
  .last ⟨⟨11,8,E⟩,false⟩ true,
  .last ⟨⟨11,9,E⟩,false⟩ true,
  .more ⟨⟨11,10,E⟩,false⟩ false (.last ⟨⟨11,0,W⟩,false⟩ false),
  .last ⟨⟨11,1,E⟩,false⟩ true]

def piece107 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,10,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true)))),
  .last ⟨⟨10,2,N⟩,false⟩ false,
  .last ⟨⟨10,3,N⟩,false⟩ false,
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true))))))]

def piece108 : Layer := [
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

def piece109 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,10,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.more ⟨⟨10,2,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true)))))),
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true)))),
  .last ⟨⟨10,1,N⟩,false⟩ false,
  .last ⟨⟨10,2,N⟩,false⟩ false]

def piece110 : Layer := [
  .more ⟨⟨10,7,N⟩,false⟩ true (.last ⟨⟨10,8,S⟩,false⟩ true),
  .more ⟨⟨10,8,N⟩,false⟩ true (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,10,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,2,S⟩,false⟩ true)))),
  .more ⟨⟨10,7,N⟩,false⟩ true (.more ⟨⟨10,8,S⟩,false⟩ false (.more ⟨⟨10,9,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,0,S⟩,false⟩ false (.more ⟨⟨10,1,S⟩,false⟩ false (.last ⟨⟨10,1,S⟩,false⟩ true)))))),
  .last ⟨⟨10,1,N⟩,false⟩ false,
  .last ⟨⟨10,2,N⟩,false⟩ false]

def first : Bool → Fin 4 → List Layer
| false, 0 => [piece0, piece1, piece2, piece44, piece45, piece99, piece100]
| false, 1 => [piece0, piece1, piece2, piece44, piece45, piece101, piece102]
| false, 2 => [piece0, piece1, piece2, piece62, piece63, piece103, piece100]
| false, 3 => [piece0, piece1, piece2, piece62, piece63, piece104, piece102]
| true, 0 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece78, piece79, piece105, piece106]
| true, 1 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece78, piece79, piece107, piece108]
| true, 2 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece96, piece97, piece109, piece106]
| true, 3 => [piece0, piece14, piece15, piece16, piece17, piece18, piece19, piece96, piece97, piece110, piece108]

def piece111 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))]

def piece112 : Layer := [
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

def piece113 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))))]

def piece114 : Layer := [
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

def piece115 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def piece116 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,3,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def outward : Fin 2 → Fin 2 → List Layer
| 0, 0 => [piece111, piece112]
| 0, 1 => [piece113, piece114]
| 1, 0 => [piece115, piece112]
| 1, 1 => [piece116, piece114]

def piece117 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))]

def piece118 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.more ⟨⟨1,1,W⟩,true⟩ true (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false))),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,-7,E⟩,false⟩ false (.last ⟨⟨1,-8,W⟩,false⟩ false),
  .more ⟨⟨1,1,E⟩,true⟩ false (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-10,W⟩,false⟩ false)),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def piece119 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))]

def piece120 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def piece121 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))]

def piece122 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.more ⟨⟨1,1,W⟩,true⟩ true (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false))),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,1,E⟩,true⟩ false (.more ⟨⟨1,0,W⟩,true⟩ true (.last ⟨⟨1,-10,W⟩,false⟩ false)),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true,
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false)]

def piece123 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def piece124 : Layer := [
  .last ⟨⟨2,2,N⟩,true⟩ false,
  .more ⟨⟨2,1,N⟩,true⟩ true (.last ⟨⟨2,1,S⟩,true⟩ true),
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,1,N⟩,true⟩ false,
  .more ⟨⟨2,0,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def piece125 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def piece126 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true)),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def middle40 : Fin 2 → Fin 4 → List Layer
| 0, 0 => [piece117, piece118, piece119]
| 0, 1 => [piece117, piece118, piece120]
| 0, 2 => [piece121, piece122, piece123]
| 0, 3 => [piece121, piece122, piece124]
| 1, 0 => [piece125, piece118, piece119]
| 1, 1 => [piece125, piece118, piece120]
| 1, 2 => [piece126, piece122, piece123]
| 1, 3 => [piece126, piece122, piece124]

def piece127 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))))]

def piece128 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.more ⟨⟨1,2,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false)),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .more ⟨⟨1,-9,E⟩,false⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true,
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false)]

def piece129 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)))),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def piece130 : Layer := [
  .more ⟨⟨3,4,E⟩,true⟩ false (.last ⟨⟨3,3,W⟩,true⟩ false),
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .more ⟨⟨3,-9,E⟩,false⟩ false (.last ⟨⟨3,-10,W⟩,false⟩ false),
  .last ⟨⟨3,-9,E⟩,false⟩ true,
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false)]

def piece131 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)))),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def piece132 : Layer := [
  .more ⟨⟨5,3,E⟩,true⟩ false (.last ⟨⟨5,2,W⟩,true⟩ false),
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .more ⟨⟨5,-9,E⟩,false⟩ false (.last ⟨⟨5,-10,W⟩,false⟩ false),
  .last ⟨⟨5,-9,E⟩,false⟩ true,
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false)]

def piece133 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def piece134 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true)))),
  .last ⟨⟨6,-9,N⟩,false⟩ false,
  .last ⟨⟨6,-8,N⟩,false⟩ false]

def piece135 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true)),
  .last ⟨⟨4,-9,N⟩,false⟩ false,
  .last ⟨⟨4,-8,N⟩,false⟩ false]

def piece136 : Layer := [
  .more ⟨⟨5,3,E⟩,true⟩ false (.last ⟨⟨5,2,W⟩,true⟩ false),
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-9,W⟩,false⟩ false))),
  .more ⟨⟨5,-8,E⟩,false⟩ false (.last ⟨⟨5,-9,W⟩,false⟩ false),
  .last ⟨⟨5,-8,E⟩,false⟩ true,
  .more ⟨⟨5,-7,E⟩,false⟩ false (.last ⟨⟨5,-8,W⟩,false⟩ false),
  .more ⟨⟨5,2,E⟩,true⟩ false (.more ⟨⟨5,1,W⟩,true⟩ true (.more ⟨⟨5,0,W⟩,true⟩ true (.last ⟨⟨5,-10,W⟩,false⟩ false))),
  .last ⟨⟨5,-9,E⟩,false⟩ true]

def piece137 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.more ⟨⟨6,-8,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)))),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))]

def piece138 : Layer := [
  .last ⟨⟨6,3,N⟩,true⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .more ⟨⟨6,1,N⟩,true⟩ true (.last ⟨⟨6,1,S⟩,true⟩ true),
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-8,S⟩,false⟩ true)),
  .last ⟨⟨6,-8,N⟩,false⟩ false,
  .last ⟨⟨6,-7,N⟩,false⟩ false,
  .last ⟨⟨6,2,N⟩,true⟩ false,
  .last ⟨⟨6,1,N⟩,true⟩ false,
  .more ⟨⟨6,0,N⟩,true⟩ true (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-10,S⟩,false⟩ false (.more ⟨⟨6,-9,S⟩,false⟩ false (.last ⟨⟨6,-9,S⟩,false⟩ true))))]

def piece139 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true)),
  .last ⟨⟨2,-9,N⟩,false⟩ false,
  .last ⟨⟨2,-8,N⟩,false⟩ false]

def piece140 : Layer := [
  .more ⟨⟨3,4,E⟩,true⟩ false (.last ⟨⟨3,3,W⟩,true⟩ false),
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-9,W⟩,false⟩ false))),
  .more ⟨⟨3,-8,E⟩,false⟩ false (.last ⟨⟨3,-9,W⟩,false⟩ false),
  .last ⟨⟨3,-8,E⟩,false⟩ true,
  .more ⟨⟨3,-7,E⟩,false⟩ false (.last ⟨⟨3,-8,W⟩,false⟩ false),
  .more ⟨⟨3,3,E⟩,true⟩ false (.more ⟨⟨3,2,W⟩,true⟩ true (.more ⟨⟨3,1,W⟩,true⟩ true (.last ⟨⟨3,-10,W⟩,false⟩ false))),
  .last ⟨⟨3,-9,E⟩,false⟩ true]

def piece141 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-10,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))))]

def piece142 : Layer := [
  .last ⟨⟨4,4,N⟩,true⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .more ⟨⟨4,2,N⟩,true⟩ true (.last ⟨⟨4,2,S⟩,true⟩ true),
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-9,S⟩,false⟩ false (.more ⟨⟨4,-8,S⟩,false⟩ false (.last ⟨⟨4,-8,S⟩,false⟩ true)))),
  .last ⟨⟨4,-8,N⟩,false⟩ false,
  .last ⟨⟨4,-7,N⟩,false⟩ false,
  .last ⟨⟨4,3,N⟩,true⟩ false,
  .last ⟨⟨4,2,N⟩,true⟩ false,
  .more ⟨⟨4,1,N⟩,true⟩ true (.more ⟨⟨4,-10,S⟩,false⟩ false (.last ⟨⟨4,-9,S⟩,false⟩ true))]

def piece143 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .last ⟨⟨0,-8,N⟩,false⟩ false,
  .last ⟨⟨0,-7,N⟩,false⟩ false,
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true)))]

def piece144 : Layer := [
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .last ⟨⟨1,2,E⟩,true⟩ true,
  .more ⟨⟨1,3,E⟩,true⟩ false (.more ⟨⟨1,2,W⟩,true⟩ true (.last ⟨⟨1,-9,W⟩,false⟩ false)),
  .more ⟨⟨1,-8,E⟩,false⟩ false (.last ⟨⟨1,-9,W⟩,false⟩ false),
  .last ⟨⟨1,-8,E⟩,false⟩ true,
  .more ⟨⟨1,-7,E⟩,false⟩ false (.last ⟨⟨1,-8,W⟩,false⟩ false),
  .last ⟨⟨1,1,E⟩,true⟩ true,
  .more ⟨⟨1,2,E⟩,true⟩ false (.last ⟨⟨1,-10,W⟩,false⟩ false),
  .last ⟨⟨1,-9,E⟩,false⟩ true]

def piece145 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-10,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))))]

def piece146 : Layer := [
  .more ⟨⟨2,3,N⟩,true⟩ true (.last ⟨⟨2,3,S⟩,true⟩ true),
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-9,S⟩,false⟩ false (.more ⟨⟨2,-8,S⟩,false⟩ false (.last ⟨⟨2,-8,S⟩,false⟩ true)))),
  .last ⟨⟨2,-8,N⟩,false⟩ false,
  .last ⟨⟨2,-7,N⟩,false⟩ false,
  .more ⟨⟨2,2,N⟩,true⟩ true (.more ⟨⟨2,-10,S⟩,false⟩ false (.last ⟨⟨2,-9,S⟩,false⟩ true))]

def piece147 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def piece148 : Layer := [
  .more ⟨⟨0,0,N⟩,true⟩ true (.last ⟨⟨0,1,S⟩,true⟩ true),
  .more ⟨⟨0,1,N⟩,true⟩ true (.more ⟨⟨0,2,S⟩,true⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-9,S⟩,false⟩ false (.more ⟨⟨0,-8,S⟩,false⟩ false (.last ⟨⟨0,-8,S⟩,false⟩ true))))),
  .more ⟨⟨0,0,N⟩,true⟩ true (.more ⟨⟨0,1,S⟩,true⟩ false (.more ⟨⟨0,-10,S⟩,false⟩ false (.last ⟨⟨0,-9,S⟩,false⟩ true))),
  .last ⟨⟨0,-9,N⟩,false⟩ false,
  .last ⟨⟨0,-8,N⟩,false⟩ false]

def middle104 : Fin 2 → Fin 16 → List Layer
| 0, 0 => [piece127, piece128, piece129, piece130, piece131, piece132, piece133]
| 0, 1 => [piece127, piece128, piece129, piece130, piece131, piece132, piece134]
| 0, 2 => [piece127, piece128, piece129, piece130, piece135, piece136, piece137]
| 0, 3 => [piece127, piece128, piece129, piece130, piece135, piece136, piece138]
| 0, 4 => [piece127, piece128, piece139, piece140, piece141, piece132, piece133]
| 0, 5 => [piece127, piece128, piece139, piece140, piece141, piece132, piece134]
| 0, 6 => [piece127, piece128, piece139, piece140, piece142, piece136, piece137]
| 0, 7 => [piece127, piece128, piece139, piece140, piece142, piece136, piece138]
| 0, 8 => [piece143, piece144, piece145, piece130, piece131, piece132, piece133]
| 0, 9 => [piece143, piece144, piece145, piece130, piece131, piece132, piece134]
| 0, 10 => [piece143, piece144, piece145, piece130, piece135, piece136, piece137]
| 0, 11 => [piece143, piece144, piece145, piece130, piece135, piece136, piece138]
| 0, 12 => [piece143, piece144, piece146, piece140, piece141, piece132, piece133]
| 0, 13 => [piece143, piece144, piece146, piece140, piece141, piece132, piece134]
| 0, 14 => [piece143, piece144, piece146, piece140, piece142, piece136, piece137]
| 0, _ => [piece143, piece144, piece146, piece140, piece142, piece136, piece138]
| 1, 0 => [piece147, piece128, piece129, piece130, piece131, piece132, piece133]
| 1, 1 => [piece147, piece128, piece129, piece130, piece131, piece132, piece134]
| 1, 2 => [piece147, piece128, piece129, piece130, piece135, piece136, piece137]
| 1, 3 => [piece147, piece128, piece129, piece130, piece135, piece136, piece138]
| 1, 4 => [piece147, piece128, piece139, piece140, piece141, piece132, piece133]
| 1, 5 => [piece147, piece128, piece139, piece140, piece141, piece132, piece134]
| 1, 6 => [piece147, piece128, piece139, piece140, piece142, piece136, piece137]
| 1, 7 => [piece147, piece128, piece139, piece140, piece142, piece136, piece138]
| 1, 8 => [piece148, piece144, piece145, piece130, piece131, piece132, piece133]
| 1, 9 => [piece148, piece144, piece145, piece130, piece131, piece132, piece134]
| 1, 10 => [piece148, piece144, piece145, piece130, piece135, piece136, piece137]
| 1, 11 => [piece148, piece144, piece145, piece130, piece135, piece136, piece138]
| 1, 12 => [piece148, piece144, piece146, piece140, piece141, piece132, piece133]
| 1, 13 => [piece148, piece144, piece146, piece140, piece141, piece132, piece134]
| 1, 14 => [piece148, piece144, piece146, piece140, piece142, piece136, piece137]
| 1, _ => [piece148, piece144, piece146, piece140, piece142, piece136, piece138]

def piece149 : Layer := [
  .more ⟨⟨0,2,E⟩,true⟩ false (.last ⟨⟨0,1,W⟩,true⟩ false),
  .more ⟨⟨0,1,E⟩,true⟩ false (.more ⟨⟨0,0,W⟩,true⟩ true (.more ⟨⟨0,-1,W⟩,true⟩ true (.last ⟨⟨0,-10,W⟩,false⟩ false))),
  .more ⟨⟨0,-9,E⟩,false⟩ false (.last ⟨⟨0,-10,W⟩,false⟩ false),
  .last ⟨⟨0,-9,E⟩,false⟩ true,
  .more ⟨⟨0,-8,E⟩,false⟩ false (.last ⟨⟨0,-9,W⟩,false⟩ false),
  .more ⟨⟨0,1,E⟩,true⟩ false (.more ⟨⟨0,0,W⟩,true⟩ true (.more ⟨⟨0,-1,W⟩,true⟩ true (.last ⟨⟨0,-11,W⟩,false⟩ false))),
  .last ⟨⟨0,-10,E⟩,false⟩ true]

def piece150 : Layer := [
  .last ⟨⟨1,2,N⟩,true⟩ false,
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .more ⟨⟨1,0,N⟩,true⟩ true (.last ⟨⟨1,0,S⟩,true⟩ true),
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-9,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true)))),
  .last ⟨⟨1,-9,N⟩,false⟩ false,
  .last ⟨⟨1,-8,N⟩,false⟩ false,
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .last ⟨⟨1,0,N⟩,true⟩ false,
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true))]

def piece151 : Layer := [
  .last ⟨⟨1,2,N⟩,true⟩ false,
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .more ⟨⟨1,0,N⟩,true⟩ true (.last ⟨⟨1,0,S⟩,true⟩ true),
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true)),
  .last ⟨⟨1,-9,N⟩,false⟩ false,
  .last ⟨⟨1,-8,N⟩,false⟩ false,
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .last ⟨⟨1,0,N⟩,true⟩ false,
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true))))]

def piece152 : Layer := [
  .more ⟨⟨0,2,E⟩,true⟩ false (.last ⟨⟨0,1,W⟩,true⟩ false),
  .more ⟨⟨0,1,E⟩,true⟩ false (.more ⟨⟨0,0,W⟩,true⟩ true (.more ⟨⟨0,-1,W⟩,true⟩ true (.last ⟨⟨0,-10,W⟩,false⟩ false))),
  .last ⟨⟨0,-9,E⟩,false⟩ true,
  .more ⟨⟨0,1,E⟩,true⟩ false (.more ⟨⟨0,0,W⟩,true⟩ true (.more ⟨⟨0,-1,W⟩,true⟩ true (.last ⟨⟨0,-11,W⟩,false⟩ false))),
  .more ⟨⟨0,-10,E⟩,false⟩ false (.last ⟨⟨0,-11,W⟩,false⟩ false),
  .last ⟨⟨0,-10,E⟩,false⟩ true,
  .more ⟨⟨0,-9,E⟩,false⟩ false (.last ⟨⟨0,-10,W⟩,false⟩ false)]

def piece153 : Layer := [
  .last ⟨⟨1,2,N⟩,true⟩ false,
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .more ⟨⟨1,0,N⟩,true⟩ true (.last ⟨⟨1,0,S⟩,true⟩ true),
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-9,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true)))),
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .last ⟨⟨1,0,N⟩,true⟩ false,
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true)),
  .last ⟨⟨1,-10,N⟩,false⟩ false,
  .last ⟨⟨1,-9,N⟩,false⟩ false]

def piece154 : Layer := [
  .last ⟨⟨1,2,N⟩,true⟩ false,
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .more ⟨⟨1,0,N⟩,true⟩ true (.last ⟨⟨1,0,S⟩,true⟩ true),
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true)),
  .last ⟨⟨1,1,N⟩,true⟩ false,
  .last ⟨⟨1,0,N⟩,true⟩ false,
  .more ⟨⟨1,-1,N⟩,true⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true)))),
  .last ⟨⟨1,-10,N⟩,false⟩ false,
  .last ⟨⟨1,-9,N⟩,false⟩ false]

def inward : Fin 2 → Fin 2 → List Layer
| 0, 0 => [piece149, piece150]
| 0, 1 => [piece149, piece151]
| 1, 0 => [piece152, piece153]
| 1, 1 => [piece152, piece154]

def piece155 : Layer := [
  .more ⟨⟨0,1,E⟩,false⟩ false (.last ⟨⟨0,0,W⟩,false⟩ false),
  .more ⟨⟨0,0,E⟩,false⟩ false (.more ⟨⟨0,-1,W⟩,false⟩ true (.more ⟨⟨0,-2,W⟩,false⟩ true (.last ⟨⟨0,-10,W⟩,false⟩ false))),
  .more ⟨⟨0,-9,E⟩,false⟩ false (.last ⟨⟨0,-10,W⟩,false⟩ false),
  .last ⟨⟨0,-9,E⟩,false⟩ true,
  .more ⟨⟨0,-8,E⟩,false⟩ false (.last ⟨⟨0,-9,W⟩,false⟩ false),
  .more ⟨⟨0,0,E⟩,false⟩ false (.more ⟨⟨0,-1,W⟩,false⟩ true (.more ⟨⟨0,-2,W⟩,false⟩ true (.last ⟨⟨0,-11,W⟩,false⟩ false))),
  .last ⟨⟨0,-10,E⟩,false⟩ true]

def piece156 : Layer := [
  .last ⟨⟨1,1,N⟩,false⟩ false,
  .last ⟨⟨1,0,N⟩,false⟩ false,
  .more ⟨⟨1,-1,N⟩,false⟩ true (.last ⟨⟨1,-1,S⟩,false⟩ true),
  .more ⟨⟨1,-2,N⟩,false⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true))),
  .last ⟨⟨1,-9,N⟩,false⟩ false,
  .last ⟨⟨1,-8,N⟩,false⟩ false,
  .last ⟨⟨1,0,N⟩,false⟩ false,
  .last ⟨⟨1,-1,N⟩,false⟩ false,
  .more ⟨⟨1,-2,N⟩,false⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-11,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true)))]

def piece157 : Layer := [
  .more ⟨⟨2,0,E⟩,false⟩ false (.last ⟨⟨2,-1,W⟩,false⟩ false),
  .more ⟨⟨2,-1,E⟩,false⟩ false (.more ⟨⟨2,-9,W⟩,false⟩ true (.last ⟨⟨2,-10,W⟩,false⟩ false)),
  .more ⟨⟨2,-9,E⟩,false⟩ false (.last ⟨⟨2,-10,W⟩,false⟩ false),
  .last ⟨⟨2,-9,E⟩,false⟩ true,
  .more ⟨⟨2,-1,E⟩,false⟩ false (.more ⟨⟨2,-2,W⟩,false⟩ true (.more ⟨⟨2,-3,W⟩,false⟩ true (.more ⟨⟨2,-10,W⟩,false⟩ true (.last ⟨⟨2,-11,W⟩,false⟩ false)))),
  .more ⟨⟨2,-10,E⟩,false⟩ false (.last ⟨⟨2,-11,W⟩,false⟩ false),
  .last ⟨⟨2,-10,E⟩,false⟩ true]

def piece158 : Layer := [
  .last ⟨⟨3,0,N⟩,false⟩ false,
  .more ⟨⟨3,-1,N⟩,false⟩ true (.more ⟨⟨3,-7,S⟩,false⟩ false (.last ⟨⟨3,-8,S⟩,false⟩ true)),
  .last ⟨⟨3,-9,N⟩,false⟩ false,
  .last ⟨⟨3,-9,N⟩,false⟩ false,
  .last ⟨⟨3,-1,N⟩,false⟩ false,
  .more ⟨⟨3,-2,N⟩,false⟩ true (.last ⟨⟨3,-2,S⟩,false⟩ true),
  .more ⟨⟨3,-3,N⟩,false⟩ true (.more ⟨⟨3,-8,S⟩,false⟩ false (.last ⟨⟨3,-9,S⟩,false⟩ true)),
  .last ⟨⟨3,-10,N⟩,false⟩ false,
  .last ⟨⟨3,-10,N⟩,false⟩ false]

def piece159 : Layer := [
  .more ⟨⟨4,0,E⟩,false⟩ false (.more ⟨⟨4,-1,W⟩,false⟩ true (.more ⟨⟨4,-2,W⟩,false⟩ true (.last ⟨⟨4,-7,W⟩,false⟩ false))),
  .more ⟨⟨4,-6,E⟩,false⟩ false (.more ⟨⟨4,-7,W⟩,false⟩ true (.last ⟨⟨4,-8,W⟩,false⟩ false)),
  .more ⟨⟨4,-1,E⟩,false⟩ false (.last ⟨⟨4,-2,W⟩,false⟩ false),
  .more ⟨⟨4,-2,E⟩,false⟩ false (.more ⟨⟨4,-3,W⟩,false⟩ true (.more ⟨⟨4,-4,W⟩,false⟩ true (.last ⟨⟨4,-8,W⟩,false⟩ false))),
  .more ⟨⟨4,-7,E⟩,false⟩ false (.more ⟨⟨4,-8,W⟩,false⟩ true (.last ⟨⟨4,-9,W⟩,false⟩ false))]

def piece160 : Layer := [
  .last ⟨⟨5,0,N⟩,false⟩ false,
  .last ⟨⟨5,-1,N⟩,false⟩ false,
  .more ⟨⟨5,-2,N⟩,false⟩ true (.more ⟨⟨5,-6,S⟩,false⟩ false (.last ⟨⟨5,-6,S⟩,false⟩ true)),
  .last ⟨⟨5,-6,N⟩,false⟩ false,
  .last ⟨⟨5,-7,N⟩,false⟩ false,
  .last ⟨⟨5,-1,N⟩,false⟩ false,
  .last ⟨⟨5,-2,N⟩,false⟩ false,
  .more ⟨⟨5,-3,N⟩,false⟩ true (.last ⟨⟨5,-3,S⟩,false⟩ true),
  .more ⟨⟨5,-4,N⟩,false⟩ true (.more ⟨⟨5,-7,S⟩,false⟩ false (.last ⟨⟨5,-7,S⟩,false⟩ true)),
  .last ⟨⟨5,-7,N⟩,false⟩ false,
  .last ⟨⟨5,-8,N⟩,false⟩ false]

def piece161 : Layer := [
  .more ⟨⟨6,-1,E⟩,false⟩ false (.more ⟨⟨6,-2,W⟩,false⟩ true (.more ⟨⟨6,-5,W⟩,false⟩ true (.last ⟨⟨6,-6,W⟩,false⟩ false))),
  .more ⟨⟨6,-5,E⟩,false⟩ false (.last ⟨⟨6,-6,W⟩,false⟩ false),
  .more ⟨⟨6,-2,E⟩,false⟩ false (.last ⟨⟨6,-3,W⟩,false⟩ false),
  .more ⟨⟨6,-3,E⟩,false⟩ false (.more ⟨⟨6,-4,W⟩,false⟩ true (.more ⟨⟨6,-5,W⟩,false⟩ true (.more ⟨⟨6,-5,W⟩,false⟩ true (.more ⟨⟨6,-6,W⟩,false⟩ true (.last ⟨⟨6,-7,W⟩,false⟩ false))))),
  .more ⟨⟨6,-6,E⟩,false⟩ false (.last ⟨⟨6,-7,W⟩,false⟩ false)]

def piece162 : Layer := [
  .last ⟨⟨7,-1,N⟩,false⟩ false,
  .more ⟨⟨7,-2,N⟩,false⟩ true (.last ⟨⟨7,-4,S⟩,false⟩ true),
  .last ⟨⟨7,-5,N⟩,false⟩ false,
  .last ⟨⟨7,-5,N⟩,false⟩ false,
  .last ⟨⟨7,-2,N⟩,false⟩ false,
  .last ⟨⟨7,-3,N⟩,false⟩ false,
  .last ⟨⟨7,-4,N⟩,false⟩ false,
  .more ⟨⟨7,-5,N⟩,false⟩ true (.more ⟨⟨7,-5,S⟩,false⟩ false (.last ⟨⟨7,-4,S⟩,false⟩ true)),
  .more ⟨⟨7,-5,N⟩,false⟩ true (.last ⟨⟨7,-5,S⟩,false⟩ true),
  .last ⟨⟨7,-6,N⟩,false⟩ false,
  .last ⟨⟨7,-6,N⟩,false⟩ false]

def piece163 : Layer := [
  .more ⟨⟨8,-1,E⟩,false⟩ false (.more ⟨⟨8,-2,W⟩,false⟩ true (.more ⟨⟨8,-3,W⟩,false⟩ true (.last ⟨⟨8,-4,W⟩,false⟩ false))),
  .more ⟨⟨8,-4,E⟩,false⟩ false (.last ⟨⟨8,-5,W⟩,false⟩ false),
  .last ⟨⟨8,-4,E⟩,false⟩ true,
  .more ⟨⟨8,-4,E⟩,false⟩ false (.last ⟨⟨8,-5,W⟩,false⟩ false)]

def piece164 : Layer := [
  .last ⟨⟨9,-1,N⟩,false⟩ false,
  .more ⟨⟨9,-2,N⟩,false⟩ true (.more ⟨⟨9,-2,S⟩,false⟩ false (.last ⟨⟨9,-2,S⟩,false⟩ true)),
  .last ⟨⟨9,-3,N⟩,false⟩ false,
  .last ⟨⟨9,-4,N⟩,false⟩ false,
  .last ⟨⟨9,-4,N⟩,false⟩ false]

def piece165 : Layer := [
  .more ⟨⟨10,-1,E⟩,false⟩ false (.last ⟨⟨10,-2,W⟩,false⟩ false),
  .more ⟨⟨10,-1,E⟩,false⟩ false (.last ⟨⟨10,-2,W⟩,false⟩ false)]

def piece166 : Layer := [
  .last ⟨⟨11,-1,N⟩,false⟩ false,
  .last ⟨⟨11,-1,N⟩,false⟩ false]

def piece167 : Layer := [
  .more ⟨⟨0,1,E⟩,false⟩ false (.last ⟨⟨0,0,W⟩,false⟩ false),
  .more ⟨⟨0,0,E⟩,false⟩ false (.more ⟨⟨0,-1,W⟩,false⟩ true (.more ⟨⟨0,-2,W⟩,false⟩ true (.last ⟨⟨0,-10,W⟩,false⟩ false))),
  .last ⟨⟨0,-9,E⟩,false⟩ true,
  .more ⟨⟨0,0,E⟩,false⟩ false (.more ⟨⟨0,-1,W⟩,false⟩ true (.more ⟨⟨0,-2,W⟩,false⟩ true (.last ⟨⟨0,-11,W⟩,false⟩ false))),
  .more ⟨⟨0,-10,E⟩,false⟩ false (.last ⟨⟨0,-11,W⟩,false⟩ false),
  .last ⟨⟨0,-10,E⟩,false⟩ true,
  .more ⟨⟨0,-9,E⟩,false⟩ false (.last ⟨⟨0,-10,W⟩,false⟩ false)]

def piece168 : Layer := [
  .last ⟨⟨1,1,N⟩,false⟩ false,
  .last ⟨⟨1,0,N⟩,false⟩ false,
  .more ⟨⟨1,-1,N⟩,false⟩ true (.last ⟨⟨1,-1,S⟩,false⟩ true),
  .more ⟨⟨1,-2,N⟩,false⟩ true (.more ⟨⟨1,-10,S⟩,false⟩ false (.more ⟨⟨1,-10,S⟩,false⟩ false (.last ⟨⟨1,-9,S⟩,false⟩ true))),
  .last ⟨⟨1,0,N⟩,false⟩ false,
  .last ⟨⟨1,-1,N⟩,false⟩ false,
  .more ⟨⟨1,-2,N⟩,false⟩ true (.more ⟨⟨1,-11,S⟩,false⟩ false (.more ⟨⟨1,-11,S⟩,false⟩ false (.last ⟨⟨1,-10,S⟩,false⟩ true))),
  .last ⟨⟨1,-10,N⟩,false⟩ false,
  .last ⟨⟨1,-9,N⟩,false⟩ false]

def top : Fin 2 → List Layer
| 0 => [piece155, piece156, piece157, piece158, piece159, piece160, piece161, piece162, piece163, piece164, piece165, piece166]
| 1 => [piece167, piece168, piece157, piece158, piece159, piece160, piece161, piece162, piece163, piece164, piece165, piece166]

end Diagonal.Choice
