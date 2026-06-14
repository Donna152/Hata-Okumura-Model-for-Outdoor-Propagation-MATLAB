# Hata-Okumura Model for Outdoor Propagation

A modular MATLAB implementation of the **Hata-Okumura Outdoor Propagation Model** simulating path loss versus distance across three environments: Open Rural, Suburban, and Metropolitan. The simulation covers path loss analysis, maximum range computation, base station height parametric sweep, and suburban cell design.

---

## Repository Structure

```
├── src/
│   ├── HataModel.m        # Core Hata-Okumura path loss function
│   └── Hata_Main.m        # Main script — all tasks, plots, and printed results
├── Results/
│   ├── PathLoss_vs_Distance_Hata_3Environments.png
│   ├── PathLoss_vs_Distance_hb_Sweep_Open.png
│   ├── PathLoss_vs_Distance_hb_Sweep_Suburban.png
│   └── PathLoss_vs_Distance_hb_Sweep_Metropolitan.png
└── README.md
```

---

## Background

The **Friis model** and basic log-distance models assume simplified environments. Real outdoor cellular networks operate over irregular terrain with buildings, trees, and varying urban density. The **Hata-Okumura model**, developed by Yoshihisa Okumura from empirical measurements around Tokyo in 1968 and later formulated in closed form by Masaharu Hata in 1980, is one of the most widely used macroscopic propagation models for outdoor cellular systems.

It accounts for the combined effects of **diffraction, reflection, and scattering** from surrounding structures and is valid for cellular frequency bands between 150 MHz and 1500 MHz.

---

## Model Equations

### Path Loss (General Form)

$$PL\ (dB) = A + B\log_{10}(d) + C \qquad 1\ \text{km} \leq d \leq 20\ \text{km}$$

### Coefficients

$$A = 69.55 + 26.16\log_{10}(f_c) - 13.82\log_{10}(h_b) - a(h_m)$$

$$B = 44.9 - 6.55\log_{10}(h_b)$$

| Symbol | Description | Valid Range |
|---|---|---|
| $f_c$ | Carrier frequency (MHz) | 150 – 1500 MHz |
| $h_b$ | Base station antenna height (m) | 30 – 200 m |
| $h_m$ | Mobile antenna height (m) | 1 – 10 m |
| $d$ | TX–RX separation distance (km) | 1 – 20 km |
| $a(h_m)$ | Mobile antenna correction factor | Environment dependent |
| $C$ | Environment correction factor | Environment dependent |

### Environment Parameters (Table 5.1)

| Environment | $a(h_m)$ | $C$ |
|---|---|---|
| Open | $[1.1\log_{10}(f_c)-0.7]h_m - [1.56\log_{10}(f_c)-0.8]$ | $-4.78[\log_{10}(f_c)]^2 + 18.33\log_{10}(f_c) - 40.98$ |
| Suburban | $[1.1\log_{10}(f_c)-0.7]h_m - [1.56\log_{10}(f_c)-0.8]$ | $-2[\log_{10}(f_c/28)]^2 - 5.4$ |
| Small/Medium City | $[1.1\log_{10}(f_c)-0.7]h_m - [1.56\log_{10}(f_c)-0.8]$ | $0$ |
| Metro ($f_c \leq 200$ MHz) | $8.29[\log_{10}(1.54h_m)]^2 - 1.1$ | $0$ |
| Metro ($f_c > 200$ MHz) | $3.2[\log_{10}(11.75h_m)]^2 - 4.92$ | $0$ |

### Received Power

$$P_r\ (dBm) = P_t\ (dBm) + G_t\ (dBi) - PL\ (dB)$$

---

## System Parameters

| Parameter | Value |
|---|---|
| Carrier Frequency $f_c$ | 1500 MHz |
| Base Station Height $h_b$ | 70 m (default), swept 70–160 m in task (c) |
| Mobile Height $h_m$ | 1.5 m |
| Transmit Power (task b) | 1 KW (60 dBm) |
| Receiver Sensitivity (task b) | −100 dBm |
| Distance Range | 1 – 100 km |
| Environments | Open, Suburban, Metropolitan |

---

## Code Structure

### HataModel.m
Core reusable function. Takes frequency, antenna heights, distance array, and environment string as inputs. Internally selects the correct $a(h_m)$ and $C$ values from Table 5.1 and returns the path loss array in dB.

```matlab
PL_dB = HataModel(fc_MHz, hb, hm, d_km, env)
```

