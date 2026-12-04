# STAT 156 paper

`paper.pdf` is the typeset report. `paper.tex` is the editable LaTeX source. It uses the standard `article` class, so it does not need `bio.cls` or `biorefs.bst`.

The main report covers the abstract, contribution statement, introduction, data and replicated summary statistics, identification assumptions, IPTW replication, balance and overlap diagnostics, weight-capping robustness check, the 48-specification AIPW re-analysis, discussion and conclusion, software, acknowledgments, and references. Appendices contain all 48 estimates and the analysis and cleaning code.

The contribution statement identifies both coauthors without inventing a division of work. Add individual contributions if you want a more specific statement. The rubric otherwise assumes equal contributions.

## Results and scope

All results in the paper use the current `scripts/03_causal_analysis_reanalysis.qmd` specifications and 500 bootstrap draws. No original analysis files were modified. The numerical replication is of the supplied IPTW code and reference regressions; exact agreement with published supplementary Table S3 has not been verified. The paper states this explicitly. It does not claim to replicate every original g-computation or TMLE interval.

The complete results are in `results_48.csv` and `results_48.rds`. The 24,000 bootstrap estimates are in `bootstrap_48.rds`. Session details are in `session_info.txt`. The independent table/figure builders are included as R scripts.

## Build the PDF

From the project root:

```sh
cd report
pdflatex -interaction=nonstopmode -halt-on-error paper.tex
pdflatex -interaction=nonstopmode -halt-on-error paper.tex
```

Keep `paper_assets/`, `analysis_48.R`, and `cleaning.R` beside `paper.tex`.

## Reproduce the numerical analysis

The source archive includes the cleaned analytic dataset and copies of the relevant original Quarto files. With the required R packages installed, run from `scripts/`:

```sh
Rscript ../report/analysis_48.R
```

The raw-data cleaning file expects `P_DEMO.xpt`, `P_BPXO.xpt`, and `P_SMQFAM.xpt` in `data/`. Download the public NHANES files using the links in `scripts/01_load_clean_data.qmd` to rerun cleaning. Raw files are not included in this archive.

To regenerate paper tables and figures, run these from the project root, then rebuild the PDF:

```sh
Rscript report/build_paper_tables.R
Rscript report/build_grid_tables.R
Rscript report/build_balance_plot.R
```

The paper's AIPW intervals are percentile intervals from an individual-level bootstrap, which does not preserve the complex survey's cluster and stratum structure. IPTW uses its supplied model-based interval procedure. These limitations are discussed in the report.
