import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

noncomputable section
namespace TiltGap

def axial (n k x p q : ℝ) :=
  -(1-x^2)*q+((n-1)*x-k*(1-x^2))*p

theorem derivative (n k x p q r : ℝ) :
    2*x*q-(1-x^2)*r+(n-1+2*k*x)*p+((n-1)*x-k*(1-x^2))*q =
    axial (n+2) k x q r+(n-1+2*k*x)*p := by
  unfold axial
  ring

theorem transverse (n k x f p q : ℝ) :
    axial n k x p q + 2*x*p + (n-1+k*x)*f =
    axial (n+2) k x p q + (n-1+k*x)*f := by
  unfold axial
  ring

theorem conjugate (n k x c f p q : ℝ) :
    axial (n+2) k x (p-k*f/2) (q-k*p+k^2*f/4) + c*k*x*f =
      axial (n+2) 0 x p q +
      (k^2*(1-x^2)/4-((n+1)/2-c)*k*x)*f := by
  unfold axial
  ring

-- The two field coefficients are a=(n-1)/2 and b=(n-3)/2.
theorem compare {E : ℝ → ℝ} {a b : ℝ}
    (even : E (-a) = E a) (lt : -a < b) (gt : b < a)
    (strict : (a-b)*E (-a)+(b+a)*E a < (2*a)*E b) :
    E a < E b := by
  rw [even] at strict
  apply lt_of_mul_lt_mul_left _ (show 0 ≤ 2*a by linarith)
  linarith

theorem flux {left right p g : ℝ}
    (hp : 0 < p) (e : p*g = left) (zero : left+right=0)
    (single : left < 0 ∨ 0 < right) : g < 0 := by
  by_contra! h
  have hn := mul_nonneg hp.le h
  rcases single with a|a <;> linarith

theorem increasing {n k A B J D : ℝ} (hn : 2 ≤ n) (hk : 0 < k)
    (ha : 0 < A) (hj : J ≤ 0) (ibp : (n+1)*B = k*A + 2*J)
    (hf : D = k*A/2 - (n-1)*B/2) :
    0 < k*A/(n+1) ∧ k*A/(n+1) ≤ D := by
  have h : 0 < n+1 := by linarith
  constructor
  · exact div_pos (mul_pos hk ha) h
  · rw [div_le_iff₀ h, hf]
    have h' := congrArg (fun y : ℝ => (n-1)*y) ibp
    linarith only [h', mul_nonpos_of_nonneg_of_nonpos (show 0 ≤ n-1 by linarith) hj]

theorem test (n k x : ℝ) (hx : -1 < x) :
    (1+x)*axial (n+2) k x (-(1/(1+x)^2)) (2/(1+x)^3) + n-1+k*x =
    k+(n-3)/2+(n-3)*(1-x)/(2*(1+x)) := by
  have e : 0 < 1+x := by linarith
  unfold axial
  field_simp
  ring

#print axioms derivative
#print axioms transverse
#print axioms conjugate
#print axioms compare
#print axioms flux
#print axioms increasing
#print axioms test
end TiltGap
