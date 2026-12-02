import Mathlib.Data.Real.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Matrix.Mul
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.LinearAlgebra.Matrix.DotProduct
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.GCongr

/-!
# lean-quantum-dynamics, Tier 1 pilot

This library builds only the adiabatic theorem layer of
quantum dynamics. Physlib holds a start in this field:
QuantumMechanics/Hydrogen/Basic.lean and
QuantumMechanics/Hydrogen/Rydberg.lean exist. This file does
not rebuild that start. It builds the layer Physlib does not
hold: the adiabatic theorem class.

The single adiabatic file in Physlib is
Thermodynamics/IdealGas/Basic.lean. That file is ideal gas
thermodynamics. It holds the adiabatic relation between two
states of an ideal gas. It holds no quantum adiabatic theorem.
Kato holds zero files in Physlib in substance. The
four Mathlib Kato hits are Katona and Kruskal-Katona in
combinatorics. Spectral projection holds zero files in both
libraries. The audit is in the expansion run workspace, file
evidence/audit-v6.txt.

Born and Fock gave the first rigorous proof of the quantum
adiabatic theorem, for the point-spectrum case, in 1928.
The adiabatic hypothesis predates that proof: Ehrenfest
stated it in work from 1911 to 1916.
Kato gave the modern adiabatic theorem in 1950. Jansen,
Ruskai, and Seiler gave a modern form of the leakage bound
in 2007. The bench task for this class is
lean-adiabatic-theorem: spectral projections, Kato
transport, the resolvent, and an explicit leakage bound.

## What this file does

The proved layer is a recorded step class with a finite
step count over an arbitrary state type. A step system is
a record: a type of states, a
distance function with the value 0 on equal states and the
triangle inequality as record facts, one evolution step
function, and a per-step move bound. The record form was
picked over theorem hypotheses because it compiles
cleanest and it names the class once. This file proves the
step drift bound by induction, one norm preservation result
for a real 2 by 2 orthogonal matrix step, and the gap and
time-scale algebra of the adiabatic parameter.

The stated layer is the adiabatic theorem itself, the bench
task lean-adiabatic-theorem class, as a recorded schema
form with named parameters. It is labelled as such here, in
the README, and in GAP.md. The spectral projection layer
the theorem rests on is stated the same way. Kato transport
as a construction is a GAP item.

This file does not prove the adiabatic theorem. It does not
build a Hamiltonian path, a spectral projection, or
continuous time evolution. It claims nothing about
hydrogen.
-/

namespace QuantumDynamics

open Matrix Finset

/-- The recorded adiabatic small parameter: M / (g^2 * T).
M is the recorded coupling bound, g is the recorded
spectral gap, and T is the recorded total time. A small
value is the adiabatic regime in this recorded form. -/
noncomputable def adiabaticParameter (M g T : ℝ) : ℝ :=
  M / (g ^ 2 * T)

/-- The recorded leakage bound form: the square of the
adiabatic parameter. This recorded form keeps one scalar
parameter and one term of the shape in Jansen, Ruskai, and
Seiler (2007). The full Jansen, Ruskai, and Seiler bound
has boundary terms and integral terms in path norms of the
Hamiltonian and its derivatives, and higher powers of the
gap. Those terms are folded into the single scalar `M`
here. The recorded form is a schematic form in that shape,
not the full bound. -/
noncomputable def leakageBound (M g T : ℝ) : ℝ :=
  (adiabaticParameter M g T) ^ 2

/-- One recorded step system for adiabatic evolution: a
distance function `d` on a state type, one evolution step
`step`, and a per-step move bound `delta`. The record facts
are the value of `d` on equal states, the triangle
inequality, and the move bound for one step. -/
structure StepSystem (State : Type) where
  /-- The recorded distance on states. -/
  d : State → State → ℝ
  /-- One recorded evolution step. -/
  step : State → State
  /-- The recorded per-step move bound. -/
  delta : ℝ
  delta_nonneg : 0 ≤ delta
  d_self : ∀ x : State, d x x = 0
  d_triangle : ∀ x y z : State, d x z ≤ d x y + d y z
  step_move : ∀ x : State, d x (step x) ≤ delta

/-- The recorded evolution after `n` steps of a step
system, starting from `x`. -/
def StepSystem.evolve {State : Type} (S : StepSystem State) :
    ℕ → State → State
  | 0, x => x
  | (n + 1), x => S.step (S.evolve n x)

