# DiD method update: maintenance evidence

- Date: 2026-12-23.
- Question: what changed in difference-in-differences methods since the canon
  date of 2026-11-20, starting from the newer commits of
  `pedrohcgs/claude-code-my-workflow`.
- Sources: the commit list and file changes between `ae72617` and `fe70774`;
  release notes and CRAN metadata of the DiD packages; the research page of
  Pedro Sant'Anna; Crossref; and an arXiv title search.

## The upstream workflow commits

All 57 commits (2026-09-27 to 2026-11-07) were listed, and changed files with
research content were read. None changes a DiD method. Most concern hooks, git
guards, Windows portability, and a Codex bridge.

| Change | Disposition |
|---|---|
| Triangulation ledger: fix what a check would mean before it runs | Not adopted. The work-value test already asks for the result that would change the judgment, and a separate ledger would duplicate the Evidence card |
| Brodeur et al. (2026, PNAS) on AI-assisted reproduction | Not adopted. It supports human oversight, which the kit already requires |
| AI-text detector link, hooks, guards, portability, Codex wrappers | Outside scope or already provided by this kit |

## Method and package changes applied

| Finding | Source | Kit change |
|---|---|---|
| Continuous-treatment DiD is published: AER 116(12), 4437-4483 | Crossref; author's posted version, main text read in part | New bibliography entry and key, decision-tree route, prompt guidance |
| contdid 0.1.3 and ptetools 1.1.0 correct biased dose curves, wrong standard errors, and ignored arguments | Package NEWS | Version floor, details entry, template section 8d |
| DRDID 1.4.0 corrects a sign in repeated-cross-section standard errors and a mispairing of individuals in incomplete panels | Package NEWS | Version floor |
| DIDmultiplegtDYN 2.4.2 corrects off-diagonal covariances and placebo counts | Changelog and CRAN source | Version note |
| cdid 1.4.0.0 changes its default weighting | Package NEWS | Version note |
| `balance_e` in did 2.5.1 does not fix the cohort set on an uneven time grid | NEWS of the development version; reproduced here | Warning in prompt and template |
| Errata to Callaway and Sant'Anna (2021) and Sant'Anna and Xu (2026) | Author's site | Canon note; no estimate changes |

## Checks run

- contdid 0.1.3 with ptetools 1.1.0, 200 simulated samples (1,500 units, 5
  periods, two cohorts, known quadratic response): bias of the average ATT 0.004
  and of the average ACRT 0.004; coverage of nominal 95% intervals from 0.93 to
  0.97 across eight parameters.
- Template section 8d was extracted and run on simulated data. The other
  template sections changed only in comments and were not rerun.
- `balance_e` was tested on periods 1, 2, 3, 5, 6, 8 with cohort effects of 3 and
  1. With `balance_e = 2`, event time 1 rested on one cohort and event times 0 and
  2 on others, so the path moved although no effect changed over time.

## Papers approved for the canon

The user approved the first four proposals on 2026-12-23, after abstracts only.
The five papers were then read before admission. "Main text" means every section
before the references. Proofs were not checked.

| Paper | Read | Check run here |
|---|---|---|
| Wang, Sant'Anna, Chernozhukov, and Cinelli (arXiv 2609.19386v1) | Main text, Appendix F.3 | The bias identity of Theorem 1 held to rounding error in 2 million simulated draws with a known confounder |
| Caetano, Callaway, Payne, and Sant'Anna (arXiv 2608.03881v2) | Main text | 60 samples, true effect 1, confounder W: `didbc` 1.00, pre-treatment covariate only 1.22, covariate dropped 1.55 and 1.80, TWFE with the observed covariate 2.76. Without W, the pre-treatment covariate alone gave 1.00 |
| Liu and Vazquez-Bare (arXiv 2602.13453v2) | Main text, survey table | Section 5.1 design, 500 samples, true effect 5: pooled 5.71, cohort by cohort 5.07 |
| Hull (arXiv 2610.39995v2) | Main text, exhibits, start of the protocol | None: descriptive evidence |
| Proserpio (arXiv 2611.11003v2) | Main text, near-miss appendix | did 2.5.1 with 15 percent of rows missing at random: the default kept 875 of 2,000 units |

Points corrected by the full reading:

- The abstract of the matching paper could suggest that matching is invalid. The
  problem is one pooled regression; cohort-by-cohort matching is consistent.
- The omitted-variable paper covers one two-period contrast only, so the rule
  limits its use under staggered timing.
- The business-journal rates rest on 28 and 29 papers and concentrate in
  unbalanced panels, so the rule cites them with that limit.

Template sections 3c and 8e were extracted and run on simulated data. Section
3c reproduces the matching `att_gt` cell without covariates. The R package
dml.sensemakr is on GitHub only; its documentation was read, but it was not run.

Not admitted: Harmon, Schenk, and Sølvsten, "Approximately Parallel Trends"
(arXiv 2612.15087), a first draft from December 2026. Reconsider it at the next
refresh.

The search used titles in two arXiv categories, so papers without the usual
terms in the title may be missing.
