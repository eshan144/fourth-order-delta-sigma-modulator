# 4th-Order Delta-Sigma Modulator ADC

[Project report (PDF)](report_dsm.pdf) · [Scripts](scripts/) · [Results](results/)

This project documents the behavioral design of a 4th-order low-pass delta-sigma modulator ADC. The design uses a CIFB loop architecture and compares modulator order, oversampling ratio, NTF optimization, and internal state swing using MATLAB scripts and a Simulink model.

## Overview

Delta-sigma ADCs use oversampling and noise shaping to push quantization noise out of the signal band. In this project, candidate low-pass DSM designs were compared for a 10 MHz signal bandwidth, and a 4th-order CIFB modulator with OSR = 64 was selected as the final behavioral design.

## Implementation / Design

The design is a 4th-order cascade-of-integrators feedback (CIFB) architecture with a 1-bit quantizer. MATLAB/DELSIG scripts in `scripts/` sweep order, OSR, and NTF optimization mode before selecting the final loop.

The selected design uses:

- architecture: 4th-order low-pass CIFB DSM
- signal bandwidth: 10 MHz
- OSR: 64
- sampling frequency: 1.28 GHz
- quantizer: 1-bit
- loop coefficients: `a1 = 0.0061`, `a2 = 0.0647`, `a3 = 0.3072`, `a4 = 0.8065`, `g1 = 0.0003`, `g2 = 0.0018`

CIFB was chosen over an equivalent CIFF realization because the reported internal state swings were much smaller for CIFB. The report lists CIFB state maxima of `0.0111`, `0.1186`, `0.5070`, and `1.2010`, while the CIFF realization had much larger state values.

## Tools and Technologies

- MATLAB
- Simulink
- DELSIG toolbox, as referenced in the report
- Delta-sigma modulator behavioral modeling
- NTF synthesis and SQNR analysis

## Results / Verification

The final design was validated in both MATLAB and Simulink. The MATLAB sweep found the best operating point at 0.6 FS with an SQNR of 98.46 dB. The independent Simulink implementation reported 98.43 dB SQNR at the same operating point.

SQNR sweep:

![CIFB SQNR sweep](results/figures/cifb_sqnr.png)

State swing:

![CIFB state swing](results/figures/cifb_amp_swing.png)

Simulink model:

![Simulink CIFB model](results/figures/simulink_cifb.png)

The report also documents:

- comparison of OSR = 64 and OSR = 128 candidates
- NTF optimization effects on predicted SQNR
- state-swing comparison between CIFB and CIFF realizations
- output spectrum showing low-pass noise shaping
- single-bit and multi-bit quantizer comparison for the selected loop

## Repository Structure

```text
.
|-- delsig/                         DELSIG toolbox files used by the MATLAB scripts
|-- results/
|   |-- figures/                    SQNR, state swing, and Simulink result figures
|   `-- tables/                     Saved MATLAB result data
|-- scripts/                        MATLAB scripts for architecture sweep and validation
|-- dsm4_cifb_osr64.slx             Final Simulink model
|-- dsm4_cifb_osr64_before_cleanup.slx
|-- IitAdc.prj                      MATLAB project file
`-- report_dsm.pdf                  Final report with equations, plots, and validation results
```

## Author

Eshan Sharma  
B.Tech Electrical Engineering  
Indian Institute of Technology Hyderabad
