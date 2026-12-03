# Predictive Maintenance Dashboard using Machine Sensor Data

An end-to-end analytics project: **MySQL** for data preparation, **Power BI (DAX)** for a 3-page dashboard covering KPIs, Pareto analysis, SPC and an FMEA-style risk ranking.

> Data is **synthetic** (AI4I 2020), so this project demonstrates the method and does not describe a real process.

## Screenshots

| Overview | Failure modes and SPC | FMEA risk |
|---|---|---|
| ![Overview](screenshots/01_overview.png) | ![SPC](screenshots/02_failure_modes_spc.png) | ![FMEA](screenshots/03_fmea_risk.png) |

## Tools

MySQL 8 (views, CASE, window-free aggregation) · Power BI Desktop · DAX · Statistical process control · Pareto analysis · FMEA

## Pipeline

1. **MySQL:** import the CSV, run data quality checks, build `vw_machine_analysis` (derived temperature difference, power, tool wear bands) and `vw_failure_modes` (the five failure flags unpivoted).
2. **Power BI:** load both views, relate them on `udi`, and write DAX measures (see `dax/measures.dax`).
3. **Dashboard:** three pages, listed below.

## Dashboard pages

1. **Overview:** total machines, failures, failure rate, average tool wear; failure rate by product type and by tool wear band.
2. **Failure modes and SPC:** Pareto chart of the five failure modes with a cumulative line and 80% reference; torque control chart (mean and 3-sigma UCL/LCL) with an out-of-control count.
3. **FMEA risk:** RPN ranking with High/Medium/Low labels, torque vs. rpm scatter coloured by failure (commonality view), and failures by product type.

## Key findings (from my run)

- 339 failures in 10,000 machines, an overall failure rate of **3.39%**.
- Failure rate is about 2.2% to 2.7% for tool wear bands up to 199 min, then jumps to **15.36%** at 200+ min.
- By product type, the failure rate is highest for **L (3.92%)**, then M (2.77%) and H (2.09%).
- Heat dissipation (HDF), overstrain (OSF) and power (PWF) failures make up about **83%** of failure-mode occurrences (cumulative 82.57% at PWF).
- **25** torque readings fall outside the 3-sigma limits.
- Failures in the torque vs. rpm view concentrate at low speed with high torque and at the very high-speed, low-torque end.

## Assumptions and limitations

- **No timestamp.** The dataset has none, so SPC charts use `udi` (1 to 10,000) as the observation order. This demonstrates the method but cannot confirm real process drift.
- **SPC method.** Simple 3-sigma limits on individual readings across all 10,000 units. A formal I-MR chart would use the moving range. Points outside the limits are signals to investigate, not confirmed failures.
- **FMEA.** Occurrence comes from the data (failure rate converted to a 1 to 10 score with thresholds I defined). **Severity and Detection are assumed scores** because the dataset has no cost, safety or inspection data. RPN is a prioritisation illustration. Risk level: RPN 200+ High, 100 to 199 Medium, below 100 Low.
- **Failure modes overlap.** Mode counts (373) exceed total failures (339) because some machines fail in more than one mode.

## How to reproduce

1. Download the dataset (see `data/README.md`).
2. Run `sql/01_predictive_maintenance.sql` in MySQL 8 (update the CSV path).
3. Open `powerbi/predictive_maintenance.pbix`, or build your own: connect to MySQL, load the two views, create the relationship on `udi`, and add the measures from `dax/measures.dax`.

## Repository structure

```
sql/          MySQL script (tables, views, checks)
dax/          All DAX measures and the FMEA table
data/         Dataset notes and citation
powerbi/      Power BI report (.pbix)
screenshots/  Dashboard images used in this README
```
