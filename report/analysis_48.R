# Run from the scripts directory: Rscript ../report/analysis_48.R
# Extracted from scripts/03_causal_analysis_reanalysis.qmd; no estimator changes.
library(dplyr)
library(tidyr)
library(survey)
library(rpart)
library(ggplot2)
library(knitr)

nhanesdat_clean <- readRDS("../data/nhanes_clean.rds")
set.seed(234)
B <- 500
trim_quantile <- 0.99

propensity_formulas <- list(
  "Paper logistic" = factor(smk_cat) ~ factor(RIAGENDR) + factor(RIDAGEYR) +
    factor(RIDRETH1) + factor(poverty_cat),
  "Interaction logistic" = factor(smk_cat) ~ factor(RIAGENDR) * factor(RIDAGEYR) +
    factor(RIDRETH1) + factor(RIAGENDR) * factor(poverty_cat)
)
outcomes <- c("Diastolic BP" = "avg_diastolic_bp", "Systolic BP" = "avg_systolic_bp")
keys <- c("propensity_model", "survey_weighting", "trimming", "outcome", "estimator")

analyze <- function(d, survey_weighted, bootstrap = FALSE) {
  d$analysis_weight <- if (survey_weighted) d$WTMECPRP else 1
  if (survey_weighted && !bootstrap) {
    nhanesDesign <- svydesign(
      id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~WTMECPRP,
      nest = TRUE, data = d
    )
  }
  exposed <- transform(d, smk_cat = 1)
  unexposed <- transform(d, smk_cat = 0)
  rows <- list()

  # Step 1: estimate propensity scores, as in the paper.
  for (ps_name in names(propensity_formulas)) {
    if (survey_weighted && !bootstrap) {
      mod_pred_A <- svyglm(propensity_formulas[[ps_name]],
                          family = quasibinomial(), design = nhanesDesign)
    } else {
      mod_pred_A <- glm(propensity_formulas[[ps_name]], family = quasibinomial(),
                       data = d, weights = analysis_weight / mean(analysis_weight))
    }
    p <- as.numeric(predict(mod_pred_A, newdata = d, type = "response"))
    if (!isTRUE(mod_pred_A$converged) || any(!is.finite(p) | p <= 0 | p >= 1)) {
      stop("Check propensity convergence and overlap: ", ps_name)
    }
    raw_iptw <- d$smk_cat / p + (1 - d$smk_cat) / (1 - p)

    # Step 2: fit each blood-pressure outcome.
    for (outcome_name in names(outcomes)) {
      outcome <- outcomes[[outcome_name]]
      outcome_formula <- reformulate(
        c("factor(smk_cat)", "factor(RIAGENDR)", "factor(RIDAGEYR)",
          "factor(RIDRETH1)", "factor(poverty_cat)"), response = outcome
      )
      if (survey_weighted && !bootstrap) {
        mod_linear <- svyglm(outcome_formula, family = gaussian(), design = nhanesDesign)
      } else {
        mod_linear <- glm(outcome_formula, family = gaussian(), data = d,
                          weights = analysis_weight / mean(analysis_weight))
      }
      mod_tree <- rpart(
        outcome_formula, data = d, weights = analysis_weight, method = "anova",
        control = rpart.control(maxdepth = 3, minbucket = 30, cp = 0.01, xval = 0)
      )
      m1 <- as.numeric(predict(mod_linear, exposed, type = "response"))
      m0 <- as.numeric(predict(mod_linear, unexposed, type = "response"))
      t1 <- as.numeric(predict(mod_tree, exposed))
      t0 <- as.numeric(predict(mod_tree, unexposed))
      a <- d$smk_cat
      y <- d[[outcome]]

      for (trimmed in c(FALSE, TRUE)) {
        d$iptw <- if (trimmed) {
          pmin(raw_iptw, quantile(raw_iptw, trim_quantile, names = FALSE))
        } else raw_iptw
        final_weight <- d$analysis_weight * d$iptw

        # Step 3: the paper's exposure-only IPTW outcome regression.
        model_se <- ci_lower <- ci_upper <- NA_real_
        if (!bootstrap) {
          iptw_formula <- reformulate("factor(smk_cat)", response = outcome)
          if (survey_weighted) {
            nhanesDesign_iptw <- svydesign(
              id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~WTMECPRP * iptw,
              nest = TRUE, data = d
            )
            mod_iptw <- svyglm(iptw_formula, design = nhanesDesign_iptw)
          } else {
            mod_iptw <- glm(iptw_formula, family = gaussian(), data = d, weights = iptw)
          }
          iptw <- unname(coef(mod_iptw)[2])
          model_se <- sqrt(vcov(mod_iptw)[2, 2])
          ci <- confint(mod_iptw)[2, ]
          ci_lower <- unname(ci[1])
          ci_upper <- unname(ci[2])
        } else {
          # Same coefficient, without fitting an unnecessary bootstrap regression.
          iptw <- weighted.mean(y[a == 1], final_weight[a == 1]) -
            weighted.mean(y[a == 0], final_weight[a == 0])
        }

        # Step 4: class-method extensions using the SAME propensity scores/weights.
        linear_aipw <- weighted.mean(
          m1 - m0 + d$iptw * (a * (y - m1) - (1 - a) * (y - m0)), d$analysis_weight
        )
        tree_aipw <- weighted.mean(
          t1 - t0 + d$iptw * (a * (y - t1) - (1 - a) * (y - t0)), d$analysis_weight
        )
        rows[[length(rows) + 1]] <- data.frame(
          propensity_model = ps_name,
          survey_weighting = if (survey_weighted) "On" else "Off",
          trimming = if (trimmed) "99th-percentile cap" else "None",
          outcome = outcome_name,
          estimator = c("Paper IPTW", "Linear AIPW", "Tree AIPW"),
          estimate = c(iptw, linear_aipw, tree_aipw),
          model_se = c(model_se, NA, NA),
          model_lower = c(ci_lower, NA, NA), model_upper = c(ci_upper, NA, NA),
          ess = sum(final_weight)^2 / sum(final_weight^2),
          n_capped = sum(d$iptw < raw_iptw)
        )
      }
    }
  }
  bind_rows(rows)
}