| Argument | Description |
|---|---|
| `fc_MHz` | Carrier frequency in MHz |
| `hb` | Base station height in meters |
| `hm` | Mobile antenna height in meters |
| `d_km` | Distance array in kilometers |
| `env` | `'open'`, `'suburban'`, `'small_city'`, `'metro'` |
| `PL_dB` | Path loss array in dB |

### Hata_Main.m
Main entry point. Handles all four tasks sequentially — plots figures and prints tables to the command window.

---

## Tasks Explained

### Task (a) — Path Loss vs Distance for 3 Environments
Plots path loss versus distance on a semilog axis for Open, Suburban, and Metropolitan environments using the default parameters. All three curves are displayed on one figure for direct comparison.

**Key observations:**
- Metropolitan area has the highest path loss at every distance due to dense urban obstruction.
- Suburban sits in the middle and Open Rural has the lowest loss.
- All three curves are straight parallel lines on the semilog axis confirming the $B\log_{10}(d)$ relationship.
- The curves are parallel because all environments share the same B factor — only A and C differ.

---

### Task (b) — Maximum Range Analysis
Computes the maximum coverage range for a 1 KW transmitter with receiver sensitivity of −100 dBm for each environment.

Maximum allowed path loss:
$$PL_{max} = P_t - P_{r,min} = 60 - (-100) = 160\ \text{dB}$$

**Key observations:**
- Open rural area achieves the greatest range — lowest path loss means the signal travels farther.
- Metropolitan area has the shortest range — heavy obstruction limits coverage.
- This explains why urban cellular networks require denser base station deployment compared to rural networks.

---

### Task (c) — Effect of Base Station Height on Path Loss
Sweeps $h_b$ over four values (70, 100, 130, 160 m) and plots one separate figure per environment showing all four curves.

The height effect enters through both A and B:
- Larger $h_b$ → smaller A and smaller B → lower path loss and shallower slope.

**Key observations:**
- Increasing base station height **reduces path loss** across all environments and all distances.
- The effect is more pronounced at longer distances because B controls the slope.
- A taller base station has a clearer line of sight above surrounding obstacles — this extends coverage without increasing transmit power.
- The improvement from 70 m to 160 m provides roughly 10–15 dB reduction depending on distance and environment.

---

### Task (d) — Suburban Cell Design
Designs a suburban cell with radius 5 km. Sweeps $h_b$ from 70 m to 130 m in 10 m steps and computes the minimum required transmit power for each case. Checks feasibility against the 3 KW (64.77 dBm) power budget.

Required transmit power for each $h_b$:
$$P_{t,required} = P_{r,min} + PL(5\ \text{km}) = -102 + PL(5\ \text{km})\ \text{dBm}$$

**Key observations:**
- As $h_b$ increases, path loss at 5 km decreases and therefore required $P_t$ decreases.
- The table clearly shows the trade-off: **higher tower = lower power requirement**.
- The best engineering choice is the lowest feasible $P_t$ — it saves energy and reduces interference to neighboring cells.
- If no configuration is feasible the cell radius must be reduced or the sensitivity threshold relaxed.

---

## Getting Started

### Requirements
- MATLAB R2018b or later
- No additional toolboxes required

### Running the Simulation

1. Clone the repository:
```bash
git clone https://github.com/your-username/Hata-Okumura-Propagation-Model.git
cd Hata-Okumura-Propagation-Model
```

2. Open MATLAB and navigate to `src/`:
```matlab
cd src
```

3. Run the main script:
```matlab
Hata_Main
```

Four figures will appear and two result tables will be printed in the command window.

---

## Results

| File | Task | Description |
|---|---|---|
| `PathLoss_vs_Distance_Hata_3Environments.png` | (a) | Path loss vs distance — Open, Suburban, Metro |
| `PathLoss_vs_Distance_hb_Sweep_Open.png` | (c) | hb parametric sweep — Open Rural |
| `PathLoss_vs_Distance_hb_Sweep_Suburban.png` | (c) | hb parametric sweep — Suburban |
| `PathLoss_vs_Distance_hb_Sweep_Metropolitan.png` | (c) | hb parametric sweep — Metropolitan |

---

## Model Validity Range

| Parameter | Valid Range |
|---|---|
| Frequency $f_c$ | 150 – 1500 MHz |
| Base station height $h_b$ | 30 – 200 m |
| Mobile height $h_m$ | 1 – 10 m |
| Distance $d$ | 1 – 20 km |

Parameters outside these ranges can be used by extrapolation but accuracy is reduced.

---

## License

This project is released for academic and educational use. Feel free to use, modify, and share with attribution.
