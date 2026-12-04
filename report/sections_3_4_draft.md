# 3. Data

All figures in this section and the next are produced by `scripts/04_figures.qmd` and saved to `report/figures/`.

## 3.1 Source and survey design

We use the **NHANES 2017–March 2020 pre-pandemic file**, the same data as Burgos-Ochoa and Clouth (2025). NHANES is run by the CDC's National Center for Health Statistics. It is a cross-sectional survey of the civilian, non-institutionalized U.S. population and combines two parts:

- an in-home interview covering demographics, income, and household questionnaires;
- a standardized physical exam in a **Mobile Examination Center (MEC)**, where blood pressure is measured.

The 2019–2020 cycle was stopped in March 2020 because of COVID-19. NCHS therefore merged the partial 2019–2020 data with the full 2017–2018 cycle into one nationally representative file, which carries the `P_` prefix (`P_DEMO`, `P_BPXO`, `P_SMQFAM`).

**Why the sampling design matters.** NHANES is not a simple random sample. It draws a four-stage probability sample: counties → segments → households → individuals. Some groups are **deliberately oversampled** so that subgroup estimates are precise, including non-Hispanic Black, Hispanic, and Asian persons and low-income households. Three design variables encode this:

| Variable | Meaning | In our analytic sample |
|---|---|---|
| `WTMECPRP` | MEC exam weight: the inverse selection probability, adjusted for non-response and post-stratified to Census totals | Range 1,851–126,084. Median 9,972. The weights sum to 14.0 million, the estimated number of U.S. children aged 8–11 the sample represents |
| `SDMVSTRA` | Masked variance pseudo-stratum | 24 strata |
| `SDMVPSU` | Masked variance pseudo-PSU, nested in strata | 49 PSUs, with 3–34 children each (median 21) |

Whether a child's data end up in the sample depends on their race/ethnicity and income, and those same factors are associated with household smoking. Unweighted summaries therefore describe the **sample**, not U.S. children. That distinction drives the whole paper.

## 3.2 Files and variables

We merge three public files one-to-one on the respondent ID `SEQN`:

| File | Content | Variables used |
|---|---|---|
| `P_DEMO` | Demographics and survey design | `RIAGENDR`, `RIDAGEYR`, `RIDRETH1`, `INDFMPIR`, `WTMECPRP`, `SDMVPSU`, `SDMVSTRA` |
| `P_BPXO` | Oscillometric BP from the MEC exam | `BPXOSY1–3`, `BPXODI1–3` |
| `P_SMQFAM` | Household smoking questionnaire | `SMD460` |

**Codebook for the analysis variables.**

| Role | Analysis variable | Source and construction |
|---|---|---|
| Outcome $Y_1$ | `avg_systolic_bp` (mm Hg) | Mean of up to three oscillometric systolic readings (`BPXOSY1–3`), rounded to the nearest integer |
| Outcome $Y_2$ | `avg_diastolic_bp` (mm Hg) | Same construction from `BPXODI1–3` |
| Treatment $A$ | `smk_cat` ∈ {0, 1} | From `SMD460`, "How many people who live here smoke cigarettes, cigars, … or any other tobacco product?" Answers are 0, 1, or 2 or more. $A = 1$ if the answer is 1 or 2+, and $A = 0$ if it is 0 |
| Confounder | `RIAGENDR` | Sex (1 = male, 2 = female) |
| Confounder | `RIDAGEYR` | Age in years at screening: 8, 9, 10, or 11. Modeled as a factor |
| Confounder | `RIDRETH1` | Race/Hispanic origin, five categories (see Table 1) |
| Confounder | `poverty_cat` | From `INDFMPIR`, the family income-to-poverty ratio (PIR), which runs from 0 to 5 and is top-coded at 5. Categories: < 1.3 (below poverty, roughly the eligibility line for SNAP and free school meals), 1.3–3.5 (near poverty), > 3.5 (above poverty), and missing (unknown) |

**Notes on measurement.**

- **Blood pressure.** In this cycle NHANES moved from mercury auscultation to an automated oscillometric device. A trained examiner takes three readings, usually on the right arm (931 of 1,009 children), with a cuff sized to the child's arm circumference.
  - Readings vary noticeably within a child: the average within-child SD of systolic BP across the three readings is 3.8 mm Hg. The first reading is on average 0.6 mm Hg higher than the third.
  - Averaging the readings therefore reduces measurement error in the outcome.
- **Exposure.** `SMD460` measures **living with a smoker**, not smoking inside the home. The same file also records `SMD470` (the number of people who smoke *inside* the home), which is a closer proxy for actual SHS. The exposure we use follows the paper. Of the 317 exposed children, 198 live with one smoker and 119 with two or more.
- **Age range.** NHANES measures BP from age 8, so the sample is limited to ages 8–11, the same as the paper.

## 3.3 Cleaning and sample construction

![Figure 3.1. Analytic sample construction.](figures/fig3_1_sample_flow.png)

*Interpretation of Figure 3.1.* Each box is a stage of sample construction, and the grey text gives the number of participants dropped at that step.

