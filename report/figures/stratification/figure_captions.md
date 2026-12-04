# Figures for the stratification reanalysis

Use Figures 1 and 2 in the main paper. If space is tight, use the effect comparison table instead of Figure 2. Put A1 and A2 in the appendix. PDF files are vector graphics for Overleaf; PNG files are previews.

## Figure 1: fig1_covariate_balance.pdf
Covariate balance before adjustment, after IPTW, and after five-group stratification. Points represent category indicators standardized by their original pooled within-exposure-group standard deviations. Stratified differences are averaged using group sample shares before taking absolute values. The dashed line at 0.1 is a descriptive benchmark, not a formal test. Low aggregate imbalance can conceal within-group differences (Figure A2).

## Figure 2: fig2_effect_comparison.pdf
Unweighted exposure effects on diastolic and systolic blood pressure, in mm Hg. Points are estimates and bars are 95% confidence intervals. Both methods use the original logistic propensity model and the same sample. IPTW retains the paper's model-based intervals; stratification uses 500 bootstrap replications refitting scores and groups. Interval widths do not directly compare efficiency.

## Figure A1: figA1_propensity_overlap.pdf
Estimated propensity-score distributions normalized within exposure groups. Dashed lines mark pooled quintile boundaries. Tied scores stay together. Score overlap does not by itself establish covariate balance.

## Figure A2: figA2_within_group_balance.pdf
Absolute covariate SMDs within each propensity-score group, using the same original standard deviations as Figure 1. Residual imbalance can persist despite improvements in the aggregate stratified balance.

## Numerical interpretation
Diastolic BP: IPTW 0.14 (95% CI -0.81 to 1.10); stratification 0.06 (95% CI -0.99 to 1.58) mm Hg. The stratified estimate changes by -0.08 mm Hg relative to IPTW.
Systolic BP: IPTW -0.68 (95% CI -1.77 to 0.41); stratification -0.74 (95% CI -1.79 to 0.57) mm Hg. The stratified estimate changes by -0.06 mm Hg relative to IPTW.
Before adjustment: maximum aggregate absolute SMD 0.500; 8 of 15 category indicators exceed 0.1.
IPTW: maximum aggregate absolute SMD 0.067; 0 of 15 category indicators exceed 0.1.
Five-group stratification: maximum aggregate absolute SMD 0.111; 1 of 15 category indicators exceed 0.1.
The largest within-group absolute SMD is 0.632. Similar exposure-effect estimates do not establish that five groups remove all measured confounding.
