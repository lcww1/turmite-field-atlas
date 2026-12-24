import Third
/- The two bit-mask searches use Lean's native_decide. Keep this dependency
   separate so the reduction and the twelve-trip theorem can be checked
   without trusting the evaluator for these finite searches. -/
namespace Third
theorem checkA : test false false = true := by native_decide
theorem checkB : test false true = true := by native_decide
theorem checkC : test true false = true := by native_decide
theorem checkD : test true true = true := by native_decide
theorem checked (w e : Bool) : test w e = true := by
  cases w <;> cases e
  · exact checkA
  · exact checkB
  · exact checkC
  · exact checkD
#print axioms checked
end Third
