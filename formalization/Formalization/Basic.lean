namespace ElasticDataSpace

/-- A single Hookean spring edge in the elastic lattice (using exact integers). -/
structure SpringEdge where
  k : Int              -- spring stiffness
  L₀ : Int             -- rest length
  L : Int              -- current length
  breakThreshold : Int -- maximum allowed stretch before fracture
  hk : 0 < k           -- physical invariant: stiffness is strictly positive

/-- Signed displacement from rest length: ΔL = L - L₀. -/
def SpringEdge.displacement (e : SpringEdge) : Int :=
  e.L - e.L₀

/-- Twice the Hookean potential energy (2U = k · ΔL²), avoiding integer division truncation. -/
def SpringEdge.energyTwice (e : SpringEdge) : Int :=
  e.k * (e.displacement * e.displacement)

/-- A spring stays intact while its squared stretch is strictly below threshold². -/
def SpringEdge.isIntact (e : SpringEdge) : Prop :=
  e.displacement * e.displacement < e.breakThreshold * e.breakThreshold

/-- Helper: the square of any integer is non-negative. -/
theorem int_sq_nonneg (x : Int) : 0 ≤ x * x := by
  by_cases h : 0 ≤ x
  · exact Int.mul_nonneg h h
  · have hneg : 0 ≤ -x := by omega
    have hsq : (-x) * (-x) = x * x := Int.neg_mul_neg x x
    rw [← hsq]
    exact Int.mul_nonneg hneg hneg

/-- Theorem 1: Stored elastic potential energy is always non-negative (2U ≥ 0). -/
theorem energyTwice_nonneg (e : SpringEdge) : 0 ≤ e.energyTwice := by
  unfold SpringEdge.energyTwice
  have hk := e.hk
  have hk_nonneg : 0 ≤ e.k := by omega
  exact Int.mul_nonneg hk_nonneg (int_sq_nonneg e.displacement)

/-- Theorem 2: Zero elastic energy occurs if and only if the spring is at rest length (L = L₀). -/
theorem energyTwice_eq_zero_iff (e : SpringEdge) :
    e.energyTwice = 0 ↔ e.L = e.L₀ := by
  constructor
  · intro h
    unfold SpringEdge.energyTwice SpringEdge.displacement at h
    rcases Int.mul_eq_zero.mp h with hk0 | hsq0
    · have hk := e.hk
      omega
    · rcases Int.mul_eq_zero.mp hsq0 with hd0 | hd0 <;> omega
  · intro hL
    unfold SpringEdge.energyTwice SpringEdge.displacement
    rw [hL]
    simp

end ElasticDataSpace
