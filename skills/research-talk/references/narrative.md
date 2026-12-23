# Narrative: selection, density, wording, and the three input cases

This file says what goes in the talk and how it is chosen. `../SKILL.md`
("Content doctrine" and "Deck architecture") holds the arcs, the title rules,
and the slide budget; `staging.md` says how each slide builds; and
`../style/house.md` holds the author's own calibration. Nothing here depends on
a theme.

Adapted from `hanlulong/econ-slides-skill` ("Claims, exhibits, and time") at
commit `82bc4bb81e729076e9ed71c406c0a3712a59c6b0` and from
`ericluo04/claude-academic-workflow` at commit
`7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c` (`references/narrative.md`), keeping
only the theme-independent rules; see `THIRD_PARTY_NOTICES.md`.

## The slide is a prompt for the voice-over

A slide carries three things at most:

1. the exhibit (a figure, a table, an equation, a diagram);
2. the line that names it;
3. the focal number, if the slide has one.

The speaker says everything else: the setup, the intuition, the caveats, and
the bridge to the next slide. If the slide explains itself with the sound off,
take words off. Cut a line that exists only so the room can follow along later,
and cut a question the speaker will ask aloud. The speaker-notes rule in
`../SKILL.md` still applies: the sentences come off the slide and into the
notes, not out of the talk.

## Numbers and the author's wording

Never change a number or the author's wording on your own. Copy every number
from the paper, the analysis output, or the author's message, and name the
source in a comment beside the slide. When a number disagrees with its source,
report the disagreement instead of choosing one.

## Claims, exhibits, and time

- The spoken version may simplify a claim but never strengthen it. `Associated
  with` on the slide does not become `raises` in the notes. A heterogeneity cut
  chosen from many is called exploratory.
- Choose one takeaway and at most two supporting claims before listing slides.
  State a boundary once, beside the result it limits, and only when leaving it
  out would misstate that result.
- Introduce an exhibit before interpreting it: say what the axes or columns
  are and where to look first, then read the pattern.
- Explain each symbol on the slide that uses it, in economic terms. The room
  does not carry notation from one slide to the next.
- Ask whether the time given is the whole session or speaking time. For a whole
  session, plan about 75 to 80 percent as prepared speech at a conference and
  60 to 70 percent at a seminar or job talk, and leave the rest for questions.
  Apply the slide budget in `../SKILL.md` to speaking time. When time is short,
  cut content instead of planning to speak faster.

## One running example

One example threads the whole talk. Choose it with the author: bring two or
three candidates as pictures or numbers, not as a list of identifiers. A good
candidate exists at every stage of the argument, shows one clear change, and is
confirmed by the evidence. When a later slide uses the example, reuse the same
files and record their paths in the slide comment.

## Selecting and cutting

Default every paper paragraph to "said aloud". Then sort each one:

1. On the slide, as an exhibit, a label, or a number.
2. Said aloud by the speaker.
3. In the appendix, behind a jump button.
4. Cut.

The appendix takes estimation details, full tables, robustness, design details,
and anything a questioner might ask for. Cut technical detail that does not
change the story, a slide that breaks the flow, paper-only caveats, and a
supporting graph whose point the speaker can say. Write the sort down as a
table the author can scan before building slide bodies. Keep a cut slide in the
source inside a dated comment block, so it can come back without being rebuilt.

## Wording for the room

Paper jargon becomes the plain domain word, and the same word is used on every
slide. Ask the author for the room's word when a paper term is technical, and
bring the renames as a list of pairs. Filler cuts in bullets change the
author's wording, so propose them the same way, as before-and-after pairs, and
apply them only after the author has reviewed the list. Emphasize at most one
phrase per slide, the one the room should keep.

## Case A: the input is a full paper

1. Ask the four questions in `../SKILL.md`, "Before drafting anything".
2. Read the paper for the problem, the source of variation or the stages of the
   method, the deliverable of each, and the evidence.
3. Pick the running example with the author.
4. Draft the arc as a title list and read it back before writing any slide
   body.
5. Sort each paper paragraph into slide, aloud, appendix, or cut.
6. Rename paper jargon for the room.
7. Build the bodies: the exhibit, the label, the focal number.
8. Plan the clicks for each slide in speaking order (`staging.md`).
9. Build the appendix in main-talk order, each slide with a jump button and a
   Back.
10. Walk the deck with the author one slide at a time, and apply their changes
    exactly.

## Case B: the input is analyses plus an outline

1. Treat the outline as the arc. Do not restructure it without asking.
2. Map each outline item to an analysis output (a figure, a table, an
   estimate). List the items with no output and ask about each.
3. Ask for the running example and for the exact variable names the author
   wants on slides.
4. For each analysis, prefer a figure with the inference on it (a bracket with
   the coefficient, an annotated effect) to a table. The full table goes to an
   appendix slide behind a short button.
5. Where the outline assumes background the room lacks, propose prerequisite
   slides.
6. Steps 7 to 10 of Case A apply unchanged.

## Case C: the input is someone else's paper

The speaker presents a paper they did not write, for example to a reading
group. The arc of Case A does not fit, because the speaker has no contribution
of their own to claim.

The arc:

1. Title, naming the paper and its authors.
2. One slide per core idea of the paper, explained intuitively, each with one
   visual.
3. Why it matters: one slide.
4. The question, in the speaker's words, on its own slide.
5. The premise: the paper's one idea in a picture. The design goes here too,
   stated once, so later evidence slides only point back to it.
6. The model, step by step, with each evidence figure right after the
   prediction it tests.
7. A methods aside, if the room needs one, last.
8. Takeaways: what the paper shows, in claims the room can dispute.

Rules for Case C:

1. Paper first. Present what the paper does. Its caveats, its side cases, and
   the speaker's critique go to the appendix behind buttons.
2. Use one running example from the paper for every step.
3. Fill in every step the paper skips, so no line of a derivation is a leap.
   Keep the full derivation and its check in a note beside the deck, and name
   that note in the slide comment.
4. Use the paper's symbols. Where one symbol has two meanings in the paper,
   pick one meaning and rename the other on every slide and figure.
5. A fitted parameter, a robustness check, or a larger replication goes in one
   aside line or an appendix slide, never on its own main slide.
6. Cite every borrowed figure and claim on its slide, from a verified `.bib`
   (`citations.md`).
7. Before the walk with the author, have a reviewer who did not build the deck
   check two questions. Fact: does each slide say what the paper says?
   Attribution: is each idea and figure credited to the paper that made it?
   Apply the fixes and list what changed.

## Notation and first drafts

1. One symbol per quantity across the text and the figures of the deck. Before
   any figure is drawn, write the symbol list in a comment at the top of the
   deck, and reuse no symbol for anything else.
2. First drafts are lean: no step tags (assumption, identity, approximation)
   and no caveat lines in the main talk. Put the detail the speaker needs into
   the slide comment, the notes, or an appendix slide.
3. Lean is about tags and caveats, never about the substance the room needs.
   Each setup slide says what the units are, what the variation is, and how
   many observations there are.

## Before the talk

1. Read only the titles in order (the ghost-deck check in `../SKILL.md`).
2. Check that nothing moves between consecutive slides that share content.
3. Check that every jump button has a Back that returns to its click; on a
   deck with `back-returns: fixed`, the filter wires that return at build time.
4. Check that the appendix follows the order of the main talk.