- **Age restriction (13,053 dropped).** This is by far the largest cut. It reflects the study design (BP is measured only from age 8), not data loss.
- **Data-quality exclusions (238 dropped).** Missing BP (195) and missing household smoking status (43) remove 19% of the eligible 8–11-year-olds. That share is large enough that the complete-case assumption matters; Figure 3.5B shows who these children are.
- **Match with the paper.** The final n of 1,009 matches the paper's analytic sample exactly. This confirms that our cleaning replicates theirs.

The cleaning steps in `scripts/01_load_clean_data.qmd` reproduce the paper's sample flow (their Figure S1) exactly:

1. **Keep MEC-examined participants** (`WTMECPRP > 0`): 15,560 → 14,300. Interview-only participants have no BP data.
2. **Restrict to ages 8–11**: → 1,247.
3. **Average the BP readings.** 978 analytic children (96.9%) have all three readings, 20 have two, and 11 have one. We average whatever readings exist, as the paper does.
4. **Drop children with no valid BP reading**: 195 dropped → 1,052.
5. **Drop children with missing `SMD460`**: 43 dropped → **1,009**.
6. **Keep missing PIR as its own category.** 71 analytic children (7.0%) have no `INDFMPIR`. Following the paper, they form an "unknown" poverty category rather than being dropped. The final dataset has **no missing values**.
7. **Range checks.** SBP runs from 72 to 142 mm Hg and DBP from 41 to 122 mm Hg. A DBP of 122 is implausible for a child and is probably a device artifact. We keep it, as the paper does. One observation has little influence on means of about 60 with n = 1,009.

**Who is excluded?** The complete-case restriction drops 238 of the 1,247 eligible children (19%). These children are not a random subset of the eligible sample (Figure 3.5B):

| Characteristic | Excluded | Analytic sample |
|---|---|---|
| Male | 57% | 49% |
| Non-Hispanic Black | 34% | 27% |
| Missing PIR | 29% | 7% |
| Exposed, among those with known smoking status | 35% | 31% |
| Mean age (years) | 9.3 | 9.6 |

If the reason a child's BP is missing is related to their potential BP, the complete-case PATE is biased. We revisit this in Section 4.5.

**Survey design object.** All weighted estimates use the following design object:

```r
svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~WTMECPRP, nest = TRUE)
```

Strictly, domain estimation for 8–11-year-olds should use `subset()` on the full-sample design. Point estimates are identical either way, and standard errors change little because every stratum still contains sampled children.

## 3.4 Summary statistics of key variables

**Table 1. Descriptive characteristics, NHANES 2017–March 2020, MEC participants aged 8–11 (n = 1,009). Replication of the paper's Table 3.**

| Characteristic | Unweighted mean (SE) or % | Survey-weighted mean (SE) or % | Paper (unweighted / weighted) |
|---|---|---|---|
| Average SBP (mm Hg) | 100.43 (0.28) | 100.10 (0.39) | 100 (0.28) / 100 (0.39) |
| Average DBP (mm Hg) | 59.84 (0.24) | 59.25 (0.29) | 60 (0.24) / 59 (0.29) |
| Age (years) | 9.55 (0.04) | 9.57 (0.05) | 9.55 / 9.57 |
| **Household SHS exposure** | **31.4%** | **24.7%** | 31.4 / 24.7 |
| Female | 51.1% | 50.6% | 51.1 / 50.6 |
| Mexican American | 17.3% | 17.0% | 17.3 / 17.0 |
| Other Hispanic | 9.7% | 9.4% | 9.7 / 9.4 |
| Non-Hispanic White | 28.9% | 48.7% | 28.9 / 48.7 |
| Non-Hispanic Black | 26.8% | 13.4% | 26.8 / 13.4 |
| Other / multiracial | 17.2% | 11.5% | 17.2 / 11.5 |
| Below poverty (PIR < 1.3) | 37.3% | 27.1% | 37.3 / 27.1 |
| Near poverty (1.3–3.5) | 34.9% | 32.8% | 34.9 / 32.8 |
| Above poverty (PIR > 3.5) | 20.8% | 34.6% | 20.8 / 35.6* |
| Poverty unknown | 7.0% | 5.4% | not reported |

\*Every cell matches the paper to its reported precision except this one. The paper's weighted poverty shares add up to more than 100% once the unknown group is counted, so 35.6 is very likely a typo for 34.6.

**Distribution of the outcomes.**

| | Mean | SD | 5th pct | 25th | Median | 75th | 95th |
|---|---|---|---|---|---|---|---|
| SBP (mm Hg) | 100.4 | 8.8 | 86 | 94 | 100 | 106 | 115 |
| DBP (mm Hg) | 59.8 | 7.7 | 49 | 55 | 59 | 64 | 73 |

![Figure 3.2. Survey-weighted BP distributions by exposure.](figures/fig3_2_bp_distributions.png)

*Interpretation of Figure 3.2.* The curves are survey-weighted density estimates of average BP. Blue is unexposed children, orange is children living with a smoker, and the dashed lines mark each group's weighted mean.

- **Shape.** Both outcomes are close to bell-shaped. DBP is centered near 59 mm Hg with a thin right tail (one implausible value at 122). SBP is centered near 100 mm Hg.
- **Overlap.** For both outcomes the two curves nearly coincide.
  - The exposed curve is shifted right by about 1 mm Hg for DBP and 0.5 mm Hg for SBP, a small fraction of the 8–9 mm Hg spread of each outcome.
  - For DBP, exposed children have slightly more mass between 65 and 75 mm Hg.
