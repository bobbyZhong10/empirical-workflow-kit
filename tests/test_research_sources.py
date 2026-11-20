import importlib.util
import json
from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]
MODULE_PATH = ROOT / "skills/research-sources/scripts/paper.py"


def load_module():
    spec = importlib.util.spec_from_file_location("research_sources_paper", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_title_normalization_removes_punctuation_and_latex_braces():
    paper = load_module()
    assert paper._norm_title("The {Value} of A.I.: Evidence!") == "the value of a i evidence"


def test_identity_keys_prefer_doi_then_arxiv_then_title():
    paper = load_module()
    record = {
        "doi": "https://doi.org/10.1000/ABC",
        "arxiv_id": "2401.12345v2",
        "title": "A Test Paper",
    }
    assert paper._dedupe_keys(record) == [
        "doi:10.1000/abc",
        "arxiv:2401.12345",
        "title:a test paper",
    ]


def test_absorb_merges_sources_and_citation_counts_without_erasing_values():
    paper = load_module()
    target = {
        "title": "Paper",
        "sources": ["openalex"],
        "citations": {"openalex": 10},
        "doi": "10.1/x",
    }
    source = {
        "title": "Paper",
        "sources": ["semanticscholar"],
        "citations": {"semanticscholar": 12},
        "abstract": "Abstract",
        "doi": None,
    }
    paper._absorb(target, source)
    assert target["sources"] == ["openalex", "semanticscholar"]
    assert target["citations"] == {"openalex": 10, "semanticscholar": 12}
    assert target["doi"] == "10.1/x"
    assert target["abstract"] == "Abstract"


def test_section_selection_preserves_preamble_macros():
    paper = load_module()
    tex = r"""\newcommand{\ATE}{ATE}
\begin{document}
\section{Introduction}
Intro.
\section{Identification}
The \ATE is identified.
\section{Conclusion}
End.
\end{document}
"""
    selected = paper.pick_section(tex, "identification")
    assert r"\newcommand{\ATE}{ATE}" in selected
    assert r"\section{Identification}" in selected
    assert r"\section{Conclusion}" not in selected


def test_abstract_only_page_is_not_classified_as_full_text():
    paper = load_module()
    short_page = "# Abstract\n" + ("brief result " * 80)
    assert paper.classify_page(short_page) == "abstract-only"


class _FakeResponse:
    def __init__(self, status_code=200, body=b"", headers=None, payload=None):
        self.status_code = status_code
        self.content = body
        self.text = body.decode("utf-8", "replace")
        self.headers = headers or {}
        self._payload = payload

    def json(self):
        if self._payload is None:
            raise ValueError("no json")
        return self._payload


def test_rate_limiter_reserves_consecutive_slots_per_host(tmp_path, monkeypatch):
    paper = load_module()
    monkeypatch.setattr(paper, "RATE_DIR", tmp_path)
    sleeps = []
    monkeypatch.setattr(paper.time, "sleep", sleeps.append)
    monkeypatch.setattr(paper.time, "time", lambda: 1000.0)
    for _ in range(3):
        paper._throttle("https://export.arxiv.org/api/query")
    state = json.loads((tmp_path / "export.arxiv.org.json").read_text())
    assert state["next"] == pytest.approx(1009.6)
    assert sleeps == pytest.approx([3.2, 6.4])
    paper._throttle("https://api.crossref.org/works")
    assert (tmp_path / "api.crossref.org.json").exists()
    assert len(sleeps) == 2


def test_openalex_daily_budget_heuristic_and_dated_marker(tmp_path, monkeypatch):
    paper = load_module()
    monkeypatch.setattr(paper, "RATE_DIR", tmp_path)
    daily = _FakeResponse(429, payload={"message": "Daily budget exceeded"})
    per_second = _FakeResponse(429, payload={"message": "Too many requests per second"})
    header_zero = _FakeResponse(429, headers={"X-RateLimit-Remaining-Credits": "0"})
    assert paper._oa_budget_exhausted(daily)
    assert not paper._oa_budget_exhausted(per_second)
    assert paper._oa_budget_exhausted(header_zero)
    assert not paper._oa_exhausted()
    paper._oa_sentinel().write_text("{}")
    assert paper._oa_exhausted()
    assert paper._oa_sentinel().name.startswith("openalex-budget-exhausted-")


def test_openalex_daily_budget_marker_write_failure_does_not_raise(tmp_path, monkeypatch):
    paper = load_module()
    blocker = tmp_path / "not-a-directory"
    blocker.write_text("")
    monkeypatch.setattr(paper, "RATE_DIR", blocker / "ratelimit")
    monkeypatch.setattr(paper, "META_CACHE", tmp_path / "meta")
    warnings = []
    monkeypatch.setattr(paper, "_warn", warnings.append)
    daily = _FakeResponse(429, payload={"message": "Daily budget exceeded"})
    monkeypatch.setattr(paper, "http_get", lambda *args, **kwargs: daily)
    assert paper.cached_get("https://api.openalex.org/works", {"filter": "doi:x"}) is None
    assert any("could not be written" in w for w in warnings)


def test_cache_dir_prefers_paper_cache_then_ewf_cache_dir_then_xdg(tmp_path, monkeypatch):
    for name in ("PAPER_CACHE", "EWF_CACHE_DIR", "XDG_CACHE_HOME", "SCHOLAR_ENV_FILE"):
        monkeypatch.delenv(name, raising=False)
    monkeypatch.setenv("XDG_CACHE_HOME", str(tmp_path / "xdg"))
    assert load_module().CACHE == tmp_path / "xdg" / "empirical-workflow" / "papers"
    monkeypatch.setenv("EWF_CACHE_DIR", str(tmp_path / "ewf"))
    paper = load_module()
    assert paper.CACHE == tmp_path / "ewf" / "papers"
    assert paper.RATE_DIR == tmp_path / "ewf" / "papers" / "ratelimit"
    monkeypatch.setenv("PAPER_CACHE", str(tmp_path / "explicit"))
    assert load_module().CACHE == tmp_path / "explicit"


def test_saved_pdf_message_routes_through_runtime_profile(tmp_path, monkeypatch):
    paper = load_module()
    monkeypatch.setattr(paper, "CACHE", tmp_path)
    _, message = paper._save_pdf(b"%PDF-1.4 not a real pdf", {"doi": "10.1/x"}, "https://x")
    assert "Read tool" not in message
    assert "pdf_text_command" in message and "$EWF_PDF_HELPER" in message
    assert "\u2014" not in message


def test_doi_aliases_read_relations_and_sage_reissue_url():
    paper = load_module()
    record = {
        "relation": {"is-identical-to": [{"id-type": "doi", "id": "10.1177/0022243718817004"}]},
        "alternative-id": ["10.1509/jmr.15.0474"],
        "resource": {"primary": {"URL": "https://journals.sagepub.com/doi/10.1177/0022243718817004"}},
    }
    assert paper.doi_aliases("10.1509/jmr.15.0474", record) == ["10.1177/0022243718817004"]
    assert paper.doi_aliases("10.1/x", None) == []


def test_normalize_crossref_matches_resolve_shape():
    paper = load_module()
    record = paper.normalize_crossref({
        "DOI": "10.1/x",
        "title": ["A Title"],
        "container-title": ["Marketing Science"],
        "issued": {"date-parts": [[2021, 3]]},
        "author": [{"given": "Ada", "family": "Lovelace"}, {"family": "Babbage"}],
    })
    assert record == {
        "doi": "10.1/x",
        "title": "A Title",
        "venue": "Marketing Science",
        "year": 2021,
        "authors": ["Ada Lovelace", "Babbage"],
    }


def test_fallback_helpers_detect_walls_and_rank_text_mining_links():
    paper = load_module()
    assert paper._is_challenge(_FakeResponse(200, b"<title>Just a moment...</title>"))
    assert not paper._is_challenge(_FakeResponse(403, b"Just a moment"))
    links = paper.crossref_fulltext_links({"link": [
        {"URL": "https://p/x.pdf", "content-type": "application/pdf", "intended-application": "similarity-checking"},
        {"URL": "https://p/x.xml", "content-type": "text/xml", "intended-application": "text-mining"},
        {"URL": "https://p/x.html", "content-type": "text/html"},
    ]})
    assert links == ["https://p/x.xml", "https://p/x.pdf"]
    jats = (b'<article><front><article-meta><title-group><article-title>T</article-title>'
            b'</title-group></article-meta></front><body><sec><title>Intro</title><p>Body text.</p>'
            b'</sec></body></article>')
    md = paper.jats_to_markdown(jats)
    assert "# T" in md and "Intro" in md and "Body text." in md


def test_wayback_snapshot_url_requests_raw_bytes(monkeypatch):
    paper = load_module()
    monkeypatch.setattr(paper, "cached_get", lambda *a, **k: {"archived_snapshots": {"closest": {
        "available": True, "status": "200",
        "url": "http://web.archive.org/web/20200101000000/https://repo.example/x.pdf"}}})
    assert paper.wayback_url("https://repo.example/x.pdf") == (
        "http://web.archive.org/web/20200101000000id_/https://repo.example/x.pdf")


def test_requests_never_impersonate_a_browser():
    source = MODULE_PATH.read_text()
    for marker in ("Mozilla/", "BROWSER_UA", '"Referer"', "_fetch_headers"):
        assert marker not in source
    paper = load_module()
    assert paper.UA.startswith("paper.py (mailto:")


def test_bibliography_audit_title_overlap_is_computed_in_code():
    path = ROOT / "skills/bibliography-audit/scripts/title_overlap.py"
    spec = importlib.util.spec_from_file_location("title_overlap", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    assert module.tokens("The {Value} of Peña's A.I.") == {"value", "pena", "s", "i"}
    assert module.overlap("The Value of Data", "Value of data") == 1.0
    assert module.overlap("Value of Pena data", "Value of Pena data evidence") == 0.75
    assert module.overlap("", "") == 0.0
