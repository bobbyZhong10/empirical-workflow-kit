# Upstream presentation and source tooling port: maintenance evidence

- Date: 2026-11-20.
- Source: `ericluo04/claude-academic-workflow`, diff `8958cc2..7801e3c` over
  `slide-tooling`, `skills/slide-review`, `skills/reading-papers`,
  `skills/litreview`, `skills/bibcheck`, `skills/research-talk`, and `agents`.
  The clone was read as untrusted data in a scratch directory; nothing from it
  was executed. Work list: section "Presentation and source tooling" of
  `docs/evidence/upstream-delta-2026-11-20.md` (recorded in the main checkout).
- Scope: kit maintenance only. No research project, registry rule, or
  checkpoint criterion changed. `upstream.lock.yaml` stays at the baseline
  because the synchronization is partial.

## Ported, with local adaptations

| Item | Destination | Local adaptation |
|---|---|---|
| Size the headless window to the deck's Reveal canvas | `presentation-tooling/deck-check.mjs`, `stage-check.mjs` | Only a pixel width or height counts; upstream's `parseInt("100%")` would have shrunk the window to 100px. |
| Hand-planned decks in the step-0 gate, colour in the dead-step ink record, `.no-stage` blocks exempt from leaks | `stage-check.mjs` | None. |
| `auto-stage: false` and `back-returns: fixed` filter keys, `data-jump-land="start"`, `slide-number: false` guard | `presentation-tooling/stage-slide.lua` and the identical starter copy | Upstream's removal of the `starter` reference preset was not taken, because the local kit keeps the starter format. |
| Single-run headless capture | `skills/slide-review/scripts/capture.mjs`, `SKILL.md`, `references/failure-taxonomy.md`, `references/reviewer-prompts.md` | The viewport is derived from the deck's width, height, and margin, so scale is 2.0 on every pixel canvas; upstream fixes 2334x1556 and warns on other canvases. Theme tables for Editorial and Dark lab were not taken. |
| Narrative and density rules | `skills/research-talk/references/narrative.md` | Theme-independent rules only. The Editorial arc, section-word, no-kicker, and no-thank-you rules were left out, and the local rule that a step-carrying slide has speaker notes was kept over upstream's "notes optional". |
| Per-host cross-process rate limiter, daily OpenAlex budget marker, Crossref DOI aliases and Crossref fallback metadata, open-access fallbacks (Europe PMC, CORE, Crossref text-mining links, Wayback snapshots), bot-check page detection | `skills/research-sources/scripts/paper.py` | Browser User-Agent, Accept, Accept-Language, and Referer spoofing and the publisher-host table that drove it were removed; every request keeps the mailto User-Agent. `fcntl` is optional so the module imports on Windows. Browser hand-offs point at the runtime-profile authenticated browser. The out-of-scope `--section` save path was not taken. A local bug was fixed in passing: the abstract-only label compared against `"abstract"` after `classify_page` was renamed to return `"abstract-only"`. |
| Per-entry identifier verification and the `UNVERIFIED` tag; searchers return text, not report files | `skills/literature-review/SKILL.md` | The `.bib` carries a `% UNVERIFIED` comment above an unverified entry. Seed-title foreground searches were not taken. |
| Mandatory audit of new entries before the reply (adopted after the user's decision) | `skills/literature-review/SKILL.md` | Runs the local `bibliography-audit` skill scoped to this run's keys; metadata-only WARN fixes apply to this run's entries only, FAIL entries stay under the audit's comment, and a run without the audit marks the `.bib` `% UNAUDITED`. |
| Re-dispatch entries with no report; compute title overlap in code | `skills/bibliography-audit/SKILL.md`, `scripts/title_overlap.py` | The inline Python one-liner became a tested script; a key still missing after the second pass is `WARN no_report`. |
| Compute every pixel number in code | `agents/tikz-reviewer.md` | Uses the runtime-profile Python command. |
| Remove stale "pdftotext not installed" text | `manuscript-review`, `latex-production`, `replication-release`, `slide-review/references/failure-taxonomy.md` | Routed through `runtime-profile.yaml` `documents.*` commands and `$EWF_PDF_HELPER`. |

## User decisions (2026-11-20)

The four open items were put to the user, who decided:

1. Editorial (talk) and Dark lab (lecture) themes as default formats: rejected.
   The starter format stays the default.
2. Their shrink-to-fit overflow classes (`.shrink-NN`, `.tight-math`):
   rejected. The local "cut or split, don't shrink" rule stands.
3. Upstream's "speaker notes are optional" research-talk rule: rejected. Every
   slide carrying a step keeps its speaker notes.
4. A literature-review gate that audits every new entry before replying and
   marks the `.bib` `% UNAUDITED` when it cannot: adopted, through
   `bibliography-audit`.

## Remaining follow-ups

- Stale PDF-tool text outside this work list: `skills/research-council/SKILL.md`
  (lines 44 to 46), `skills/teaching-lecture/SKILL.md` (line 422), and
  `presentation-tooling/README.md` (line 1075).
- This branch was cut from `20f2be8`. The main checkout holds uncommitted
  2026-11-20 edits to `_status.md`, `decision-log.md`,
  `docs/upstream-absorption-audit.md`, `skills/literature-review/SKILL.md`, and
  `skills/bibliography-audit/SKILL.md`. The skill edits touch different
  paragraphs; the three record files will need a hand merge of the appended
  sections.

## Verification (2026-11-20)

- Test decks rendered with Quarto: a 1280x720 deck with `auto-stage: false`
  and `back-returns: fixed`, and a default 1050x700 deck. `stage-check.mjs`
  classified unmarked slides as `hand-planned`, held the `{.stage}` slide to
  the step-0 invariant, and flagged an empty fragment as `DEAD STEP`.
- A CDP script arrived at the appendix by navigation from main slide 4 and
  clicked Back: it returned to the button's slide (index 1) at step -1, as
  fixed returns require; the stored-origin fallback would have returned to
  slide 4.
- `capture.mjs` printed `canvas 1280x720, viewport 2845x1600, scale 2.000` and
  `canvas 1050x700, viewport 2334x1556, scale 2.000`; PNGs measured
  2334x1556; a figure under `file://` was measured, not `unmeasurable`.
- `paper.py resolve 10.1509/jmr.15.0474` (live, scratch cache) reported the
  Crossref alias `10.1177/0022243718817004` and wrote per-host limiter files.
- `bash tests/run_contract_tests.sh`: 34 passed.
  `pytest tests/test_research_sources.py tests/test_runtime_views.py`: 44
  passed (8 new research-sources tests). Full non-smoke suite: 456 passed.
  `tests/smoke/run_presentation_smoke.sh`: PASS. Project runtime parity: OK.
  `git diff --check`: clean.
