import Lean.Elab.Term
/-!
Input syntax for large base-16 numerals. Used exclusively to construct the
untrusted checkpoints proposed by the Python generator. The kernel checks
the point actually reached by every segment.
-/
open Lean Elab Term
elab "grid! " data:str : term => do
  let s := data.getString
  let mut acc := 0
  let mut chunks := 0
  let mut u := 0
  let mut v := 0
  let mut k := 0
  for c in s.toUTF8 do
    let n := c.toNat
    unless (48≤n && n≤57) || (97≤n && n≤102) do throwError "bad hex symbol"
    v := v*16 + (if n≤57 then n-48 else n-87)
    k := k+1
    if k = 15 then
      u := (u <<< 60) + v
      v := 0
      k := 0
      chunks := chunks+1
      if chunks = 128 then
        acc := (acc <<< 7680) + u
        chunks := 0
        u := 0
  return mkRawNatLit ((((acc <<< (60*chunks))+u) <<< (4*k)) + v)
