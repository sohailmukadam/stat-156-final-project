# Run from scripts/ using the three raw NHANES XPT files in data/.
# Load required packages
library(haven)  # Read NHANES data files
library(dplyr)  # Data manipulation
library(survey) # Survey-weighted analysis


# Load NHANES Base Dataset (Demographics)
nhanes_dem <- read_xpt(
  file = "../data/P_DEMO.xpt",
  col_select = NULL,
  skip = 0,
  n_max = Inf,
  .name_repair = "unique"
)

cat("Number of cases:", nrow(nhanes_dem), "\n")

# Keep participants with MEC examination data
nhanesmec <- nhanes_dem %>%
  filter(WTMECPRP > 0)

cat("Number of cases w/ MEC data:", nrow(nhanesmec), "\n")

# Restrict to children aged 8--11
nhanesmec <- nhanesmec %>%
  filter(RIDAGEYR >= 8 & RIDAGEYR < 12)

# Check age distribution
table(nhanesmec$RIDAGEYR)

head(nhanesmec)

# Load NHANES BP Data MEC Examination data
nhanes_bp <- read_xpt(
  file = "../data/P_BPXO.xpt",
  col_select = NULL,
  skip = 0,
  n_max = Inf,
  .name_repair = "unique"
)
head(nhanes_bp)

# Load NHANES Household Smoking Situation Questionnaire data
nhanes_smk <- read_xpt(
  file = "../data/P_SMQFAM.xpt",
  col_select = NULL,
  skip = 0,
  n_max = Inf,
  .name_repair = "unique"
)
head(nhanes_smk)

# Merge demographic, physical examination, and smoking data by 'SEQN'
nhanesmec2 <- nhanesmec %>%
  merge(nhanes_bp, by = "SEQN", all.x = TRUE) %>%
  merge(nhanes_smk, by = "SEQN", all.x = TRUE) %>%
  # Keep relevant variables for analysis
  select(
    SEQN, RIAGENDR, RIDAGEYR, RIDRETH1, WTINTPRP, WTMECPRP, SDMVPSU, SDMVSTRA,
    INDFMPIR, BPXOSY1, BPXODI1, BPXOSY2, BPXODI2, BPXOSY3, BPXODI3, SMD460
  )
head(nhanesmec2)

# Calculate average systolic blood pressure (BPXOSY1, BPXOSY2, BPXOSY3)
nhanesdat_clean <- nhanesmec2 %>%
  mutate(
    avg_systolic_bp = round(
      rowMeans(select(., BPXOSY1, BPXOSY2, BPXOSY3), na.rm = TRUE)
    )
  )
# Calculate average diastolic blood pressure (BPXODI1, BPXODI2, BPXODI3)
nhanesdat_clean <- nhanesdat_clean %>%
  mutate(
    avg_diastolic_bp = round(
      rowMeans(select(., BPXODI1, BPXODI2, BPXODI3), na.rm = TRUE)
    )
  )
head(nhanesdat_clean)

# 1. Recode poverty status into categories based on INDFMPIR
# Categories:
# 1 = Below poverty threshold (< 1.3)
# 2 = Near poverty (1.3 - 3.5)
# 3 = Above poverty threshold (> 3.5)
# 4 = Unknown
nhanesdat_clean <- nhanesdat_clean %>%
  mutate(
    poverty_cat = case_when(
      INDFMPIR < 1.3 ~ 1,
      INDFMPIR >= 1.3 & INDFMPIR <= 3.5 ~ 2,
      INDFMPIR > 3.5 ~ 3,
      TRUE ~ 4
    )
  )
# 2. Recode household smoking status based on SMD460 values
# Categories:
# 1 = 1 or more smokers in household (SMD460 == 1 or 2), 0 = If Otherwise
nhanesdat_clean <- nhanesdat_clean %>%
  mutate(
    smk_cat = case_when(
      SMD460 == 1 ~ 1,
      SMD460 == 2 ~ 1,
      SMD460 == 0 ~ 0
    )
  )

# Count the number of cases with missing data for average BP variables
missing_cases <- nhanesdat_clean %>%
  filter(is.na(avg_systolic_bp) | is.na(avg_diastolic_bp)) %>%
  count()

# Remove cases with missing data in avg_systolic_bp or avg_diastolic_bp
nhanesdat_clean <- nhanesdat_clean %>%
  filter(!is.na(avg_systolic_bp) & !is.na(avg_diastolic_bp))

# Display the number of removed cases
cat("Number of cases removed:", missing_cases$n, "\n")

# Count the number of cases with missing data in smk_cat
missing_smkcat_cases <- nhanesdat_clean %>%
  filter(is.na(smk_cat)) %>%
  count()

# Remove cases with missing data in smk_cat
nhanesdat_clean <- nhanesdat_clean %>%
  filter(!is.na(smk_cat))

# Display the number of removed cases
cat("Number of cases removed due to missing smoking status (smk_cat):", missing_smkcat_cases$n,
    "\n")

nhanesdat_clean <- nhanesdat_clean %>%
  select( -c(INDFMPIR, SMD460, BPXOSY1, BPXOSY2, BPXOSY3, BPXODI1, BPXODI2, BPXODI3)
  )
saveRDS(nhanesdat_clean, "../data/nhanes_clean.rds")
head(nhanesdat_clean)
