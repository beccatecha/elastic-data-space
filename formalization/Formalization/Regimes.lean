import Formalization.Basic

namespace ElasticDataSpace

/-- Computable boolean check for whether a spring is intact. -/
def SpringEdge.intactBool (e : SpringEdge) : Bool :=
  decide (e.displacement * e.displacement < e.breakThreshold * e.breakThreshold)

/-- Total twice-potential-energy across all springs in the lattice. -/
def totalEnergyTwice : List SpringEdge → Int
  | [] => 0
  | e :: es => e.energyTwice + totalEnergyTwice es

/-- Number of fractured (snapped) springs in the lattice. -/
def snappedCount : List SpringEdge → Nat
  | [] => 0
  | e :: es => (if e.intactBool then 0 else 1) + snappedCount es

/-- Regime I: Pure elastic deformation; every spring in the lattice is intact. -/
def IsRegimeI (edges : List SpringEdge) : Prop :=
  ∀ e ∈ edges, e.isIntact

/-- Regime II: Localized tear; at least one spring snapped, below shattering cut threshold. -/
def IsRegimeII (edges : List SpringEdge) (cutThreshold : Nat) : Prop :=
  1 ≤ snappedCount edges ∧ snappedCount edges < cutThreshold

/-- Regime III: Shattering cascade; snapped edges meet or exceed cut threshold. -/
def IsRegimeIII (edges : List SpringEdge) (cutThreshold : Nat) : Prop :=
  cutThreshold ≤ snappedCount edges

/-- Theorem 3: Total lattice elastic energy is always non-negative (by list induction). -/
theorem totalEnergyTwice_nonneg (edges : List SpringEdge) :
    0 ≤ totalEnergyTwice edges := by
  induction edges with
  | nil =>
    simp [totalEnergyTwice]
  | cons e es ih =>
    unfold totalEnergyTwice
    have he : 0 ≤ e.energyTwice := energyTwice_nonneg e
    exact Int.add_nonneg he ih

/-- Theorem 4: A lattice in Regime I has strictly zero snapped springs. -/
theorem regimeI_snappedCount_zero (edges : List SpringEdge) (h : IsRegimeI edges) :
    snappedCount edges = 0 := by
  induction edges with
  | nil =>
    simp [snappedCount]
  | cons e es ih =>
    have he : e.isIntact := h e (by simp)
    have hb : e.intactBool = true := decide_eq_true he
    have hes : IsRegimeI es := fun x hx => h x (by simp [hx])
    simp [snappedCount, hb, ih hes]

end ElasticDataSpace