- **What this tells us.** Before any adjustment, household SHS is associated with at most a very small shift in BP. The causal analysis needs to find out whether that shift survives confounding adjustment. Because these comparisons are unadjusted, they mix any effect of SHS with differences in income and race between the groups.

- Both outcomes are roughly symmetric and unimodal. DBP has a slight right tail.
- SBP and DBP are moderately correlated (r = 0.68). They are related but distinct outcomes, which is why the paper analyzes them separately.
- The exposed and unexposed distributions almost coincide (Figure 3.2). Weighted mean SBP is 100.5 mm Hg in exposed children and 100.0 in unexposed children; weighted mean DBP is 60.0 and 59.0. Raw differences are therefore at most about 1 mm Hg, roughly 0.1 SD. This sets expectations: any causal effect is likely to be small.

![Figure 3.3. Survey-weighted mean BP by age and exposure.](figures/fig3_3_bp_by_age.png)

*Interpretation of Figure 3.3.* Points are survey-weighted mean BP at each year of age, with 95% CIs. Exposure groups are slightly offset so the intervals don't overlap visually.

- **Age trend.** SBP rises almost linearly with age, about 1.7 mm Hg per year, from about 97.5 to about 102.5 mm Hg. DBP is flatter, staying between 58 and 62 mm Hg. This confirms that age is a strong predictor of the outcome, especially for SBP, so it belongs in the outcome model.
- **No consistent exposure gap.**
  - For SBP, the two lines nearly track each other at every age.
  - For DBP, exposed children have higher means at ages 10 and 11 but slightly lower means at age 8. Every interval overlaps.
- **What this tells us.** There is no visible exposure-by-age interaction, which supports the paper's choice of a no-interaction outcome model in age. The wide orange intervals at ages 10–11 reflect how few exposed children are in each age cell; small cells make any subgroup claim unreliable.

- **BP rises with age.**
  - Mean SBP rises steadily from 98.1 mm Hg at age 8 to 102.5 at age 11. DBP rises more slowly, from 59.1 to 60.7.
  - Boys have slightly higher SBP than girls (101.2 vs 99.7 mm Hg).
  - Age and sex are therefore real predictors of the outcome. Adjusting for them improves precision even where they confound only weakly.
- **No consistent exposure gap by age.** Within each age, the exposed–unexposed gap is small and changes sign, and every confidence interval overlaps (Figure 3.3).

**Sample versus population.**

![Figure 3.4. Unweighted vs. survey-weighted composition.](figures/fig3_4_sample_vs_population.png)

*Interpretation of Figure 3.4.* For each category, the blue dot is its share of the raw sample and the orange dot its share of U.S. children after applying the MEC weights. A longer grey line means the raw sample misrepresents that group more.

- **Large gaps where NHANES oversamples.**
  - Non-Hispanic Black children are about twice as common in the sample as in the population (26.8% vs 13.4%).
  - Non-Hispanic White children are under-represented (28.9% vs 48.7%).
  - Low-income children are over-represented (37.3% vs 27.1% below poverty).
- **Small gaps elsewhere.** Sex and the two Hispanic groups barely move.
- **Exposure prevalence.** Because exposure is concentrated in the oversampled groups, the share exposed drops from 31.4% in the sample to 24.7% in the population.
- **What this tells us.** If the effect of SHS differs across these groups, the unweighted (sample) ATE and the population ATE will differ. This is the core argument for using survey weights when the PATE is the target.

![Figure 3.5. Survey weights by race/ethnicity (A) and included vs. excluded children (B).](figures/fig3_5_weights_and_exclusions.png)

*Interpretation of Figure 3.5.*

**Panel A** shows the distribution of MEC exam weights by race/ethnicity on a log scale.

- The median non-Hispanic White child represents about 18,000 U.S. children, while the median non-Hispanic Black child represents about 6,000. This is the mechanical counterpart of the oversampling in Figure 3.4.
- Weights within groups are also very dispersed, spanning more than an order of magnitude, with a few children above 100,000. Highly unequal weights reduce the effective sample size, to about 506 here, which is why weighted estimates are less precise.

**Panel B** compares the 1,009 analytic children with the 238 eligible children who were excluded for missing BP or smoking status.

- Excluded children are much more often missing income data (29% vs 7%), more often non-Hispanic Black (34% vs 27%), less often female (43% vs 51%), and somewhat more often exposed when their status is known (35% vs 31%).
- Missingness is therefore not completely at random. It is related to the confounders, and possibly to exposure. Complete-case analysis is valid only if the missingness is unrelated to BP after conditioning on these variables, which we cannot verify. This motivates the missing-data limitation in Section 4.5.

- **Weighting changes the composition substantially** (Figure 3.4):
  - Non-Hispanic Black children are 26.8% of the sample but 13.4% of the population.
  - Non-Hispanic White children are 28.9% of the sample but 48.7% of the population.
  - Children above the poverty line go from 20.8% to 34.6%.
- **How the weights produce this** (Figure 3.5A): the mean weight of a non-Hispanic White child is 23,374, versus 6,936 for a non-Hispanic Black child. Each non-Hispanic White child in the sample stands for about 3.4 times as many U.S. children.
- **Cost in precision.** The weights span a 68-fold range. The Kish design effect from unequal weighting is about 2.0, so the effective sample size is about 506, half of n. This is why every weighted standard error in Table 1 is larger than its unweighted counterpart.
- **Weighting barely moves the outcome means** (by less than 0.6 mm Hg) but **moves exposure prevalence a lot**, from 31.4% to 24.7%. Exposure is strongly tied to the oversampling variables (income, race), so the sample over-represents exposed children.

