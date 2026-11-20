#!/usr/bin/env python3
"""Jaccard title overlap for bibliography-audit check 3, computed in code.

    title_overlap.py "<entry title>" "<candidate title>"   # prints the overlap, e.g. 0.857
    title_overlap.py --tokens "<string>"                    # prints the normalized token set

Normalization: NFKD, combining marks stripped, LaTeX braces removed, lowercase, every character
outside [a-z0-9] turned into a space, then the stopwords {a, an, the, of, on, in, for, and, to}
dropped. Check 5 uses the same normalization for surnames (``--tokens``).

Adapted from the inline snippet in ericluo04/claude-academic-workflow at commit
7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c (skills/bibcheck/SKILL.md); see THIRD_PARTY_NOTICES.md.
"""

from __future__ import annotations

import re
import sys
import unicodedata

STOPWORDS = frozenset({"a", "an", "the", "of", "on", "in", "for", "and", "to"})


def tokens(text: str) -> set[str]:
    folded = unicodedata.normalize("NFKD", text)
    folded = "".join(c for c in folded if not unicodedata.combining(c))
    folded = folded.lower().replace("{", "").replace("}", "")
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
