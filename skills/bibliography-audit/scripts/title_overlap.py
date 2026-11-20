#!/usr/bin/env python3
"""Jaccard title overlap for bibliography-audit check 3, computed in code.

    title_overlap.py "<entry title>" "<candidate title>"   # prints the overlap, e.g. 0.857
    title_overlap.py --tokens "<string>"                    # prints the normalized token set

Normalization: LaTeX accent macros reduced to their base letter (``M{\\"u}ller`` and ``\\v{S}`` give
``Muller`` and ``S``), LaTeX special letters and letters that do not decompose under NFKD mapped to
ASCII (``\\i`` and ``ı`` to ``i``, ``\\o`` and ``ø`` to ``o``, ``\\l`` and ``ł`` to ``l``, ``\\ss``
and ``ß`` to ``ss``, ``æ`` to ``ae``, ``œ`` to ``oe``), remaining LaTeX commands and braces removed,
then NFKD with combining marks stripped, lowercase, every character outside [a-z0-9] turned into a
space, and the stopwords {a, an, the, of, on, in, for, and, to} dropped. Check 5 uses the same
normalization for surnames (``--tokens``).

Adapted from the inline snippet in ericluo04/claude-academic-workflow at commit
7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c (skills/bibcheck/SKILL.md); see THIRD_PARTY_NOTICES.md.
"""

from __future__ import annotations

import re
import sys
import unicodedata

STOPWORDS = frozenset({"a", "an", "the", "of", "on", "in", "for", "and", "to"})

# LaTeX letter macros with no accent: \i and \j are the dotless forms used under accents. A
# control word swallows the space or empty group after it, as in TeX (``Gro\ss e`` is Grosse).
LATEX_LETTERS = {
    "ss": "ss", "ae": "ae", "AE": "AE", "oe": "oe", "OE": "OE", "aa": "a", "AA": "A",
    "o": "o", "O": "O", "l": "l", "L": "L", "i": "i", "j": "j", "dh": "d", "DH": "D",
    "th": "th", "TH": "TH", "dj": "d", "DJ": "D", "ng": "ng", "NG": "NG",
}
LATEX_LETTER_RE = re.compile(
    r"\\(" + "|".join(sorted(LATEX_LETTERS, key=len, reverse=True)) + r")(?![A-Za-z])(?:\s*\{\}|\s+)?"
)
# Symbol accents (\" \' \` \^ \~ \= \.) take the next letter with or without braces.
SYMBOL_ACCENT_RE = re.compile(r"\\[\"'`^~=.]\s*(?:\{\s*([A-Za-z])\s*\}|([A-Za-z]))")
# Letter accents (\u \v \H \c \d \b \k \r \t) need braces or a space before the letter.
LETTER_ACCENT_RE = re.compile(r"\\[uvHcdbkrt](?:\s*\{\s*([A-Za-z]+)\s*\}|\s+([A-Za-z]))")
LATEX_COMMAND_RE = re.compile(r"\\(?:[A-Za-z]+\*?|.)")
# Letters that NFKD leaves alone because they are not a base letter plus a combining mark.
NON_DECOMPOSING = str.maketrans({
    "ı": "i", "ø": "o", "Ø": "O", "ł": "l", "Ł": "L", "ß": "ss", "ẞ": "SS", "æ": "ae", "Æ": "AE",
    "œ": "oe", "Œ": "OE", "đ": "d", "Đ": "D", "ð": "d", "Ð": "D", "þ": "th", "Þ": "TH",
    "ħ": "h", "Ħ": "H", "ŋ": "ng", "Ŋ": "NG",
})


def strip_latex(text: str) -> str:
    """Reduce LaTeX accent and letter macros to plain letters, then drop other commands."""
    text = LATEX_LETTER_RE.sub(lambda m: LATEX_LETTERS[m.group(1)], text)
    text = SYMBOL_ACCENT_RE.sub(lambda m: m.group(1) or m.group(2), text)
    text = LETTER_ACCENT_RE.sub(lambda m: m.group(1) or m.group(2), text)
    text = LATEX_COMMAND_RE.sub(" ", text)
    return text.replace("{", "").replace("}", "")


def tokens(text: str) -> set[str]:
    folded = strip_latex(text).translate(NON_DECOMPOSING)
    folded = unicodedata.normalize("NFKD", folded)
    folded = "".join(c for c in folded if not unicodedata.combining(c))
    folded = folded.lower()
    return {w for w in re.sub(r"[^a-z0-9]", " ", folded).split() if w not in STOPWORDS}


def overlap(left: str, right: str) -> float:
    a, b = tokens(left), tokens(right)
    if not a and not b:
        return 0.0
    return round(len(a & b) / len(a | b), 3)


def main(argv: list[str]) -> int:
    if len(argv) == 2 and argv[0] == "--tokens":
        print(" ".join(sorted(tokens(argv[1]))))
        return 0
    if len(argv) != 2:
        print(__doc__.strip().splitlines()[2], file=sys.stderr)
        return 2
    print(overlap(argv[0], argv[1]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
