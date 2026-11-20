# R Coding Standards

R is the default language for the empirical pipeline from ingestion through
figures and tables. The reasons are practical: transformations and estimation
results remain inspectable objects, so the workflow can verify its own output
rather than parse logs or coordinate two language environments by default.

## Project layout

```
code/
├── 00_setup.R        packages, paths, options, seed
├── 01_ingest.R       read-only ingestion and source assertions
├── 02_clean_merge.R  cleaning, entity resolution, joins, and merge audit
├── 03_entities.R     optional unit construction or crosswalks
├── 04_export.R       Parquet, data contract, and immutable merge audit
├── 05_validate_contract.R  independently validates the analysis-data boundary
├── 06_construct.R    analysis-variable construction; the attrition log lives here
├── 07_descriptives.R
├── 08_main.R         baseline and specification ladder
├── 09_diagnostics.R  design-specific evidence for identification
├── 10_robustness.R
├── 11_mechanism_het.R
└── 12_tables.R       export only, no estimation
```

R owns raw ingestion, cleaning, entity resolution, merging, construction, and
analysis by default. It exports the analysis-ready Parquet data, YAML contract,
and merge audit, then validates those artifacts independently before formal
analysis. Multiple scripts, never one file. Each script runs standalone after
`00_setup.R`. No script writes to `data/raw/`.

When a recorded Python exception produces the analysis-ready export, preserve
the same contract boundary and begin the R portion at `05_validate_contract.R`.
The exception changes the producer, not the validation, provenance, or delivery
requirements.

## Script style

Research scripts are read by researchers, not maintained as software.

- Each script runs from top to bottom in order. Do not write user-defined
  functions, wrapper layers, or shared helper modules for analysis steps.
  Repetition across a few specifications is clearer than an abstraction. A
  loop over a short, named list of specifications is acceptable, and so is a
  function that a package interface requires, such as a bootstrap statistic.
  R analysis code is held to this stricter rule than the Python exception path
  in `python-standards.md`.
- Open each script with a short header comment: its purpose, inputs, outputs,
  and the meaning of each constructed variable or output column.
- Write the estimating equation as a comment immediately above each regression,
  with the outcome, treatment, fixed effects, and clustering level. This is
  required for DiD, event-study, RDD, IV, and synthetic-control specifications.
- Keep comments brief. A comment says what a block does and why a non-obvious
  choice was made. It does not narrate the decision history or list
  limitations, apart from naming a known implementation ceiling.
- Every script is self-contained within the project. Paths are relative to the
  project root, and no script sources a file outside the project.
- A method-pack `template.R` follows the same style and is a reference
  implementation: adapt its blocks into the numbered project scripts.

## Analysis-data contract gate

The Stage 1 producer supplies the analysis input as a Parquet file and a
versioned YAML contract beside it. The exact schema and required fields are defined in
`data-contract.md` and its `data-contract-template.yaml`.

`05_validate_contract.R` must run before `06_construct.R` reads or constructs
analysis variables. It loads the YAML contract, Parquet input, and versioned
merge-audit artifact, then aborts on any failed key, count, or required-field
check. It independently loads `research.yaml` and compares the contract's
project name and observation unit with the project values, then compares data
version, dataset path, producing script, time granularity, and ordered primary
key with the locked `analysis_input_contract`. It also verifies the recorded
file hash, declared types, missingness, and value ranges, and recomputes the
primary-key uniqueness result and the row, unit, and period counts from the
Parquet file; do not trust a stale YAML value.

R does not attempt to reconstruct raw matching from the final Parquet file.
Instead, it validates the merge-audit artifact's source totals, matched and
unmatched counts, match-rate arithmetic, and identity with the contract's
documented output path and row count.

The validation is a hard gate: no formal analysis, descriptives, or estimation
may proceed after a failed check. Stop with a descriptive error, correct or
replace the Python export, create a new data version and contract if needed,
and rerun validation. Record the contract and merge-audit paths, data version,
assertions, and result in `docs/data_contract_validation.md`.

## Packages

