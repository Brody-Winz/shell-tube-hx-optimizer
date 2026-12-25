# Shell-and-Tube Heat Exchanger Cost Optimizer

A nonlinear MATLAB optimization model (`fmincon`, SQP) that finds the minimum-cost shell-and-tube heat exchanger geometry satisfying real-world heat transfer, hydraulic, and bundle-clearance constraints.

## Problem Overview

The optimizer minimizes **total annualized cost** (capital cost + tube-side pumping cost) for a counter-current water-to-water heat exchanger operating at **8,000 hr/yr** over a **10-year** lifetime (`i = 8%`, capital cost `$600/m²`, pump efficiency `75%`, baseline electricity `$0.10/kWh`).

| Parameter | Value |
| :--- | :--- |
| Required Heat Duty ($Q_{\text{req}}$) | 420.0 kW |
| Hot Side (m&#775;<sub>h</sub>, T<sub>in</sub> → T<sub>out</sub>) | 2.0 kg/s, 120 °C → 70 °C |
| Cold Side (m&#775;<sub>c</sub>, T<sub>in</sub> → T<sub>out</sub>) | 2.5 kg/s, 20 °C → 60 °C |
| Log Mean Temperature Difference ($\Delta T_{\text{lm}}$) | 54.85 °C |
| Max Tube-Side Pressure Drop ($\Delta P_{\max}$) | 50 kPa |
| Min Temperature Approach ($\Delta T_{\min}$) | 10 °C |

## Optimization Formulation

**Design Variables:** `x = [L, D_s, N_t, D_o]`

| Variable | Description | Bounds | Initial Guess (`x0`) |
| :--- | :--- | :--- | :--- |
| $L$ | Tube length | 1.0 – 8.0 m | 3.0 m |
| $D_s$ | Shell inner diameter | 0.20 – 1.50 m | 0.50 m |
| $N_t$ | Number of tubes | 20 – 500 | 100 |
| $D_o$ | Tube outer diameter | 12 – 50 mm | 25 mm |

**Physics & Constraints:**
- **Heat transfer (`calcU.m`):** Tube-side Dittus-Boelter correlation, shell-side simplified Kern correlation (baffle spacing $B = 0.4 D_s$, pitch ratio $1.25$), wall conduction, and fouling resistance ($R_f = 0.0002\text{ m}^2\cdot\text{K/W}$).
- **Hydraulics (`calcDP.m`):** Darcy-Weisbach pressure drop with Blasius friction factor ($f = 0.316\,\text{Re}^{-0.25}$ for turbulent flow, $64/\text{Re}$ laminar).
- **Nonlinear constraints (`hxConstraints.m`):**
  1. Duty equality: $U A \Delta T_{\text{lm}} = Q_{\text{req}}$
  2. Pressure drop: $\Delta P_t \le 50\text{ kPa}$
  3. Minimum approach: $\min(\Delta T_1, \Delta T_2) \ge 10\text{ °C}$
  4. Bundle geometry: $D_s \ge D_o (N_t / 0.319)^{1/2.142} + 0.03\text{ m}$

## Key Results

*(Verified reference values below; update if your local MATLAB tolerance yields slight rounding differences.)*

| Metric | Baseline (`x0`) | Optimal Design |
| :--- | :--- | :--- |
| Tube Length ($L$) | 3.00 m | 4.60 m |
| Shell Diameter ($D_s$) | 0.50 m | 0.20 m |
| Tube Count ($N_t$) | 100 | 28 |
| Tube Outer Diameter ($D_o$) | 25.0 mm | 12.0 mm |
| Heat Transfer Area ($A$) | — | 4.83 m² |
| Overall $U$ | — | 1,585 W/(m²·K) |
| Tube-Side $\Delta P$ | — | 13.7 kPa (limit: 50 kPa) |
| Total Annualized Cost | $2,106.88/yr | **$468.84/yr** |

*Note: The unoptimized initial guess `x0` slightly oversizes heat duty at ~446.1 kW.*

## Figures

### Baseline vs. Optimal Cost & Pressure Drop
![Baseline vs. Optimal Cost & Pressure Drop](figures/baseline_vs_optimal.png)

### Electricity Price Sensitivity ($0.05 – $0.30/kWh)
A 20-point sweep evaluating how rising electricity prices shift the tradeoff between capital cost (heat-transfer area) and operating cost (pumping power).

![Electricity Price Sensitivity](figures/cost_sensitivity.png)

### Optimal Geometry & Pressure Drop Trends
![ Optimal Geometry & Pressure Drop Trends](figures/design_sensitivity.png)

## Repository Structure

```text
shell-tube-hx-optimizer/
├── main.m               # Parameters, SQP optimization, console summary
├── energyBalance.m      # Heat duty and cold outlet temperature
├── calcLMTD.m           # Counter-current log mean temperature difference
├── calcU.m              # Dittus-Boelter + Kern overall U and area
├── calcDP.m             # Darcy-Weisbach / Blasius tube-side pressure drop
├── hxCost.m             # Annualized capital + pumping cost objective
├── hxConstraints.m      # Thermal, hydraulic, and bundle-clearance constraints
├── plotResults.m        # Comparison & 20-point sensitivity plots
└── figures/             # Exported PNG plots from plotResults.m
