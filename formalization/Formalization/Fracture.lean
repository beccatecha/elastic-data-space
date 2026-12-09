import Formalization.Regimes

namespace ElasticDataSpace

/-- Theorem 5: A fractured spring with a non-zero break threshold holds strictly positive energy. -/
theorem energyTwice_pos_of_fractured (e : SpringEdge)
    (h_frac : ¬ e.isIntact) (hb : e.breakThreshold ≠ 0) :
    0 < e.energyTwice := by
  unfold SpringEdge.isIntact at h_frac
  have h_ge : e.breakThreshold * e.breakThreshold ≤ e.displacement * e.displacement :=
    Int.not_lt.mp h_frac
  have hb_nonneg : 0 ≤ e.breakThreshold * e.breakThreshold :=
    int_sq_nonneg e.breakThreshold
  have hb_ne_zero : e.breakThreshold * e.breakThreshold ≠ 0 := by
    intro h0
    rcases Int.mul_eq_zero.mp h0 with h1 | h2 <;> exact hb (by assumption)
  have hb_pos : 0 < e.breakThreshold * e.breakThreshold := by omega
  have hd_pos : 0 < e.displacement * e.displacement := by omega
  unfold SpringEdge.energyTwice
  exact Int.mul_pos e.hk hd_pos

/-- Helper: Total elastic energy is additive across concatenated edge lists. -/
theorem totalEnergyTwice_append (xs ys : List SpringEdge) :
    totalEnergyTwice (xs ++ ys) = totalEnergyTwice xs + totalEnergyTwice ys := by
  induction xs with
  | nil =>
    simp [totalEnergyTwice]
  | cons x xs ih =>
    simp [totalEnergyTwice, ih]
    omega

/-- Theorem 6: Snapping an over-strained spring anywhere in the lattice strictly reduces stored elastic energy. -/
theorem fracture_strict_energy_drop (left right : List SpringEdge) (e : SpringEdge)
    (h_frac : ¬ e.isIntact) (hb : e.breakThreshold ≠ 0) :
    totalEnergyTwice (left ++ right) < totalEnergyTwice (left ++ e :: right) := by
  rw [totalEnergyTwice_append, totalEnergyTwice_append]
  simp [totalEnergyTwice]
  have h_pos : 0 < e.energyTwice := energyTwice_pos_of_fractured e h_frac hb
  omega

end ElasticDataSpace