- `fixest` for ordinary least squares, high dimensional fixed effects, IV, event
  study, and DDD. `feols` and `fepois`.
- `rdrobust` for regression discontinuity.
- `did`, `didimputation`, or `staggered` for staggered adoption.
- `HonestDiD` for pre trend sensitivity.
- `modelsummary` and `etable` for tables.
- `data.table` or `dplyr` for data work, chosen once per project.
- `here` for paths. No absolute paths anywhere.

## Results

Every estimation script writes to `results/` and writes a markdown summary
beside its output: what was estimated, on what sample, what the numbers are, and
what was decided. A table with no accompanying summary is not reusable a month
later.

```
results/
├── tables/
├── figures/
└── logs/2026-08-12_main.md
```

## Verification helpers

Put assertions in the construction and estimation scripts rather than checking
by eye. Write them inline where the object is created, without helper
functions:

```r
# One row per firm and quarter
stopifnot(!anyDuplicated(panel, by = c("firm_id", "quarter")))
stopifnot(nrow(panel) == 48000)

# y_it = beta * post_t x treated_i + alpha_i + gamma_t + e_it, clustered by firm
m <- feols(y ~ post:treated | firm_id + quarter, data = panel, cluster = ~firm_id)
stopifnot(m$nobs >= 40000, all(c("firm_id", "quarter") %in% names(m$fixef_sizes)))
```

After every estimation batch, confirm programmatically that the sample size is
constant across columns that should share a sample, that the clustering level is
the intended one, and that the treatment variable was not absorbed by the fixed
effects.

## Reproducibility

Set a seed in `00_setup.R`. Record `sessionInfo()` into `results/logs/`. Freeze
package versions with `renv` for any project that will be submitted.

## Numerical and simulation discipline

Use tolerances justified by numerical scale and the intended comparison for
floating-point results; exact equality remains appropriate for exact counts or
identifiers. State how missing values enter each summary and why observations
are excluded. Guard undefined operations and inspect nonfinite output rather
than silently replacing it. Respect each function's domain: clipping or replacing
boundary values requires a numerical and substantive rationale, not a universal
probability rule.

For bootstrap and simulation work, define reproducible random streams, including
parallel or nested repetitions. Do not reset the same seed inside each repetition
and accidentally reproduce the same draw. Record attempted and failed runs,
convergence criteria, and how failures affect the summary. Preallocate large
loops when useful and release parallel resources on exit.

## Figures and saved results

Save reusable estimation objects and plot-ready data with source/specification
references. Generate figures and tables from those results, without rerunning
estimation during manuscript or slide rendering. RDS is suitable for R objects;
use interoperable exports where required. Save objects needed for reproduction,
not every temporary variable. A changed source requires regeneration of its
consumers; changing a label or theme must not change estimates.

Before plotting, identify the reader question and target quantity. Keep the
estimand crosswalk consistent with the table and text. Label axes with units,
transformations, and reference periods; distinguish observed values, fitted
values, simulations, and uncertainty. For intervals, state the confidence level
and whether coverage is pointwise or simultaneous. A zero reference line is not
an estimated observation. Do not conceal missing periods, unsupported event-time
cells, excluded units, or truncated intervals through graphical defaults.

Choose scales and panel ranges for a meaningful comparison; disclose breaks or
transformations. Use consistent group encodings, with line types or shapes when
color alone would be ambiguous. Choose readable labels and a restrained theme
for the final print or projection size. Export with explicit dimensions and
appropriate vector/raster formats; retain the required PNG delivery copy.
Transparency is a destination-specific choice, not a universal quality rule.

Inspect the rendered figure at its intended size for clipping, overlap, legibility,
legend meaning, and agreement with its caption and source data. A successful
plot command is not visual verification. Correct a discrepancy at its source
and regenerate all affected displays rather than typing a preferred value into
one figure. Record the inspected artifact/version in the existing exhibit record.

## Tables for submission

Three line tables. Times New Roman 12 point, double spacing in the manuscript.
Standard errors in parentheses below coefficients. Every table note states the
sample, the fixed effects, the clustering level, and the number of clusters.
