# Writing Standards

Read `research-writing.md` first for argument organization, economic meaning,
and contribution across evidence strategies. Read this before drafting and again
before the final pass. It governs prose in
the manuscript. It does not govern the registry, the decision log, or code
comments.

The target is the register of a leading journal in economics or management
science: formal, plain, and unadorned. Four rules below have advisory pattern
checks at Checkpoint C. They are editorial preferences, not research blockers or
proof of good prose. Reader understanding and evidence accuracy take priority.

## Advisory pattern checks

**No em dash.** Neither `---` nor a literal em dash. An em dash is almost
always a comma, a colon, a semicolon, or a full stop that has not been chosen.

> ~~The two platforms hold the same instruments---price and pay---and use them
> differently.~~
> The two platforms hold the same two instruments, price and pay, and use them
> differently.

Code `PROSE_EM_DASH`.

**No contractions.** Write `does not`, `it is`, `cannot`, `we have`. Code
`PROSE_CONTRACTION`.

**No possessive on a named thing.** A firm, a method, a model, or a system does
not own anything. Prefer `of`, a noun modifier, or the passive.

> ~~the margin of Firm A's response~~ → the response margin for Firm A
> ~~Firm B's revenue share~~ → the revenue share of Firm B
> ~~the estimator's standard error~~ → the standard error of the estimator

Code `PROSE_NAMED_POSSESSIVE`. The bibliography is exempt.

**No cross-reference in parentheses.** A table, figure, section, or appendix
that matters enough to point at matters enough to name in the sentence. Drop a
section pointer such as `(Section 7.1)` when the reader does not need it.

> ~~Narrowing the window preserves every coefficient except one
> (Table~\ref{tab:window}).~~
> Table~\ref{tab:window} reports the same specification on a narrower window,
> where every coefficient except one is preserved.

Code `PROSE_PARENTHETICAL_REFERENCE`.

## How each part of a paper is written

These patterns apply to papers with the corresponding part. They do not require
a part that the argument does not need, and a direct user request or outlet
rule takes precedence.

**Title.** Name the question or the economic relation, not the method. A question
followed by a colon and a descriptive subtitle works well. Keep it short enough
to remember.

**Abstract.** One paragraph of at most 250 words, or the outlet limit if it is
lower. It does four jobs in order: the fact or tension that existing reasoning
does not explain, with the question; the setting, data, and design; the
findings and their economic meaning; the mechanism and implication. Give only
headline magnitudes, not a list of coefficients. The last sentence answers the
question that the first one raises.

**Introduction.** Open with the setting and the fact that does not fit, then
the question, why the answer matters and to whom, and the answer in plain
words. Do not open with definitions or inference details. The second paragraph
must follow visibly from the first. The word `puzzle` is not needed.

**Institutional numbers.** At first use, say what a threshold, rate, or target
measures, whom it binds, and what happens on either side of it. Prefer a
description that every reader follows to a computational term: `the rate that
the formula applies`, not `the denominator`. Explain log points once, at first
use. A coefficient `b` on an indicator in a log outcome is a change of
`100 * (exp(b) - 1)` percent. Reading `100 * b` as a percentage is acceptable
only when `b` is within about 0.1 of zero. Do not mix log points and percent in
one sentence.

**Related literature.** Each paragraph says first what the earlier research did
and found. The addition of the present paper comes in the last sentence. Do not
open a literature paragraph with `This paper adds`.

**Setting, timelines, and results.** Tell events as who acted, why, and what
followed, and keep the turning points in the prose. Move a full chronology,
exact dates, and secondary numbers to a table, note, or appendix. A results
paragraph moves from the question to the comparison, the main estimate, and its
meaning; it does not walk through a table cell by cell. Keep every detail that
the inference needs.

**Event dates.** When a documented event sets a window, define the window by
the event. When the data located the date, say plainly that the date was
estimated, without narrating the search. Never present an estimated date as set
in advance by an event.

**Model.** Introduce the market participants, what each one chooses, and the
tension among them. Connect that tension to a familiar or classic model and say
what differs here. Notation comes after both. Use the simplest model that
delivers the insight. Say in words what each equation states before displaying
it, define its symbols directly after it, and number only equations that are
cited. State each proposition in words with its economic intuition beside it,
and leave the proof to an appendix unless the proof itself explains the
mechanism. Say which assumptions the result needs and which only simplify, and
name the estimate that speaks to each prediction the paper tests.

**Data.** The first sentences name the source, unit of observation, period, and
coverage. Then say how the sample was built and how the outcome and treatment
are measured. A reader must know all of these facts before the first result. A
data limit that affects interpretation goes in the text, not in a footnote.

**First empirical exhibit.** Show the raw outcome before any estimate: the
series over time with event dates marked for a design with a time dimension, or
the raw counterpart for another design, such as binned means around a cutoff or
means by treatment arm.

