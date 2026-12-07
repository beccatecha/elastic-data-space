import matplotlib.pyplot as plt
import numpy as np


def run_elastic_lattice(pressure_strength, seed=12):
  np.random.seed(seed)
  N = 14
  rest_len = 1.0

  grid_y, grid_x = np.meshgrid(
      np.arange(N, dtype=float), np.arange(N, dtype=float)
  )
  pos = np.stack([grid_x, grid_y], axis=-1)
  vel = np.zeros_like(pos)

  # Edge capacity weights w_ij (band widths)
  h_w = np.random.uniform(0.35, 1.4, size=(N, N - 1))
  v_w = np.random.uniform(0.35, 1.4, size=(N - 1, N))

  # Constitutive laws: stiffness k(w) and critical breaking stretch delta_max(w)
  h_k, v_k = 1.5 * h_w, 1.5 * v_w
  h_max = 0.35 + 0.55 * h_w
  v_max = 0.35 + 0.55 * v_w

  h_intact = np.ones_like(h_w, dtype=bool)
  v_intact = np.ones_like(v_w, dtype=bool)

  # Embed Gaussian data crowd near center-left
  M = 500
  raw_pts = np.random.normal(loc=[5.5, 6.5], scale=1.15, size=(M, 2))
  raw_pts = np.clip(raw_pts, 0.01, N - 1.01)

  cell_ix = raw_pts[:, 0].astype(int)
  cell_iy = raw_pts[:, 1].astype(int)
  local_u = raw_pts[:, 0] - cell_ix
  local_v = raw_pts[:, 1] - cell_iy

  node_crowd = np.zeros((N, N))
  np.add.at(node_crowd, (cell_ix, cell_iy), 1.0)

  def interpolate_pts(node_pos):
    p00 = node_pos[cell_ix, cell_iy]
    p10 = node_pos[cell_ix + 1, cell_iy]
    p01 = node_pos[cell_ix, cell_iy + 1]
    p11 = node_pos[cell_ix + 1, cell_iy + 1]
    u, v = local_u[:, None], local_v[:, None]
    return (
        (1 - u) * (1 - v) * p00
        + u * (1 - v) * p10
        + (1 - u) * v * p01
        + u * v * p11
    )

  init_pts = interpolate_pts(pos)
  dt, damping = 0.04, 0.88

  for _ in range(260):
    forces = np.zeros_like(pos)

    diff_h = pos[:, 1:, :] - pos[:, :-1, :]
    dist_h = np.linalg.norm(diff_h, axis=-1) + 1e-8
    stretch_h = dist_h - rest_len
    h_intact[stretch_h > h_max] = False
    mag_h = np.where(h_intact, h_k * stretch_h, 0.0)
    f_h = (mag_h / dist_h)[..., None] * diff_h
    forces[:, :-1, :] += f_h
    forces[:, 1:, :] -= f_h

    diff_v = pos[1:, :, :] - pos[:-1, :, :]
    dist_v = np.linalg.norm(diff_v, axis=-1) + 1e-8
    stretch_v = dist_v - rest_len
    v_intact[stretch_v > v_max] = False
    mag_v = np.where(v_intact, v_k * stretch_v, 0.0)
    f_v = (mag_v / dist_v)[..., None] * diff_v
    forces[:-1, :, :] += f_v
    forces[1:, :, :] -= f_v

    for ix in range(1, N - 1):
      for iy in range(1, N - 1):
        if node_crowd[ix, iy] > 0:
          p_force = pressure_strength * node_crowd[ix, iy]
          for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
            vec = pos[ix + dx, iy + dy] - pos[ix, iy]
            forces[ix + dx, iy + dy] += p_force * (
                vec / (np.linalg.norm(vec) + 1e-8)
            )

    forces[0, :] = forces[-1, :] = forces[:, 0] = forces[:, -1] = 0.0
    vel = damping * (vel + dt * forces)
    pos = pos + dt * vel

  snapped_count = int(np.sum(~h_intact) + np.sum(~v_intact))
  return (
      N,
      pos,
      h_w,
      v_w,
      h_intact,
      v_intact,
      init_pts,
      interpolate_pts(pos),
      snapped_count,
  )


regimes = [
    (0.015, "Regime I: Elastic Stretch\n(Sub-Critical Pressure)"),
    (0.042, "Regime II: Localized Tear\n(Asymmetric Fracture & Recoil)"),
    (0.095, "Regime III: Shattering Cascade\n(Multi-Modal Topological Split)"),
]

fig, axes = plt.subplots(2, 3, figsize=(16, 9.5))
bins = np.linspace(0, 13, 28)

for col, (p_val, title) in enumerate(regimes):
  N, pos, h_w, v_w, h_int, v_int, init_pts, final_pts, snaps = (
      run_elastic_lattice(p_val)
  )

  # Top Row: 2D Deformed Lattice
  ax_top = axes[0, col]
  for i in range(N):
    for j in range(N - 1):
      if h_int[i, j]:
        ax_top.plot(
            [pos[i, j, 0], pos[i, j + 1, 0]],
            [pos[i, j, 1], pos[i, j + 1, 1]],
            color="steelblue",
            linewidth=h_w[i, j] * 1.7,
            alpha=0.8,
        )
  for i in range(N - 1):
    for j in range(N):
      if v_int[i, j]:
        ax_top.plot(
            [pos[i, j, 0], pos[i + 1, j, 0]],
            [pos[i, j, 1], pos[i + 1, j, 1]],
            color="steelblue",
            linewidth=v_w[i, j] * 1.7,
            alpha=0.8,
        )
  ax_top.scatter(
      final_pts[:, 0], final_pts[:, 1], color="darkorange", s=9, alpha=0.55
  )
  ax_top.set_xlim(-0.5, N - 0.5)
  ax_top.set_ylim(-0.5, N - 0.5)
  ax_top.set_title(f"{title}\n(Snapped Edges: {snaps})")

  # Bottom Row: Marginal Probability Density Curve
  ax_bot = axes[1, col]
  ax_bot.hist(
      init_pts[:, 0],
      bins=bins,
      density=True,
      alpha=0.35,
      color="gray",
      label="Initial Gaussian",
  )
  ax_bot.hist(
      final_pts[:, 0],
      bins=bins,
      density=True,
      alpha=0.70,
      color="darkorange",
      label="Elastic Recoil Density",
  )
  ax_bot.set_xlabel("Deformed X Coordinate")
  if col == 0:
    ax_bot.set_ylabel("Probability Density")
  ax_bot.legend(loc="upper right")

plt.tight_layout()
plt.savefig("phase_sweep.png", dpi=200)
plt.show()