**Exposure is confounded by income.**

![Figure 3.6. Survey-weighted SHS prevalence by confounder.](figures/fig3_6_exposure_by_confounder.png)

*Interpretation of Figure 3.6.* Each point is the survey-weighted share of children living with a smoker within a category, with 95% CIs. The dashed line is the overall prevalence of 24.7%.

- **Poverty: a steep gradient.** Prevalence falls from 41% among children below the poverty line to 29% near poverty and 9% above poverty. The CIs for the lowest- and highest-income groups do not overlap.
- **Race/ethnicity and sex: weaker patterns.** Prevalence is highest among non-Hispanic Black children (30%) and lowest among Other Hispanic children (16%). Boys are exposed somewhat more often than girls (28% vs 22%). All of these intervals overlap the overall line.
- **What this tells us.** Income is plausibly also related to BP, so poverty is the dominant confounder. A naive comparison of exposed and unexposed children partly compares poor and non-poor children. These are exactly the imbalances the propensity score must remove, which Figure 4.4 checks.

| Group | Exposed | Unexposed |
|---|---|---|
| Below poverty | 50.8% | 31.1% |
| Above poverty | 8.2% | 26.6% |
| Male | 54.9% | 46.1% |
| Non-Hispanic Black | 31.9% | 24.4% |

*Unweighted shares within each exposure group.*

- **Income gradient.** Household smoking falls steeply with income (Figure 3.6). Weighted prevalence is 41.0% below the poverty line, 28.9% near poverty, and 9.5% above it, more than a four-fold difference.
- **Race and sex.** Differences by race/ethnicity are smaller, from 15.6% for Other Hispanic to 29.9% for non-Hispanic Black. Boys are somewhat more often exposed than girls (27.9% vs 21.6%).
- **Why this matters for identification.** Income is plausibly also related to BP, through diet, stress, and neighborhood. Poverty is therefore the key confounder, and a naive exposed-versus-unexposed comparison is not interpretable causally. Section 4.5 quantifies this imbalance as standardized mean differences.

---

# 4. Replication

## 4.1 Identification strategy and why

**Estimand.** Following the paper, the target is the **population average treatment effect (PATE)** of household SHS exposure on BP among U.S. non-institutionalized children aged 8–11:

$$
\tau_{\text{PATE}} = E_{\mathcal{P}}\big[Y(1) - Y(0)\big],
$$

Here $Y(a)$ is a child's potential BP if their household SHS status were set to $a$, and $\mathcal{P}$ is the target population, not the NHANES sample. We also report the sample ATE,

$$
\tau_{\text{SATE}} = \frac{1}{n}\sum_i \big[Y_i(1) - Y_i(0)\big],
$$

to show how much weighting matters.

**Strategy: selection on observables, plus survey weighting.**

- *Why selection on observables.* SHS exposure cannot be randomized. A single cross-section offers no instrument, discontinuity, or panel structure. The paper therefore identifies the effect by **conditional exchangeability given measured confounders $L$**.
- *The adjustment set.* $L$ is the back-door adjustment set from the DAG (Figure 4.1): age, sex, race/ethnicity, and poverty. These are common causes of $A$ and $Y$ and are not descendants of $A$.
- *What is left out.* Obesity is a plausible mediator, so it is deliberately not adjusted for, to avoid over-adjustment.
- *From sample to population.* A second, design-based step is needed. The NHANES weights $\omega_i \propto 1/P(S_i = 1 \mid \text{design})$ undo unequal selection.

![Figure 4.1. Assumed DAG.](figures/fig4_1_dag.png)

*Interpretation of Figure 4.1.* The DAG encodes the paper's causal assumptions.

- **Back-door paths.** The confounders L (age, sex, race/ethnicity, poverty) cause both household SHS (A) and BP (Y). This creates a non-causal back-door path A ← L → Y, which adjusting for L blocks.
- **Mediation.** Obesity is drawn as a mediator (A → obesity → Y, dashed). Adjusting for it would remove part of the effect we want to estimate, so it is deliberately left out.
- **What the DAG asserts by omission.** Leaving arrows out is also an assumption: the DAG claims there is no unmeasured common cause of A and Y. For example, parental stress or parental hypertension does not appear. If such a variable exists, the back-door criterion fails, and exchangeability given L does not hold. Section 4.5 discusses why this is the most fragile assumption.

Combining the two gives:

$$
\tau_{\text{PATE}} = E_{\mathcal{P}}\Big[\,E[Y \mid A=1, L] - E[Y \mid A=0, L]\,\Big]
= \frac{\sum_{i \in S} \omega_i \big(\mu_1(L_i) - \mu_0(L_i)\big)}{\sum_{i\in S}\omega_i},
\qquad \mu_a(l) = E[Y \mid A = a, L = l].
$$

Equivalently, in propensity-score form,

$$
\tau_{\text{PATE}} = E_{\mathcal{P}}\left[\frac{AY}{\pi(L)} - \frac{(1-A)Y}{1-\pi(L)}\right], \qquad \pi(L) = P(A = 1 \mid L).
$$

