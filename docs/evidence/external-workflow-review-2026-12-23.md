# External workflow review: maintenance evidence

- Date: 2026-12-23.
- Sources: the curated list `hanlulong/awesome-ai-for-economists` and the tools
  on openecon.ai. Rule files were read through the GitHub API. No external
  script was run and no tool was installed.
- Test for adoption: the rule adds something the kit lacks, agrees with recorded
  user decisions, and has a license compatible with this MIT repository.

## Sources read

| Source | Commit | License | Read | Result |
|---|---|---|---|---|
| `hanlulong/econ-writing-skill` | `f2bf7a2` | MIT | Main skill, checklist, specialized tasks | Adapted in part |
| `hanlulong/econ-slides-skill` | `82bc4bb` | MIT | Slide rules, source integrity; parts of design checks, exhibits, script, and structures | Adapted in part |
| `hanlulong/overleaf-sync-now` | `b62d478` | MIT | Skill file, in part | Stale-copy problem adapted; tool not bundled |
| `pedrohcgs/claude-code-my-workflow` | `fe70774` | MIT | Five files, in part, from the 57 commits after the kit baseline | `blast-radius` adapted; not a full sync |
| `brycewang-stanford/Awesome-Journal-Skills` | `9ee9df2` | MIT | ISR writing, contribution, exhibit, and submission files; Management Science writing file and part of its submission file | Not adopted; see below |
| `claesbackman/AI-research-feedback` | `686ebb1` | MIT | `review-paper-checks`, `paper-version` | Already covered, or outside scope |
| `hanlulong/econ-auto-research` | not recorded | MIT | README, in part | Plan only, no code |
| `hanlulong/econ-paper-review-skill` | `f606772` | PolyForm Noncommercial | License header only | Excluded: license is incompatible with redistribution here |

## Adopted

| Rule | Destination |
|---|---|
| Conclusion answers the question in new words, with no new result | `writing-standards.md` |
| Data section states source, unit, period, coverage, and construction first | `writing-standards.md` |
| Equations and propositions are explained in words; essential and simplifying assumptions are separated | `writing-standards.md` |
| Log-point conversion | `writing-standards.md` |
| Title names the question or relation, not the method | `writing-standards.md` |
| Spoken claims never exceed the slide; takeaway hierarchy; exhibit introduction; session and speaking time | `research-talk/references/narrative.md` |
| Number sources recorded in the deck; no shrinking to fit | `latex-production` |
| Consumers of a changed interface are run and compared | `operational-quality-loop.md` |
| Newer user copies are checked before editing | `execution-discipline.md` |
| Submission requirements are read from the outlet's own page | `outlet-positioning.md` |

## Rejected because they conflict with user decisions

- Abstract of 100 to 150 words: the house limit is 250.
- Em dashes and parenthetical asides as signs of human writing: the house style
  bans em dashes.
- A roadmap paragraph, and literature only inside the introduction.
- Exact coefficients in every summary: numbers are chosen for the reader.
- Prescribed deck colors and themes: the user has a slide guide.

## Rejected for other reasons

- Third-party journal limits. The ISR pack gives page caps that a search limited
  to informs.org did not confirm, and nomination requirements that differed from
  the search summary. The same search summary reported a required contribution
  statement in the ISR cover letter and a 300-word abstract limit. The INFORMS
  guideline pages returned a bot check and were not opened, so these points
  remain unverified against the page itself.
- Numeric paper scores and grade brackets, which imply unsupported precision.
- Stata, MATLAB, and data-server tools: the kit defaults to R and does not
  need them. They remain optional user installations.
- AI-text detectors as a writing target.

## Not reviewed in depth

The World Bank reproducibility skill, MixtapeTools changes after the earlier
absorption, and the remaining journal packs. The 57 newer commits of the Sant'Anna workflow
were reviewed afterwards; see `did-method-update-2026-12-23.md`.

## Verification

Results are recorded in `_status.md` after execution.
