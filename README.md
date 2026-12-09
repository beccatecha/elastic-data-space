
# Elastic Data Space: Tensile Fracture & Recoil Distributions

**What happens when coordinate space isn't an infinitely rigid ruler—but a deformable lattice with finite tensile strength?**

![Three Regimes of Elastic Data Space](phase_sweep.png)

## Origin & Intuition

Classical statistical models treat feature space as rigid and passive: piling 10,000 data points into one region never warps the underlying metric or breaks the space apart.

This project explores an alternative mathematical object inspired by a simple physical intuition: a 2D lattice of rigid nodes ("sticks") connected by elastic edges ("rubber bands") of varying capacity $w_{ij}$. When data clusters exert internal crowding pressure on the lattice:

1. **Elastic Deformation:** Thin edges stretch easily; thick edges resist and transmit tension across the neighborhood.
2. **Tensile Fracture ("The Snap"):** When local strain exceeds an edge's critical threshold, the bond irreversibly breaks.
3. **Elastic Recoil:** Surviving edges immediately recoil to a new mechanical equilibrium—carrying embedded data points with them and fracturing a single smooth Gaussian bell curve into multi-modal, heavy-shouldered distributions.

---

## Formal Mathematical Specification

### 1. The Deformable Lattice

Let $\mathcal{G} = (V, E)$ be a 2D spring lattice embedded in $\mathbb{R}^2$, where each vertex $v_i \in V$ has time-dependent position $\mathbf{x}_i(t) \in \mathbb{R}^2$ and rest edge length $\ell_0$. Each edge $e_{ij} \in E$ is assigned a structural capacity weight $w_{ij} > 0$.

### 2. Constitutive Material Laws

Each edge's mechanical response is governed by two functions of its capacity weight $w_{ij}$:

* **Spring Stiffness:** $k_{ij} = \kappa \, w_{ij}$
* **Critical Breaking Extension:** $\Delta \ell^{\max}_{ij} = \delta_0 + \delta_1 w_{ij}$

Let $\Delta \ell_{ij}(t) = \|\mathbf{x}_j(t) - \mathbf{x}_i(t)\|_2 - \ell_0$ denote the instantaneous extension of edge $e_{ij}$.

### 3. Irreversible Tensile Fracture

Each edge carries a binary integrity state $s_{ij}(t) \in \{0, 1\}$, initialized at $s_{ij}(0) = 1$. An edge permanently snaps ($s_{ij} \to 0$) the moment its extension exceeds its tensile threshold:

$$
s_{ij}(t + \Delta t) = s_{ij}(t) \cdot \mathbb{I}\!\left(\Delta \ell_{ij}(t) \le \Delta \ell^{\max}_{ij}\right)
$$

The restoring elastic force exerted by edge $e_{ij}$ on vertex $v_i$ is:

$$
\mathbf{F}^{\text{elastic}}_{ij}(t) = s_{ij}(t) \, k_{ij} \, \Delta \ell_{ij}(t) \, \hat{\mathbf{u}}_{ij}(t)
$$

where $\hat{\mathbf{u}}_{ij}(t) = \frac{\mathbf{x}_j(t) - \mathbf{x}_i(t)}{\|\mathbf{x}_j(t) - \mathbf{x}_i(t)\|_2}$.

### 4. Data Embedding & Crowding Pressure

Let $\{\mathbf{z}_m\}_{m=1}^M \subset \mathbb{R}^2$ be a dataset embedded in the initial unstretched lattice, where each point $\mathbf{z}_m$ is bound to its enclosing lattice cell via fixed bilinear coordinates $(u_m, v_m) \in [0, 1]^2$.

Local data density $n_i$ at vertex $v_i$ generates an outward radial crowding pressure on adjacent vertices $j \in \mathcal{N}(i)$:

$$
\mathbf{F}^{\text{crowd}}_{ij}(t) = \alpha \, n_i \, \hat{\mathbf{u}}_{ij}(t)
$$

where $\alpha \ge 0$ controls crowding intensity.

### 5. Recoil Dynamics & Emergent Probability Distribution

Vertices evolve under damped Newtonian relaxation with pinned boundary conditions ($\mathbf{x}_i(t) = \mathbf{x}_i(0)$ for $v_i \in \partial V$):

$$
\mathbf{v}_i(t + \Delta t) = \gamma \left(\mathbf{v}_i(t) + \Delta t \sum_{j \in \mathcal{N}(i)} \left(\mathbf{F}^{\text{elastic}}_{ij}(t) + \mathbf{F}^{\text{crowd}}_{ij}(t)\right)\right)
$$

$$
\mathbf{x}_i(t + \Delta t) = \mathbf{x}_i(t) + \Delta t \, \mathbf{v}_i(t + \Delta t)
$$

At mechanical equilibrium ($t \to T$), the deformed vertex positions $\{\mathbf{x}_i(T)\}$ induce a piecewise-bilinear diffeomorphism (with topological tears along snapped edges) mapping the initial sample $\{\mathbf{z}_m(0)\}$ to the **Tensile Recoil Distribution** $\{\mathbf{z}_m(T)\}$.

---

## Quickstart

```bash
pip install numpy matplotlib
python phase_sweep.py
```

## Open Questions & Invitations to Collaborate

This repository is an exploratory theoretical prototype. I am actively looking for feedback from researchers in **statistical mechanics, topological data analysis (TDA), graph ML, and spatial statistics**:

1. **Decoupled Material Laws:** Separating stiffness $k_{ij}$ from brittleness $\Delta \ell^{\max}_{ij}$ (e.g., stiff-but-brittle glass vs. soft-but-stretchy elastomers).
2. **Analytical Density Closed Forms:** Characterizing the exact tail behavior and jump discontinuities of 1D/2D Tensile Recoil Distributions.
3. **Applications:** Modeling market carrying capacity, echo-chamber fracture in social networks, or multi-agent consensus breaking.

## Formal Verification (`formalization/`)

To ensure the discrete mechanics of the model were logically sound rather than AI-generated hand-waving, core structural and energetic invariants—including non-negative Hookean energy, zero-energy equilibrium, Regime I intactness, strict energy release on fracture, and the neighbor headroom bound for auto-healing ($\Delta f \le \sum (\tau_{\max} - f_i)$)—were formalized through AI-assisted proof generation and **mechanically verified by Lean 4's kernel** (`formalization/`).

*Built by Rebecca Borichevsky — inspired by a dream about sticks and rubber bands.*  
*Transparency Note: The mathematical formulation, simulation code, and Lean 4 proofs were developed through AI-assisted exploration. While Lean's kernel verifies the internal logic of the 8 discrete theorems, the continuum dynamics and real-world domain applications remain unvalidated exploratory research.*