/-- A recorded schema form in the shape of the modern
quantitative adiabatic bound family, the bench task
lean-adiabatic-theorem class, over named parameters. The
parameters are a state type, a distance function, two
states `evolved` and `instantaneous`, and the recorded
numbers `M`, `g`, and `T`. The two states are independent
parameters. The Prop records no link between them, no
evolution, and no link to the total time `T` beyond the
bound. The schema says the distance from `evolved` to
`instantaneous` is at most the adiabatic parameter. This
schema is not the statement of the Born and Fock theorem,
of the Kato theorem, or of the Jansen, Ruskai, and Seiler
bound. The field-level theorems of Born and Fock (1928)
and Kato (1950) are the G1 and G2 gaps in GAP.md. The full
Jansen, Ruskai, and Seiler (2007) bound is the G3 gap. The
field-level content, namely a gapped Hamiltonian path, its
spectral projections, Kato transport, and continuous time
evolution, is not in the parameters. That content is the
GAP step. This file does not prove this statement. -/
def AdiabaticTheoremStatement (State : Type)
    (dist : State → State → ℝ) (evolved : State)
    (instantaneous : State) (M g T : ℝ) : Prop :=
  dist evolved instantaneous ≤ adiabaticParameter M g T

/-- A recorded schema form of the spectral projection layer
the adiabatic theorem rests on, over named parameters. The
parameter is a map `P` on a state type. The schema says `P`
is a projection: `P (P x) = P x` for each state `x`. The
field-level content, namely that `P` is the spectral
projection of a gapped Hamiltonian onto an eigenspace,
built from the resolvent, is not in the parameter. That
content is the GAP step. This file does not prove this
statement as a fact about any Hamiltonian. It states the
projection shape only. -/
def SpectralProjectionStatement (State : Type)
    (P : State → State) : Prop :=
  ∀ x : State, P (P x) = P x

/-- Step drift bound, by induction: after `n` steps of the
recorded evolution, the distance from the start is at most
`n * delta`. Each step moves at most `delta`, and the
triangle inequality adds the moves. -/
theorem drift_bound {State : Type} (S : StepSystem State)
    (x : State) : ∀ n : ℕ,
    S.d x (S.evolve n x) ≤ (n : ℝ) * S.delta := by
  intro n
  induction n with
  | zero =>
    simp [StepSystem.evolve, S.d_self x]
  | succ n ih =>
    have h1 : S.d x (S.evolve (n + 1) x)
        ≤ S.d x (S.evolve n x)
          + S.d (S.evolve n x) (S.evolve (n + 1) x) :=
      S.d_triangle x (S.evolve n x) (S.evolve (n + 1) x)
    have h2 : S.d (S.evolve n x) (S.evolve (n + 1) x)
        ≤ S.delta := by
      have hev : S.evolve (n + 1) x = S.step (S.evolve n x) :=
        rfl
      rw [hev]
      exact S.step_move (S.evolve n x)
    have h3 : ((n + 1 : ℕ) : ℝ) * S.delta
        = (n : ℝ) * S.delta + S.delta := by
      push_cast
      ring
    rw [h3]
    linarith

/-- Norm preservation for one step, in concrete form: for a
real 2 by 2 matrix `R` with `R * R^T = 1`, and an amplitude
vector `v`, the sum of squares of `R *ᵥ v` equals the sum
of squares of `v`. The transpose is the transpose over the
reals, on `Fin 2`. -/
theorem norm_preservation (R : Matrix (Fin 2) (Fin 2) ℝ)
    (hR : R * Rᵀ = 1) (v : Fin 2 → ℝ) :
    ∑ i, (R *ᵥ v) i ^ 2 = ∑ i, v i ^ 2 := by
  have hT : Rᵀ * R = 1 :=
    (Matrix.mul_eq_one_comm_of_card_eq (Fin 2) (Fin 2) ℝ rfl).mp hR
  have key : Rᵀ *ᵥ (R *ᵥ v) = v := by
    rw [mulVec_mulVec, hT, one_mulVec]
  have hsum : ∀ w : Fin 2 → ℝ,
      ∑ i, w i ^ 2 = w ⬝ᵥ w := by
    intro w
    simp [dotProduct, pow_two]
  rw [hsum, hsum]
  have hstep : (R *ᵥ v) ⬝ᵥ (R *ᵥ v)
      = v ⬝ᵥ (Rᵀ *ᵥ (R *ᵥ v)) :=
    (Matrix.dotProduct_transpose_mulVec R v (R *ᵥ v)).symm
  rw [hstep, key]

