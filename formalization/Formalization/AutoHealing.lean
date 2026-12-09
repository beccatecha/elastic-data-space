import Formalization.Fracture

namespace ElasticDataSpace

/-- A surviving neighboring link capable of absorbing redistributed load. -/
structure NeighborBridge where
  load : Int          -- current tension / traffic load
  maxCapacity : Int   -- fracture threshold (τ_max)
  h_safe : load ≤ maxCapacity

/-- Remaining slack capacity before this bridge reaches its fracture limit. -/
def NeighborBridge.headroom (b : NeighborBridge) : Int :=
  b.maxCapacity - b.load

/-- Lemma: Every intact neighbor bridge has non-negative headroom. -/
theorem headroom_nonneg (b : NeighborBridge) : 0 ≤ b.headroom := by
  unfold NeighborBridge.headroom
  have h := b.h_safe
  omega

/-- Total spare capacity across a neighborhood of surviving bridges. -/
def totalHeadroom : List NeighborBridge → Int
  | [] => 0
  | b :: bs => b.headroom + totalHeadroom bs

/-- Lemma: Total neighborhood headroom is always non-negative. -/
theorem totalHeadroom_nonneg (bridges : List NeighborBridge) :
    0 ≤ totalHeadroom bridges := by
  induction bridges with
  | nil =>
    simp [totalHeadroom]
  | cons b bs ih =>
    simp only [totalHeadroom]
    have hb := headroom_nonneg b
    omega

/-- Sum of redistributed load increments assigned to neighbor bridges. -/
def sumInt : List Int → Int
  | [] => 0
  | d :: ds => d + sumInt ds

/-- A load redistribution is safe iff each bridge receives ≥ 0 extra load and stays ≤ maxCapacity. -/
def IsValidAllocation : List NeighborBridge → List Int → Prop
  | [], [] => True
  | b :: bs, d :: ds => 0 ≤ d ∧ b.load + d ≤ b.maxCapacity ∧ IsValidAllocation bs ds
  | _, _ => False

/-- Theorem 7 (Inverse of Fracture): Safe auto-healing is possible only if shed load ≤ total headroom. -/
theorem autoHealing_necessary_bound
    (bridges : List NeighborBridge) (alloc : List Int) (shedLoad : Int)
    (h_valid : IsValidAllocation bridges alloc)
    (h_sum : sumInt alloc = shedLoad) :
    shedLoad ≤ totalHeadroom bridges := by
  induction bridges generalizing alloc shedLoad with
  | nil =>
    cases alloc with
    | nil =>
      simp [sumInt, totalHeadroom] at h_sum ⊢
      omega
    | cons d ds =>
      simp [IsValidAllocation] at h_valid
  | cons b bs ih =>
    cases alloc with
    | nil =>
      simp [IsValidAllocation] at h_valid
    | cons d ds =>
      simp only [IsValidAllocation] at h_valid
      obtain ⟨_, hd_cap, h_rest⟩ := h_valid
      simp only [sumInt] at h_sum
      simp only [totalHeadroom, NeighborBridge.headroom]
      have ih_rest := ih ds (sumInt ds) h_rest rfl
      omega

/-- Theorem 8 (Cascade Boundary): If shed load exceeds total neighbor headroom, no safe healing exists. -/
theorem cascade_inevitable_of_overload
    (bridges : List NeighborBridge) (shedLoad : Int)
    (h_over : totalHeadroom bridges < shedLoad) :
    ¬ ∃ alloc, IsValidAllocation bridges alloc ∧ sumInt alloc = shedLoad := by
  intro ⟨alloc, h_valid, h_sum⟩
  have h_le := autoHealing_necessary_bound bridges alloc shedLoad h_valid h_sum
  omega

end ElasticDataSpace
