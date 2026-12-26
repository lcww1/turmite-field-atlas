/- Conditional on the old cyclic orders and the indicated swaps. Each short
   edge has length one. The remaining nodes represent endpoints of positive
   length arcs in a second circuit. We keep all lengths on swapped edges. -/
namespace Exchange40
def walk (f : Nat → Nat) : Nat → Nat → List Nat
  | 0, _ => []
  | k+1, v => v :: walk f k (f v)
def cost (length : Nat → Nat) (order : List Nat) :=
  (order.map length).sum

-- 12, 13, 14 and 15 denote the opposite poses Q3, Q5, Q6 and Q8.
-- Q8 to Q6 has length x, Q6 to Q5 y, Q5 to Q3 z, Q3 to Q8 w.
def next (v : Nat) : Nat :=
  (#[1,2,3,4,5,6,7,8,9,10,11,0,15,12,13,14] : Array Nat)[v]?.getD 16
def swap (v : Nat) : Nat :=
  (#[4,1,2,12,0,13,14,11,15,9,10,7,3,5,6,8] : Array Nat)[v]?.getD 16
def len (x y z w : Nat) : Nat → Nat
  | 15 => x
  | 14 => y
  | 13 => z
  | 12 => w
  | _ => 1
def post := next ∘ swap

theorem orders :
    walk post 15 0 = [0,5,12,4,1,2,3,15,9,10,11,8,14,7,0] ∧
    walk post 3 6 = [6,13,6] ∧
    walk next 5 15 = [15,14,13,12,15] := by decide +kernel

theorem transfer (x y z w : Nat) :
    cost (len x y z w ∘ swap) (walk post 14 0) = x+z+w+11 ∧
    cost (len x y z w ∘ swap) (walk post 2 6) = y+1 ∧
    cost (len x y z w) (walk next 4 15) = x+y+z+w := by
  have h : walk post 14 0 = [0,5,12,4,1,2,3,15,9,10,11,8,14,7] := by decide +kernel
  have k : walk post 2 6 = [6,13] := by decide +kernel
  have j : walk next 4 15 = [15,14,13,12] := by decide +kernel
  rw [h,k,j]
  change 1+(z+(1+(1+(1+(1+(w+(1+(1+(1+(1+(x+(1+(1+(0)))))))))))))) = _ ∧
         y+(1+0) = _ ∧ x+(y+(z+(w+0))) = _
  omega

theorem exact (x y z w : Nat) :
    (cost (len x y z w ∘ swap) (walk post 14 0) =
      cost (len x y z w) (walk next 4 15)) ↔ y = 11 := by
  obtain ⟨h,_,k⟩ := transfer x y z w
  rw [h,k]
  omega

-- Four-move version. Vertices 4 and 5 are the opposite poses Q1 and Q2.
def smallNext (v : Nat) : Nat :=
  (#[1,2,3,0,5,4] : Array Nat)[v]?.getD 6
def smallSwap (v : Nat) : Nat :=
  (#[0,4,5,3,1,2] : Array Nat)[v]?.getD 6
def smallLen (x y : Nat) : Nat → Nat
  | 4 => x
  | 5 => y
  | _ => 1
def smallPost := smallNext ∘ smallSwap
theorem smallOrders :
    walk smallPost 5 0 = [0,1,5,3,0] ∧ walk smallPost 3 2 = [2,4,2] := by decide +kernel
theorem smallExact (x y : Nat) :
    (cost (smallLen x y ∘ smallSwap) (walk smallPost 4 0) =
     cost (smallLen x y) (walk smallNext 2 4)) ↔ y = 3 := by
  have h : walk smallPost 4 0 = [0,1,5,3] := by decide +kernel
  have k : walk smallNext 2 4 = [4,5] := by decide +kernel
  rw [h,k]
  change (1+(x+(1+(1+0))) = x+(y+0)) ↔ _
  omega
end Exchange40