We estimate $\tau_{\text{PATE}}$ with the paper's three estimators, each with and without survey weights:

1. **IPTW.** Fit a logistic propensity score and weight each child by $1/\hat\pi$ if exposed or $1/(1-\hat\pi)$ if unexposed. For the PATE, multiply these weights by $\omega_i$. This models only the treatment mechanism.
2. **G-computation (standardization).** Fit a linear outcome model $\hat\mu_a(L)$, predict every child's outcome under $a = 1$ and $a = 0$, and take the (weighted) average of the differences. This models only the outcome mechanism.
3. **TMLE.** Combine both models through a targeting step. It is doubly robust: it is consistent if either model is correctly specified.

**Why this approach.**

- With observational, cross-sectional survey data, selection on observables is the only feasible design.
- Using estimators that rely on different models (treatment, outcome, or both) shows how sensitive the conclusions are to modeling choices.
- Adding survey weights changes the estimand from the SATE to the PATE, which is the quantity relevant to public-health policy.

## 4.2 Assumptions

| Assumption | In words | In math |
|---|---|---|
| **Consistency** | A child's observed BP equals their potential BP under the exposure they actually had. "Living with a smoker" is a single well-defined treatment. | $Y_i = A_i Y_i(1) + (1-A_i) Y_i(0)$ |
| **No interference** (with consistency, this makes up SUTVA) | Smoking in one household does not change BP of children in another household. | $Y_i(a_1,\dots,a_n) = Y_i(a_i)$ |
| **Conditional exchangeability** (no unmeasured confounding) | Among children with the same age, sex, race/ethnicity, and poverty level, exposure is as good as random with respect to potential BP. | $\{Y(1), Y(0)\} \perp\!\!\!\perp A \mid L$ |
| **Positivity** (overlap) | Every covariate pattern has a non-zero chance of being exposed and of being unexposed. | $0 < \pi(l) = P(A=1 \mid L=l) < 1$ for all $l$ with $f(l) > 0$ |
| **Correct model specification** | The propensity model is correct (for IPTW), the outcome model is correct (for g-computation), or at least one of the two is correct (for TMLE/AIPW). | e.g. $\text{logit}\,\pi(L) = L^\top\gamma$; $\;\mu_a(L) = \beta_0 + \beta_1 a + L^\top\beta_2$ |
| **Ignorable sampling, correct weights** (needed for the PATE) | Given the design, selection into the analytic sample, including the 238 dropped children, is unrelated to potential outcomes, and the weights correctly reproduce the population. | $S \perp\!\!\!\perp \{Y(1), Y(0)\} \mid (L, \text{design})$, with $\omega_i \propto 1/P(S_i=1 \mid \cdot)$ and $P(S=1\mid\cdot)>0$ |

Under consistency, exchangeability, and positivity,

$$
E[Y(a)] = E\big[E[Y \mid A=a, L]\big] = E\!\left[\frac{\mathbb{1}(A=a)\,Y}{P(A=a\mid L)}\right],
$$

which is exactly what g-computation and IPTW estimate, respectively.

## 4.3 Main results (replication)

The scripts are `02_causal_analysis.qmd`, and `04_figures.qmd`, which re-estimates everything shown in the figures.

**Model specification.** As in the paper, the treatment and outcome models are identical across methods:

- Treatment model: $A \sim$ sex + age (factor) + race/ethnicity + poverty category.
- Outcome model: $Y \sim A$ + the same covariates.

**Units.** Estimates are mean differences in mm Hg, exposed minus unexposed.

**Confidence intervals.**

- Regression and IPTW: design-based (sandwich) intervals from `svyglm`.
- G-computation: 1,000-draw nonparametric bootstrap, percentile intervals. The paper used 10,000 draws.
- TMLE: influence-curve intervals from the `tmle` package.

**Table 2. Estimated effect of household SHS exposure on children's BP (mm Hg).**

| Estimator | Survey weights | DBP: estimate [95% CI] | SBP: estimate [95% CI] |
|---|---|---|---|
| Naive regression | No | 0.26 [−0.77, 1.29] | 0.14 [−1.04, 1.31] |
| Regression, weights only | Yes | 0.95 [−0.55, 2.45] | 0.52 [−1.55, 2.60] |
| Regression, confounders only | No | 0.12 [−0.95, 1.20] | −0.54 [−1.75, 0.67] |
| Regression, confounders + weights | Yes | 0.53 [−1.06, 2.11] | −0.20 [−2.23, 1.83] |
| IPTW | No | 0.14 [−1.03, 1.32] | −0.68 [−1.99, 0.63] |
| **IPTW** | **Yes** | **0.69 [−1.01, 2.39]** | **−0.25 [−2.50, 2.01]** |
| G-computation | No | 0.12 [−0.92, 1.24] | −0.54 [−1.73, 0.64] |
| **G-computation** | **Yes** | **0.53 [−0.87, 1.80]** | **−0.20 [−1.80, 1.40]** |
| TMLE | No | 0.09 [−1.08, 1.26] | −0.69 [−1.97, 0.58] |
| **TMLE** | **Yes** | **0.53 [−0.88, 1.94]** | **−0.45 [−2.04, 1.15]** |

*Note.*

