# lean-quantum-dynamics

[![Lean](https://github.com/richardsondx/lean-quantum-dynamics/actions/workflows/lean.yml/badge.svg)](https://github.com/richardsondx/lean-quantum-dynamics/actions/workflows/lean.yml)
[![Lean 4](https://img.shields.io/badge/Lean-v4.36.0-blue)](https://github.com/leanprover/lean4/releases/tag/v4.36.0)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)


Quantum dynamics in Lean, the adiabatic layer only. Physlib holds a start in quantum dynamics: the hydrogen atom. This library does not rebuild that start. It builds the layer Physlib does not hold: the adiabatic theorem class, the bench task lean-adiabatic-theorem. It defines a recorded step class with a finite step count over an arbitrary state type, for adiabatic evolution, and the adiabatic parameter M / (g^2 * T), and it proves the first theorems of that class: the step drift bound by induction, norm preservation for one concrete orthogonal matrix step, and the gap and time-scale algebra of the parameter. It states the adiabatic theorem itself and the spectral projection layer as recorded schema forms with named parameters, labelled as such. Born and Fock gave the first rigorous proof of the quantum adiabatic theorem, for the point-spectrum case, in 1928. The adiabatic hypothesis predates that proof: Ehrenfest stated it in work from 1911 to 1916. Kato gave the modern theorem in 1950. Lean checks every theorem.

## Part of Physics in Lean

This project is part of [Physics in Lean](https://github.com/richardsondx/physics-in-lean). Physics in Lean builds the Lean libraries that physics needs. Lean checks every definition in the program.

## Where it sits

| **UPSTREAM** · [Mathlib](https://github.com/leanprover-community/mathlib4) ↑ |
| --- |
| Mathlib gives the base: manifolds, analysis, and algebra. This project builds on that base. |
| **THIS PROJECT** |
| A Tier 1 pilot. It builds on Mathlib v4.36.0. It proves its theorems in the recorded step class, and it states the adiabatic theorem class as a recorded schema form. |
| **ADJACENT** · [Physlib](https://github.com/leanprover-community/physlib) → · [CSLib](https://github.com/leanprover/cslib) → |
| Physlib is the community physics library in Lean. CSLib is the community computer science library in Lean. This project is separate from both. Physlib holds a start in quantum dynamics: QuantumMechanics/Hydrogen/Basic.lean and QuantumMechanics/Hydrogen/Rydberg.lean exist. Basic.lean introduces the d-dimensional hydrogen atom with 1/r potential and a regularized Hamiltonian, and its own TODO lines state that the point spectrum and the continuous spectrum are not yet proved there. Rydberg.lean defines the Rydberg energy, the Bohr levels, and the Lyman, Balmer, and Paschen series, and derives the Rydberg formula by algebra alone, and its header states that the claim that these values are the point spectrum of the hydrogen Hamiltonian is not proved there. For the adiabatic layer, Physlib holds one adiabatic file only, Thermodynamics/IdealGas/Basic.lean, and that file is ideal gas thermodynamics: it holds the adiabatic relation between two states of an ideal gas, and no quantum adiabatic theorem. This project builds only the adiabatic layer. It does not rebuild the hydrogen start. |

## Status

Pilot done. Tier 1, 2 Dec 2026, independent checker verdict v01.

Audit, 2 Dec 2026: adiabatic 1 file in Physlib, 0 in Mathlib. Kato 0 and 4. Resolvent 3 and 7. Spectral projection 0 and 0. Hydrogen 3 and 0. Rydberg 1 and 0. The one Physlib adiabatic file is Thermodynamics/IdealGas/Basic.lean, ideal gas thermodynamics, not a quantum adiabatic theorem. The 4 Mathlib Kato files are Katona and Kruskal-Katona in combinatorics, not Tosio Kato. The 3 Physlib resolvent files are QuantumMechanics/Operators/SpectralTheory/Basic.lean, Multiplication.lean, and SelfAdjoint.lean: general spectral theory background, with no adiabatic theorem. The 3 Physlib hydrogen files are QuantumMechanics/Hydrogen/Basic.lean, Rydberg.lean, and LaplaceRungeLenzVector.lean.

## What Lean has checked

Seven named theorems, all inside the axiom allowlist. Each one depends on exactly these axioms: propext, Classical.choice, Quot.sound.

- `drift_bound` in [lean/QuantumDynamics.lean](lean/QuantumDynamics.lean): after n steps of the recorded evolution, the distance from the start is at most n * delta, by induction with the triangle inequality.
- `norm_preservation` in [lean/QuantumDynamics.lean](lean/QuantumDynamics.lean): for a real 2 by 2 matrix R with R * R^T = 1 and a vector v, the sum of squares of R *ᵥ v equals the sum of squares of v. This is the concrete matrix form.
- `adiabaticParameter_nonneg` in [lean/QuantumDynamics.lean](lean/QuantumDynamics.lean): the adiabatic parameter is nonnegative, for a nonnegative coupling bound, a positive gap, and a positive total time.
- `adiabaticParameter_le_of_time_le` in [lean/QuantumDynamics.lean](lean/QuantumDynamics.lean): the parameter falls when the total time grows.
- `adiabaticParameter_le_of_gap_le` in [lean/QuantumDynamics.lean](lean/QuantumDynamics.lean): the parameter falls when the gap grows, for positive gaps.
- `leakageBound_eq` in [lean/QuantumDynamics.lean](lean/QuantumDynamics.lean): the recorded leakage bound is the square of the adiabatic parameter, (M / (g^2 * T))^2.
- `adiabaticParameter_le_of_time_ge` in [lean/QuantumDynamics.lean](lean/QuantumDynamics.lean): a target parameter ε is met once T ≥ M / (g^2 * ε), for positive ε.

Two statements sit in the same file, stated and not proved:

- `AdiabaticTheoremStatement`: a recorded schema form of the adiabatic theorem, the bench task lean-adiabatic-theorem class. The parameters are a state type, a distance function, the evolved state, the instantaneous eigenstate, and the recorded numbers M, g, and T. The schema says the distance from the evolved state to the instantaneous eigenstate is at most the adiabatic parameter. The field-level content, namely a gapped Hamiltonian path, its spectral projections, Kato transport, and continuous time evolution, is the GAP step.
- `SpectralProjectionStatement`: a recorded schema form of the spectral projection layer the theorem rests on. The parameter is a map P on a state type. The schema says P is a projection, P (P x) = P x. The field-level content, namely that P is the spectral projection of a gapped Hamiltonian built from the resolvent, is the GAP step.

Lean exits 0, no sorry, no admit.

## What this project covers

- A recorded step class with a finite step count over an arbitrary state type, for adiabatic evolution: states, a distance function, one evolution step, and a per-step move bound, as one record.
- The step drift bound, by induction.
- Norm preservation for one concrete orthogonal matrix step, in the 2 by 2 real form.
- The adiabatic parameter M / (g^2 * T), with its sign, its fall as time grows, and its fall as the gap grows.
- The recorded leakage form, the square of the parameter, and the time a target parameter needs.
- Recorded schema forms, in Lean, of the adiabatic theorem class and the spectral projection layer.

## What this project does not claim

- It does not solve lean-adiabatic-theorem. The adiabatic theorem is stated as a recorded schema form, not proved.
- It does not build a Hamiltonian path, a spectral projection of a Hamiltonian, Kato transport, or continuous time evolution in Lean. GAP.md names those steps.
- It claims nothing about hydrogen and rebuilds nothing of the Physlib hydrogen start.
- It does not claim any open problem as proved.

Those items stay open. See [GAP.md](GAP.md).

## How to build and check it

Baseline: Lean v4.36.0, Mathlib v4.36.0.

```bash
lake build QuantumDynamics
```

Exit 0, no sorry. The check script in the expansion kit compiles lean/QuantumDynamics.lean against the pinned Mathlib and prints the axioms.

Every file must pass with exit 0. Every file must have no sorry. Every file may use only three axioms: propext, Classical.choice, and Quot.sound.

## The rules

- Every item needs Lean exit 0, no sorry, and only three axioms: propext, Classical.choice, and Quot.sound.
- A definition with no theorem is a definition. We label a theorem about algebra as algebra.
- We claim no proof unless Lean checks it. Each gap file lists every hypothesis with no Lean proof. For each one, it names a paper and the result it covers, or marks the layer open in Lean when no Lean proof exists for that layer.
- AI tools draft the Lean code. Lean checks every claim. An independent judge pass checks each claim against the files. A human approves each push.

## Prior work

Physlib holds a start in quantum dynamics, and this project does not rebuild it. QuantumMechanics/Hydrogen/Basic.lean exists: it introduces the d-dimensional hydrogen atom with 1/r potential, a HydrogenAtom structure, and a regularized Hamiltonian, and its TODO lines state that the point spectrum, the bound state eigenvalues, and the continuous spectrum [0, infinity) are not yet proved there. QuantumMechanics/Hydrogen/Rydberg.lean exists: it defines the Rydberg energy and the Bohr levels and derives the Rydberg formula and the Lyman, Balmer, and Paschen series by algebra alone, and its header states that the claim that these values are the point spectrum of the hydrogen Hamiltonian is not proved there. QuantumMechanics/Hydrogen/LaplaceRungeLenzVector.lean exists in the same folder. Physlib holds general resolvent definitions in QuantumMechanics/Operators/SpectralTheory/. For the adiabatic layer itself, Physlib holds one keyword file, zero in substance, and no theorem: the single adiabatic file is ideal gas thermodynamics, Kato holds zero files, and spectral projection holds zero files in both libraries. This project is the first library in this program that builds the recorded adiabatic class and states the adiabatic theorem class. No counterpart was found in Physlib or Mathlib in the audit. The audit is in the expansion run workspace, file evidence/audit-v6.txt.

## Citing the project

To cite this library, use:

```bibtex
@misc{lean-quantum-dynamics,
  author = {Dackam, Richardson and the Physics in Lean community},
  title = {lean-quantum-dynamics: Quantum dynamics in Lean},
  year = {2026},
  publisher = {GitHub},
  journal = {GitHub repository},
  howpublished = {\url{https://github.com/richardsondx/lean-quantum-dynamics}},
}
```

Cite the hub for the program as a whole. Cite this repo for this library only.

## Author

Richardson Dackam, independent researcher, Toronto, Canada.
LinkedIn: https://linkedin.com/in/richardsondx
X: https://x.com/RichardsonDx

## License

MIT. See LICENSE.
