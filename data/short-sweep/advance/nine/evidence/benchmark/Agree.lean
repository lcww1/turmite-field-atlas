import Direct32
import Named32
import Tree32
open Lean Elab Command
run_cmd do
  liftCoreM do
    let eq := (← getConstInfo (Name.mkSimple "proofDirect32")).type
    unless eq.getAppArgs[1]!.rawNatLit? == some 31457280 do throwError "wrong length"
    for mode in ["Named32","Tree32"] do
      let th := mkConst (Name.mkSimple ("proof" ++ mode))
      addDecl (.thmDecl { name := Name.mkSimple ("agree" ++ mode), levelParams := [], type := eq, value := th })
#print axioms agreeNamed32
#print axioms agreeTree32
