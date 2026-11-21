# Spectral Flow Cytometer — Comprehensive QC Dashboard

## About

This project demonstrates automated QC monitoring for a **5-laser, 64-detector spectral flow cytometer** using R and Quarto. The instrument's Levey-Jennings QC export is parsed, analyzed, and visualized in a reproducible HTML report.

## 👉 [View the Live Report](https://YOUR-GITHUB-USERNAME.github.io/spectral-flow-qc/)

## What This Report Covers

| QC Parameter | What It Tracks |
|---|---|
| **Gain** | PMT voltage stability across 64 detectors |
| **Sensitivity** | Signal-to-noise ratio for dim signal resolution |
| **% rCV** | Measurement precision of reference bead peaks |
| **Laser Power** | Output stability of all 5 lasers (UV, Violet, Blue, YG, Red) |
| **Out-of-Range Flags** | Instrument-flagged events outside Levey-Jennings limits |

## Key Findings

- **8/31/2026 session** showed multiple out-of-range flags across gain, sensitivity, and %rCV — consistent with an instrument event requiring investigation
- Laser power remained extremely stable (CV < 0.5%) across the monitoring period
- UV13–UV16 detectors showed the highest gain variability, expected for long-wavelength UV channels with weaker signal

## Skills Demonstrated

- Parsing complex multi-section instrument exports in R
- Data wrangling with `tidyverse` (pivot, filter, mutate, group_by)
- Interactive and static visualization (`ggplot2`, `plotly`)
- Statistical summarization (CV%, Z-scores)
- Reproducible reporting with Quarto → HTML
- Version control and deployment with Git/GitHub

## Tools

- **R 4.6.1** with tidyverse, lubridate, plotly, DT
- **Quarto** for reproducible HTML report generation
- **GitHub Pages** for hosting

## About Me

I am a wetlab and clinical scientist with expertise in spectral flow cytometry and high-parameter immunophenotyping, building skills in bioinformatics and reproducible data analysis.

## How to Reproduce

1. Clone this repo
2. Open `spectral_flow_qc.qmd` in RStudio
3. Install packages: `install.packages(c("tidyverse", "lubridate", "plotly", "DT"))`
4. Click **Render**