/-- The adiabatic parameter is nonnegative, for a
nonnegative coupling bound, a positive gap, and a positive
total time. -/
theorem adiabaticParameter_nonneg (M g T : ℝ) (hM : 0 ≤ M)
    (hg : 0 < g) (hT : 0 < T) :
    0 ≤ adiabaticParameter M g T := by
  unfold adiabaticParameter
  positivity

/-- The adiabatic parameter falls when the total time
grows: for `T ≤ T'`, the parameter at `T'` is at most the
parameter at `T`. -/
theorem adiabaticParameter_le_of_time_le (M g T T' : ℝ)
    (hM : 0 ≤ M) (hg : 0 < g) (hT : 0 < T) (hTT : T ≤ T') :
    adiabaticParameter M g T' ≤ adiabaticParameter M g T := by
  unfold adiabaticParameter
  have h1 : (0 : ℝ) < g ^ 2 * T := by positivity
  have h2 : g ^ 2 * T ≤ g ^ 2 * T' := by
    apply mul_le_mul_of_nonneg_left hTT
    positivity
  exact div_le_div_of_nonneg_left hM h1 h2

/-- The adiabatic parameter falls when the gap grows: for
positive gaps with `g ≤ g'`, the parameter at `g'` is at
most the parameter at `g`. -/
theorem adiabaticParameter_le_of_gap_le (M g g' T : ℝ)
    (hM : 0 ≤ M) (hg : 0 < g) (hg' : g ≤ g') (hT : 0 < T) :
    adiabaticParameter M g' T ≤ adiabaticParameter M g T := by
  unfold adiabaticParameter
  have h1 : (0 : ℝ) < g ^ 2 * T := by positivity
  have h2 : g ^ 2 * T ≤ g' ^ 2 * T := by
    apply mul_le_mul_of_nonneg_right _ (le_of_lt hT)
    apply pow_le_pow_left₀ (le_of_lt hg) hg'
  exact div_le_div_of_nonneg_left hM h1 h2

/-- The recorded leakage form: the leakage bound is the
square of the adiabatic parameter, that is, the square of
`M / (g^2 * T)`. -/
theorem leakageBound_eq (M g T : ℝ) :
    leakageBound M g T = (M / (g ^ 2 * T)) ^ 2 := rfl

/-- Target form of the time-scale algebra: once the total
time meets `T ≥ M / (g^2 * ε)`, the adiabatic parameter is
at most the target `ε`. Here `ε` is positive. -/
theorem adiabaticParameter_le_of_time_ge (M g T ε : ℝ)
    (hM : 0 ≤ M) (hg : 0 < g) (hε : 0 < ε)
    (hT : M / (g ^ 2 * ε) ≤ T) :
    adiabaticParameter M g T ≤ ε := by
  by_cases hM0 : M = 0
  · unfold adiabaticParameter
    rw [hM0]
    simp [le_of_lt hε]
  · have hMpos : 0 < M := lt_of_le_of_ne hM (Ne.symm hM0)
    have hTpos : (0 : ℝ) < T := by
      have h1 : (0 : ℝ) < M / (g ^ 2 * ε) := by positivity
      linarith
    unfold adiabaticParameter
    rw [div_le_iff₀ (by positivity : (0 : ℝ) < g ^ 2 * T)]
    have h3 : M / (g ^ 2 * ε) ≤ T := hT
    rw [div_le_iff₀ (by positivity : (0 : ℝ) < g ^ 2 * ε)]
      at h3
    have h4 : M ≤ T * (g ^ 2 * ε) := h3
    have h5 : ε * (g ^ 2 * T) = T * (g ^ 2 * ε) := by ring
    linarith [h4, h5]

end QuantumDynamics

#print axioms QuantumDynamics.drift_bound
#print axioms QuantumDynamics.norm_preservation
#print axioms QuantumDynamics.adiabaticParameter_nonneg
#print axioms QuantumDynamics.adiabaticParameter_le_of_time_le
#print axioms QuantumDynamics.adiabaticParameter_le_of_gap_le
#print axioms QuantumDynamics.leakageBound_eq
#print axioms QuantumDynamics.adiabaticParameter_le_of_time_ge