- The bolded rows are the PATE estimators, which account for both confounding and sampling.
- The unweighted IPTW interval uses a robust (sandwich) standard error. The `glm()` interval in `02_causal_analysis.qmd`, [−0.81, 1.10] for DBP, treats the IPTW weights as fixed frequency weights and is too narrow.
- [**TODO:** check each row against the paper's Table S3 and add a "paper" column.]

![Figure 4.2. All estimators, with and without survey weights (replicates the paper's Figure 2).](figures/fig4_2_main_forest.png)

*Interpretation of Figure 4.2.* Each row is an estimator. Blue rows ignore the survey weights (SATE) and orange rows use them (PATE). Points are effect estimates in mm Hg (exposed − unexposed), bars are 95% CIs, and the dashed line marks no effect.

1. **Every interval crosses zero.** No estimator, weighted or not, finds a statistically significant effect on either outcome.
2. **Weighting shifts the estimates.** Within every method, the orange point sits to the right of the blue point. For DBP, the estimates move from about 0.1 to about 0.5–0.7 mm Hg. For SBP, they move from about −0.6 toward zero. The sample and population effects therefore differ.
3. **Weighting widens the intervals.** Every orange bar is longer than its blue counterpart, because the weights reduce the effective sample size and the design accounts for clustering.
4. **The estimators agree, but differ in precision.** Among the weighted causal estimators, IPTW has the widest bars. G-computation and TMLE are narrower and nearly identical.
5. **Confounding adjustment matters for SBP.** The unadjusted regression rows differ noticeably from the adjusted ones. The naive SBP estimate is slightly positive, but the adjusted estimates are negative or near zero.

This reproduces the patterns in the paper's Figure 2.

**Interpretation.**

- **The qualitative findings replicate.**
  - *DBP.* The three PATE estimators agree closely: exposed children have 0.53–0.69 mm Hg higher DBP. This is the "small effect" the paper describes, about 0.07 SD.
  - *SBP.* The PATE estimates are close to zero, from −0.20 to −0.45 mm Hg.
  - *Uncertainty.* Every 95% CI includes 0. As the authors conclude, the data cannot distinguish a small effect from no effect.
- **Weights change the point estimates.** Within each method, adding survey weights moves the DBP estimate from about 0.1 to about 0.5–0.7 mm Hg, and the SBP estimate from about −0.6 to between −0.2 and −0.45. The SATE and the PATE differ, which suggests the effect varies across the oversampled subgroups (Section 4.4).
- **Weights widen the intervals.** Every weighted CI is roughly 20–70% wider than its unweighted counterpart. This reflects the design effect of about 2 and the clustering of children within PSUs. The unweighted intervals are not "more efficient"; they understate uncertainty about the population quantity.
- **Efficiency ranking.** CI widths with survey weights:

  | Estimator | DBP CI width | SBP CI width |
  |---|---|---|
  | IPTW | 3.40 | 4.51 |
  | TMLE | 2.82 | 3.19 |
  | G-computation | 2.67 | 3.20 |

  - IPTW is clearly the least precise, as the paper found.
  - G-computation is narrowest for DBP. For SBP, g-computation and TMLE are tied.
  - Why IPTW is so imprecise: multiplying the survey weights by the IPTW weights makes the weights very unequal. The largest combined weight is 22.7 times the mean, and the Kish effective sample size falls from 1,009 to 341 (Figure 4.5B). G-computation applies the survey weights only when averaging predictions, so it avoids this inflation.
- **Collapsibility.** The outcome model is linear with no treatment-by-covariate interactions. The conditional regression coefficient and the marginal g-computation estimate are therefore identical (0.53 and −0.20), which is the collapsibility point in the paper's Section 2.6.6.

## 4.4 Robustness checks

The paper reports no formal robustness analysis beyond comparing estimators, so we add our own (`scripts/archive/03_causal_analysis_aipw.qmd`, `04_figures.qmd`).

**Table 3. Robustness of the PATE estimates (mm Hg).**

| Check | DBP | SBP | What it tests |
|---|---|---|---|
| Main: g-computation, survey-weighted | 0.53 [−0.87, 1.80] | −0.20 [−1.80, 1.40] | Reference |
| AIPW, survey-weighted (logistic PS, linear outcome; bootstrap CI) | 0.57 [−0.82, 1.93] | −0.40 [−1.91, 1.22] | Doubly robust estimator |
| AIPW, survey-weighted, random-forest outcome model | 0.87 | −0.21 | Linearity and additivity of the outcome model |
| Survey-weighted IPTW, weights truncated at the 1st/99th percentile | 0.76 [−0.90, 2.41] | −0.10 [−2.34, 2.15] | Influence of extreme weights |
| Survey-weighted g-computation with an $A \times$ poverty interaction | 0.83 (interaction $p = 0.10$) | −0.19 (interaction $p = 0.80$) | Effect modification by income |
| E-value for the AIPW point estimate | 1.34 | 1.25 | Strength of unmeasured confounding needed to explain the estimate away |

[**TODO:** if you report the gradient-boosting propensity rows from `scripts/archive/03_causal_analysis_aipw.qmd`, paste them from your knitted output. `xgboost` was not installed where I checked the numbers.]

![Figure 4.3. Robustness checks.](figures/fig4_3_robustness.png)

*Interpretation of Figure 4.3.* The square is the main estimate (survey-weighted g-computation). The circles are alternative specifications, all estimating the PATE. Rows without bars are point estimates only.

- **SBP.** All alternatives cluster between −0.4 and −0.1 mm Hg, tightly around the main estimate.
- **DBP.** The alternatives range from 0.57 to 0.87 mm Hg. They are all a bit above the main estimate of 0.53, but all lie well inside its confidence interval.
- **Which specifications move DBP most.** The two largest DBP estimates come from the random-forest outcome model (0.87) and the exposure × poverty interaction (0.83). Both relax the assumption of a constant additive effect. This hints, without strong evidence, that the DBP effect varies across income groups.
- **What this tells us.** Truncating extreme weights and switching to a doubly robust estimator change little. The substantive conclusion (a small positive DBP point estimate, SBP near zero, and no statistically significant effect) is not an artifact of one modeling choice.

**Takeaways.**

- **Doubly robust estimates agree.** The AIPW estimates are within 0.2 mm Hg of g-computation and TMLE, so the conclusions do not hinge on a single nuisance model.
- **A flexible outcome model raises the DBP estimate but changes no conclusion.** Replacing the linear outcome model with a random forest raises DBP to 0.87 mm Hg and leaves SBP unchanged. The DBP estimate stays well inside the main CI, so the substantive conclusion does not change. The shift does hint that the additive linear model misses some structure, consistent with the next point.
- **Truncating extreme weights changes little.** It moves the IPTW PATE by about 0.1 mm Hg, so a few influential observations are not driving the result.
- **The effect may differ by income.** Allowing an exposure-by-poverty interaction raises the DBP PATE to 0.83 mm Hg. The interaction is not significant ($p = 0.10$), but it suggests the effect may differ by income. That would explain why the SATE, which over-represents poor children, differs from the PATE.
- **Little unmeasured confounding would explain the estimates away.** The E-values are about 1.3, and because every CI contains 0, the E-value for the confidence bound is 1. The small DBP effect is fragile, which supports the paper's cautious, null-leaning conclusion.

## 4.5 Appraising the assumptions

**Balance (exchangeability on measured covariates).**

![Figure 4.4. Love plot of standardized mean differences.](figures/fig4_4_love_plot.png)

*Interpretation of Figure 4.4.* Each row is a covariate indicator. The x-axis is the standardized mean difference (SMD) between exposed and unexposed children, and the shaded band is the conventional |SMD| < 0.1 threshold for good balance.

- **Unadjusted (grey circles).** Several covariates fall outside the band. The worst is above-poverty (−0.50), with Other Hispanic, female, and non-Hispanic Black around ±0.17–0.19.
- **Survey weights alone (yellow triangles) do not fix this.** The above-poverty SMD gets worse (−0.77), because the weights restore the high-income, rarely exposed children to their population share. Weighting for representativeness does not adjust for confounding.
- **After IPTW (blue) and survey × IPTW (orange).** Every covariate moves inside the band. The largest remaining imbalance is −0.094, for above-poverty under the combined weights.
- **What this tells us.** The propensity model successfully balances the measured confounders, which supports exchangeability on the observed L. It says nothing about unmeasured confounders.

**Table 4. Covariate balance (standardized mean differences, exposed − unexposed).**

| Covariate | Raw | Survey-weighted only | IPTW | Survey × IPTW |
|---|---|---|---|---|
| Female | −0.176 | −0.169 | −0.016 | −0.044 |
| Age (years) | 0.077 | 0.042 | 0.020 | 0.070 |
| Other Hispanic | −0.193 | −0.165 | −0.021 | −0.008 |
| Non-Hispanic White | 0.083 | 0.050 | 0.000 | −0.030 |
| Non-Hispanic Black | 0.166 | 0.084 | 0.006 | 0.036 |
| Other / multiracial | 0.052 | 0.026 | −0.056 | −0.038 |
| Near poverty | 0.042 | 0.154 | 0.013 | 0.051 |
| **Above poverty** | **−0.500** | **−0.770** | −0.022 | −0.094 |
| Poverty unknown | −0.137 | −0.115 | 0.014 | 0.025 |

*Reference categories: male, Mexican American, below poverty.*

- **Before adjustment, imbalance is substantial.** The largest SMD is for being above the poverty line ($-0.50$). Survey weighting alone makes it worse ($-0.77$), because it restores the many high-income, rarely exposed children to their population share. Weighting for representativeness is not the same as adjusting for confounding.
- **After weighting, the covariates are balanced.**
  - IPTW alone brings every SMD below 0.06 in absolute value.
  - The combined survey × IPTW weights bring every SMD below 0.1; the largest is $-0.094$, for above poverty.
  - The propensity model therefore balances the measured confounders.

**Overlap and positivity.**

![Figure 4.5. Propensity-score overlap (A) and weight distributions (B).](figures/fig4_5_overlap_and_weights.png)

*Interpretation of Figure 4.5.*

**Panel A** shows histograms of the estimated propensity score, the probability of exposure given L, by exposure group.

- **Overlap.** The two groups overlap over the whole observed range, about 0.03–0.64. No score is near 0 or 1, so there is no structural positivity violation.
- **Separation.** Exposed children (orange) are concentrated at higher scores (0.4–0.65), and unexposed children (blue) at lower scores (0.1–0.25). This separation is the confounding the weights correct.
- **Thinnest overlap.** The region below about 0.1 contains mostly high-income, unexposed children and very few exposed ones. The few exposed children there receive large IPTW weights.

**Panel B** shows the distribution of each weight type, divided by its mean, on a log scale.

- **IPTW alone** is fairly concentrated (ESS = 660, max = 9.4 × mean).
- **Survey weights alone** are more dispersed (ESS = 506).
- **Combined survey × IPTW weights** are the most dispersed (ESS = 341, max = 22.7 × mean). The PATE estimate from IPTW effectively rests on about a third of the sample.

This is why weighted IPTW has the widest confidence intervals in Figure 4.2. G-computation avoids multiplying the two sets of weights, which explains its better precision.

| Propensity model | Exposed | Unexposed |
|---|---|---|
| Unweighted logistic | 0.053–0.628 | 0.029–0.628 |
| Survey-weighted logistic | 0.043–0.639 | 0.020–0.639 |

- **No structural positivity violation, which agrees with the paper.**
  - No propensity score is near 0 or 1, and the two groups' distributions overlap across the observed range (Figure 4.5A).
  - The largest unweighted IPTW weight is 18.8. The mean weight is 2.0, which matches its theoretical value of 2.
- **Overlap is thinnest at low propensity scores.** These are higher-income children, few of whom are exposed.
- **Practical concern.** The combined survey × IPTW weights cut the effective sample size to 341 (Figure 4.5B). This makes the weighted IPTW and TMLE estimators imprecise, but not biased.

**Unmeasured confounding.** This is the weakest assumption. The adjustment set has only four demographic variables. Plausible omitted common causes of household smoking and child BP include:

- parental education and occupation, beyond the poverty ratio;
- parental hypertension, through shared genes or lifestyle;
- diet and sodium intake, physical activity, and sleep;
- neighborhood deprivation and air pollution;
- parental stress, the paper's own example.

Most of these would raise both household smoking and BP, so omitting them likely biases the estimates **upward**. The true effect may be even smaller. Balance on $L$ says nothing about these variables. The E-value of about 1.3 shows that a modest confounder would be enough to explain the point estimate away.

**Consistency.** The exposure, "someone in the household smokes tobacco", bundles many versions of SHS:

- one occasional smoker versus several heavy smokers;
- smoking outdoors versus indoors;
- small versus large homes, and differences in ventilation.

Because `SMD460` counts smokers anywhere, many "exposed" children may get little actual SHS. Exposure is also self-reported, so it is probably under-reported. Non-differential misclassification of this kind would bias estimates **toward zero**.

Natural extensions that would sharpen the treatment definition:

- redefine $A$ using `SMD470` (smokers inside the home);
- compare 1 with 2+ smokers as a dose-response check;
- use serum cotinine, a biomarker NHANES also measures.

**Model specification and mediators.**

- **Flexible covariates.** Age enters as a factor and poverty as four categories, so the parametric models are already fairly flexible.
- **Sensitivity to the outcome model.** The random-forest check suggests modest sensitivity of the DBP estimate. A no-interaction outcome model may understate effect variation across income levels.
- **Mediators left out on purpose.** Obesity and BMI are not adjusted for, because they plausibly lie on the SHS → BP path (Figure 4.1).

**Sampling and inference.**

- **Missing data.** The complete-case restriction drops 19% of eligible children. Those dropped are disproportionately male, non-Hispanic Black, and missing income (Figure 3.5B). If missingness relates to potential BP, the PATE is biased. Multiple imputation under MAR is a natural extension.
- **Bootstrap design.** Like the paper, our g-computation bootstrap resamples children i.i.d. and ignores clustering within PSUs. A design-respecting bootstrap (Rao–Wu rescaling or replicate weights) would be more appropriate.
- **Design degrees of freedom.** With 49 PSUs in 24 strata, design-based variance estimates rest on only about 25 degrees of freedom, which limits their precision.

## 4.6 Figure index

| Figure | File | Supports |
|---|---|---|
| 3.1 Sample flow | `figures/fig3_1_sample_flow.png` | §3.3 cleaning |
| 3.2 BP distributions by exposure | `figures/fig3_2_bp_distributions.png` | §3.4 outcomes; raw gaps are small |
| 3.3 BP by age and exposure | `figures/fig3_3_bp_by_age.png` | §3.4 age as a predictor |
| 3.4 Sample vs. population composition | `figures/fig3_4_sample_vs_population.png` | §3.4 why weights matter |
| 3.5 Weights by race; who is excluded | `figures/fig3_5_weights_and_exclusions.png` | §3.3–3.4 design and missing data |
| 3.6 SHS prevalence by confounder | `figures/fig3_6_exposure_by_confounder.png` | §3.4 confounding by income |
| 4.1 DAG | `figures/fig4_1_dag.png` | §4.1 adjustment set |
| 4.2 Main forest plot | `figures/fig4_2_main_forest.png` | §4.3 main results |
| 4.3 Robustness forest plot | `figures/fig4_3_robustness.png` | §4.4 robustness |
| 4.4 Love plot | `figures/fig4_4_love_plot.png` | §4.5 balance |
| 4.5 Propensity overlap and weights | `figures/fig4_5_overlap_and_weights.png` | §4.5 positivity; IPTW inefficiency |
