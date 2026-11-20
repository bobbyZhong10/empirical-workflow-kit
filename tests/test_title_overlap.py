import importlib.util
from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]
MODULE_PATH = ROOT / "skills/bibliography-audit/scripts/title_overlap.py"


def load_module():
    spec = importlib.util.spec_from_file_location("title_overlap", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


@pytest.mark.parametrize(
    ("raw", "expected"),
    [
        (r'M{\"u}ller', {"muller"}),
        (r'M\"uller', {"muller"}),
        (r'M\"{u}ller', {"muller"}),
        ("Müller", {"muller"}),
        (r"Y{\i}ld{\i}r{\i}m", {"yildirim"}),
        (r"Y\i ld\i r\i m", {"yildirim"}),
        ("Yıldırım", {"yildirim"}),
        (r"Pe{\~n}a", {"pena"}),
        (r"Ca\~{n}ete", {"canete"}),
        (r"S{\o}rensen", {"sorensen"}),
        ("Sørensen", {"sorensen"}),
        (r"Gro{\ss}", {"gross"}),
        (r"Gro\ss e", {"grosse"}),
        ("Groß", {"gross"}),
        (r"\L{}ukasz", {"lukasz"}),
        ("Łukasz", {"lukasz"}),
        (r"Erd\H{o}s", {"erdos"}),
        (r"\v{S}t\v{e}p\'{a}n", {"stepan"}),
        (r"Gar{\c c}on", {"garcon"}),
        (r"Bj{\"o}rk", {"bjork"}),
        (r"{\'\i}", {"i"}),
        ("Œuvre æsir", {"oeuvre", "aesir"}),
        (r"{\OE}uvre {\ae}sir", {"oeuvre", "aesir"}),
    ],
)
def test_surnames_fold_latex_accents_and_non_decomposing_letters(raw, expected):
    assert load_module().tokens(raw) == expected


def test_other_latex_commands_are_dropped_without_splitting_words():
    module = load_module()
    assert module.tokens(r"The \emph{Value} of Data \& \textit{Theory}") == {
        "value",
        "data",
        "theory",
    }
    assert module.tokens(r"See \url{x}") == {"see", "x"}


def test_latex_and_unicode_spellings_of_a_title_overlap_fully():
    module = load_module()
    latex = r"Consumer Search in {M}{\"u}nchen: Evidence from Y{\i}ld{\i}r{\i}m and {\O}stergaard"
    unicode = "Consumer Search in München: Evidence from Yıldırım and Østergaard"
    assert module.overlap(latex, unicode) == 1.0
