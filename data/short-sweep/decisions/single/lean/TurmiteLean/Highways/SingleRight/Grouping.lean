import TurmiteLean.Highways.SingleRight.QuickChunks

/-! Compose a consecutive range of checked blocks. The entry grid may be populated. -/
open Lean Elab Command TurmiteLean.Highways.SingleRight.KernelMachine

private structure Portion where
  m : Nat
  size : Nat
  entry : Expr
  last : Expr
  proof : Expr

private def inspectPart (key : Name) : CoreM Portion := do
  let type := (← getConstInfo key).type
  unless type.isAppOfArity ``Quick.Block 4 do throwError "expected a Block theorem"
  let a := type.getAppArgs
  let some m := a[0]!.rawNatLit? | throwError "expected literal m"
  let some size := a[1]!.rawNatLit? | throwError "expected literal size"
  return ⟨m,size,a[2]!,a[3]!,mkConst key⟩

elab "#quick_group " id:ident stem:ident start:num count:num : command => do
  let off := start.getNat
  let n := count.getNat
  unless n ≥ 2 do throwError "need at least two parts"
  let part (i : Nat) := Name.mkSimple (stem.getId.toString ++ toString i)
  liftCoreM do
    let mut a ← inspectPart (part off)
    for i in [1:n] do
      let b ← inspectPart (part (off+i))
      unless b.m == a.m do throwError "different words"
      let key := if i+1 == n then id.getId else id.getId ++ Name.mkSimple s!"_join{i}"
      let m := mkRawNatLit a.m
      let p := mkAppN (mkConst ``Quick.join) #[m,mkRawNatLit a.size,mkRawNatLit b.size,
        a.entry,a.last,b.last,a.proof,b.proof]
      let goal := mkApp4 (mkConst ``Quick.Block) m (mkRawNatLit (a.size+b.size)) a.entry b.last
      addDecl (.thmDecl { name := key, levelParams := [], type := goal, value := p })
      a := ⟨a.m,a.size+b.size,a.entry,b.last,mkConst key⟩

/-- Keep the large terms local to the source module. These ordinary
definitions stay transparent, so neighbouring grids still have to match. -/
private def nameGrid (key : Name) (value : Expr) : CoreM Expr := do
  addDecl (.defnDecl { name := key, levelParams := [], type := mkConst ``Grid, value := value, hints := .abbrev, safety := .safe })
  return mkConst key

elab "#quick_name " id:ident old:ident : command =>
  liftCoreM do
    let p ← inspectPart old.getId
    let a ← nameGrid (id.getId ++ Name.mkSimple "_entry") p.entry
    let b ← nameGrid (id.getId ++ Name.mkSimple "_end") p.last
    let t := mkApp4 (mkConst ``Quick.Block) (mkRawNatLit p.m) (mkRawNatLit p.size) a b
    addDecl (.thmDecl { name := id.getId, levelParams := [], type := t, value := p.proof })