**Section openings.** Open a section with its question, claim, or substance. Do
not open with `This section` followed by a list of contents.

**Conclusion.** Aim for about one page. Answer the opening question in new
words, without repeating a sentence from the abstract or introduction, and say
what the answer changes and for whom. Introduce no new result, and do not list
again the limits already stated. If a next step is worth naming, describe the
data or design that would settle it, not `we leave this for future research`.

## Requires editorial judgment

**Plain words.** Use the ordinary word. `use`, not `utilise`. `show`, not
`elucidate`. `because`, not `owing to the fact that`. A reader should never
have to pause over the vocabulary to reach the argument.

**One idea per sentence, and the subject early.** Long sentences are permitted
when the length carries a clause structure a reader can follow. They are not
permitted when the length is three ideas that were never separated.

**Repeat the noun when a pronoun could be unclear.** Avoid demonstratives
followed by a generic noun, such as `this result`, `that effect`, or
`these factors`. Name the specific estimate, mechanism, or factors again.
Replace `it`, `they`, or a bare `this` with the relevant noun whenever a reader
could plausibly attach the pronoun to more than one antecedent. Keep a pronoun
only when its referent is immediate and unmistakable; clarity matters more
than avoiding repetition.

> ~~This result persists across cohorts.~~
> The estimated decline in enrollment persists across cohorts.

**Say what moved, then by how much, then what it means.** In that order. A
sentence that opens with the interpretation and buries the estimate reads as
advocacy.

**Remove the defensive clause.** Prose written to pre-empt a referee reads as
anxious and adds nothing a reader can use. State the finding and state its
limit; do not also state that you are aware of the limit.

> ~~It should be noted that, while this result is of course subject to the
> usual caveats, the estimate is nonetheless suggestive of a real effect.~~
> The estimate is 0.87 dollars, and it does not survive a narrower window.

**Notes under a table describe the table.** The specification, the inference,
the sample, the units, and the meaning of any symbol. Not the motivation, not
the interpretation, not a defence of a choice made elsewhere. If a note runs
past five sentences it has stopped being a note.

**Section count.** Six to eight sections is the working range for a full paper.
More than that usually means two adjacent sections are one section: results and
mechanism, discussion and conclusion, limitations folded into whichever section
earned them.

## Sources outside the literature

A policy, a price, a start date, a company statement, or a public dataset is
cited in a footnote with a link and one plain sentence, not in the reference
list. The reference list is for scholarship.

Use the relevant primary-source URL and actual access date. Do not insert
personal project examples, unpublished institutional details, or invented
source particulars into a public template.

Give the accessed date for anything that can change. Prefer the most durable
form of a source: a numbered agency notice over a campaign microsite, a data
dictionary over a landing page.

## Citation format

**The outlet decides, and the two common ones disagree on most points.** Check
the target before drafting, and hold the bibliography as fields rather than as
rendered strings so that switching is a flag and not a rewrite.

| | INFORMS journals (ISR, Management Science, Operations Research) | MIS Quarterly |
|---|---|---|
| Style | author-year, Harvard | APA 7th |
| In text | `(Rochet and Tirole 2003)`, no comma | `(Rochet & Tirole, 2003)`, comma |
| Between works | comma, chronological | semicolon |
| Author names | `Rochet JC, Tirole J`, no periods after initials | `Rochet, J.-C., & Tirole, J.` |
| Journal name | full, roman: `Journal of the European Economic Association` | full, italic |
| Volume and pages | `1(4):990--1029` | `1(4), 990--1029` |
| DOI | **omitted** for an ordinary journal article; used only for ahead-of-print and electronic sources | **included** on every work that has one |

Write journal names in full in every reference list. This is a house rule, and
it holds under an INFORMS class even though INFORMS style abbreviates them.
Abbreviate only when the user asks or the outlet requires it at submission or
production.

Two traps. First, APA 7th does require a DOI, so a paper drafted in APA and
submitted to an INFORMS journal carries sixty links that the house style does
not want. Second, MIS Quarterly abandoned its former bespoke style in favour of
APA 7th, so the `Author, A. "Title," MIS Quarterly (25:1), 2001, pp. 107-136`
form that many templates and reference managers still emit is now wrong for
that journal too.

Other UTD 24 and FT 50 outlets carry their own house styles: the SAGE marketing
journals (Journal of Marketing Research, Journal of Marketing) follow the AMA
style, the Academy of Management journals follow the AOM style guide, and the
AEA journals follow Chicago author-date. Confirm the current author guidelines
for the target before generating the `\bibpunct` line, and record the access
date.

The INFORMS class ships INFORMS punctuation and it is correct for an INFORMS
outlet. Override it only when the target is APA. Generate the `\bibpunct`
line from the same script that generates the entries, so the in-text form and
the reference list cannot disagree; see `latex-manuscript-adapter.md`.