point_estimates <- bind_rows(analyze(nhanesdat_clean, FALSE), analyze(nhanesdat_clean, TRUE))
stopifnot(nrow(point_estimates) == 48L,
          nrow(distinct(point_estimates, across(all_of(keys)))) == 48L,
          all(is.finite(point_estimates$estimate)))

set.seed(789)
bootstrap_results <- bind_rows(lapply(seq_len(B), function(b) {
  if (b %% 100 == 0) message("Bootstrap replicate ", b, " / ", B)
  boot_data <- nhanesdat_clean[sample.int(nrow(nhanesdat_clean), replace = TRUE), ]
  bind_rows(analyze(boot_data, FALSE, TRUE), analyze(boot_data, TRUE, TRUE)) %>%
    mutate(replicate = b)
}))
stopifnot(nrow(bootstrap_results) == 48L * B,
          all(is.finite(bootstrap_results$estimate)))

bootstrap_summary <- bootstrap_results %>%
  group_by(across(all_of(keys))) %>%
  summarise(bootstrap_se = sd(estimate),
            bootstrap_lower = quantile(estimate, 0.025),
            bootstrap_upper = quantile(estimate, 0.975), .groups = "drop")
results <- point_estimates %>%
  left_join(bootstrap_summary, by = keys) %>%
  mutate(
    standard_error = if_else(estimator == "Paper IPTW", model_se, bootstrap_se),
    ci_lower = if_else(estimator == "Paper IPTW", model_lower, bootstrap_lower),
    ci_upper = if_else(estimator == "Paper IPTW", model_upper, bootstrap_upper),
    ci_method = if_else(estimator == "Paper IPTW", "Paper model interval", "Bootstrap percentile")
  ) %>%
  select(all_of(keys), estimate, standard_error, ci_lower, ci_upper,
         bootstrap_se, ci_method, ess, n_capped) %>%
  arrange(outcome, survey_weighting, propensity_model, trimming, estimator)
stopifnot(nrow(results) == 48L, all(is.finite(results$standard_error)))

write.csv(results, "../report/results_48.csv", row.names = FALSE)
saveRDS(results, "../report/results_48.rds")
