# Elastic Data Space — Lean 4 Formalization

Machine-verified structural and energetic invariants for the spring-lattice fracture model (built with Lean `v4.36.0` and standard library `Std`—zero multi-gigabyte external dependencies required).

## Verified Modules & Theorems

| Stage | Module | Verified Theorems |
| :--- | :--- | :--- |
| **1. Single Spring** | `Formalization/Basic.lean` | `int_sq_nonneg`, `energyTwice_nonneg` ($2U \ge 0$), `energyTwice_eq_zero_iff` ($2U = 0 \iff L = L_0$) |
| **2. Lattice & Regimes** | `Formalization/Regimes.lean` | `totalEnergyTwice_nonneg`, `regimeI_snappedCount_zero` (Regime I $\implies$ 0 snapped edges) |
| **3. Fracture Dynamics** | `Formalization/Fracture.lean` | `energyTwice_pos_of_fractured`, `totalEnergyTwice_append`, `fracture_strict_energy_drop` ($U_{\text{after}} < U_{\text{before}}$) |
| **4. Auto-Healing Bound** | `Formalization/AutoHealing.lean` | `autoHealing_necessary_bound` ($\Delta f \le \sum (\tau_{\max} - f_i)$), `cascade_inevitable_of_overload` (exact Regime II $\to$ III cascade boundary) |

## Quick Build & Run

```bash
cd formalization
lake build
.lake/build/bin/formalization
```
