import Formalization

open ElasticDataSpace

def sampleNeighbors : List NeighborBridge :=
  [ { load := 70, maxCapacity := 80, h_safe := by omega },  -- headroom = 10
    { load := 45, maxCapacity := 60, h_safe := by omega } ] -- headroom = 15 (total = 25)

def main : IO Unit := do
  let spare := totalHeadroom sampleNeighbors
  IO.println s!"Total neighbor headroom: {spare}"
  IO.println s!"Shed load 25 (at exact boundary): {if 25 ≤ spare then "SAFE (Auto-Healed)" else "CASCADE"}"
  IO.println s!"Shed load 26 (+1 over boundary):  {if 26 ≤ spare then "SAFE (Auto-Healed)" else "REGIME III CASCADE"}"
