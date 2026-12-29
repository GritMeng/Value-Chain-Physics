# -*- coding: utf-8 -*-
"""
Sync root README.md, _sidebar.md, index.html, 404.html, LICENSE -> docs/ mirror
and verify zero broken relative links across all Markdown and HTML pages.
"""

from __future__ import annotations

import re
from pathlib import Path
from urllib.parse import unquote

REPO = Path(__file__).resolve().parent.parent
DOCS = REPO / "docs"

CHANNEL_DIRS = ("map", "atlas", "3d", "videos", "demo", "en")


def transform_for_docs_md(txt: str) -> str:
    out = txt
    out = out.replace("](docs/", "](")
    out = out.replace("](images/", "](../images/")
    for ch in CHANNEL_DIRS:
        out = out.replace(f"]({ch}/", f"](../{ch}/")
    out = out.replace("](ipc-core-benchmark/", "](../ipc-core-benchmark/")
    out = out.replace("](formal-verification/", "](../formal-verification/")
    out = out.replace("](LICENSE)", "](../LICENSE)")
    out = out.replace("](CITATION.cff)", "](../CITATION.cff)")
    out = out.replace("](GritMeng_Research_Outputs.bib)", "](../GritMeng_Research_Outputs.bib)")
    return out


def transform_for_docs_sidebar(txt: str) -> str:
    out = txt
    out = out.replace('href="docs/', 'href="')
    for ch in CHANNEL_DIRS:
        out = out.replace(f'href="{ch}/', f'href="../{ch}/')
    out = out.replace("](/docs/", "](/")
    out = out.replace("](/LICENSE)", "](../LICENSE)")
    out = out.replace(
        "[C++17 八套件开源压测与 15 项双发对账 (`ipc-core-benchmark`)](/ipc-core-benchmark/README.md)",
        '<a href="https://github.com/GritMeng/Value-Chain-Physics/tree/main/ipc-core-benchmark" target="_blank" rel="noopener">C++17 八套件开源压测与 15 项双发对账 (`ipc-core-benchmark`)</a>',
    )
    return out


def transform_for_docs_html(txt: str) -> str:
    out = txt
    out = out.replace('href="docs/', 'href="')
    for ch in CHANNEL_DIRS:
        out = out.replace(f'href="{ch}/', f'href="../{ch}/')
    out = out.replace('href="vendor/', 'href="../vendor/')
    out = out.replace('src="vendor/', 'src="../vendor/')
    return out


def check_md_links(md_path: Path, root_override: Path | None = None) -> int:
    base = md_path.parent
    slash_root = root_override or REPO
    txt = md_path.read_text(encoding="utf-8")
    checked = 0
    for m in re.finditer(r"\]\(([^)]+)\)", txt):
        t = m.group(1).strip()
        if t.startswith(("http://", "https://", "#", "mailto:")):
            continue
        clean_t = unquote(t.split("#")[0]).strip()
        if not clean_t:
            continue
        target = (slash_root / clean_t.lstrip("/")) if clean_t.startswith("/") else (base / clean_t)
        if not target.exists():
            raise FileNotFoundError(f"Broken relative link in {md_path}: {t} -> {target}")
        checked += 1
    return checked


def check_html_links(html_path: Path) -> int:
    base = html_path.parent
    txt = html_path.read_text(encoding="utf-8")
    # Strip <script> blocks before scanning static href/src attributes
    no_script = re.sub(r"<script\b[^>]*>.*?</script>", "", txt, flags=re.DOTALL | re.IGNORECASE)
    checked = 0
    for m in re.finditer(r'\b(?:href|src|poster)="([^"]+)"', no_script):
        t = m.group(1).strip()
        if t.startswith(("http://", "https://", "#", "mailto:", "data:", "javascript:")):
            continue
        # Handle ../#/docs/... Docsify hash jump
        if "#/" in t:
            prefix, frag = t.split("#/", 1)
            target_dir = (base / prefix).resolve()
            md_cand = (target_dir / frag).with_suffix(".md")
            if not md_cand.exists():
                raise FileNotFoundError(f"Broken Docsify hash route in {html_path}: {t} -> {md_cand}")
            checked += 1
            continue
        clean_t = unquote(t.split("#")[0].split("?")[0]).strip()
        if not clean_t:
            continue
        target = (REPO / clean_t.lstrip("/")) if clean_t.startswith("/") else (base / clean_t)
        if not target.exists():
            raise FileNotFoundError(f"Broken HTML link/asset in {html_path}: {t} -> {target}")
        checked += 1
    return checked


def main() -> None:
    (DOCS / "README.md").write_text(transform_for_docs_md((REPO / "README.md").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "_sidebar.md").write_text(transform_for_docs_sidebar((REPO / "_sidebar.md").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "index.html").write_text(transform_for_docs_html((REPO / "index.html").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "404.html").write_text(transform_for_docs_html((REPO / "404.html").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "LICENSE").write_text((REPO / "LICENSE").read_text(encoding="utf-8"), encoding="utf-8")

    md_cnt = 0
    for md, r_ov in [
        (REPO / "README.md", REPO),
        (REPO / "_sidebar.md", REPO),
        (DOCS / "README.md", DOCS),
        (DOCS / "_sidebar.md", DOCS),
        (REPO / "ipc-core-benchmark" / "README.md", REPO),
        (REPO / "ipc-core-benchmark" / "docs" / "MATHEMATICAL_SPEC.md", REPO),
        (REPO / "formal-verification" / "README.md", REPO),
        (DOCS / "Phase_Spectrum_PhyNonIID.md", REPO),
        (DOCS / "Systems_Laws_Isomorphism_Atlas.md", REPO),
    ]:
        md_cnt += check_md_links(md, r_ov)

    html_cnt = 0
    for hp in [
        REPO / "index.html",
        REPO / "404.html",
        DOCS / "index.html",
        DOCS / "404.html",
        REPO / "map" / "index.html",
        REPO / "atlas" / "index.html",
        REPO / "3d" / "index.html",
        REPO / "3d" / "spatio-temporal-net.html",
        REPO / "3d" / "phase-spectrum.html",
        REPO / "3d" / "hospital-factory.html",
        REPO / "3d" / "tree-vs-coupled.html",
        REPO / "videos" / "index.html",
        REPO / "en" / "index.html",
        REPO / "demo" / "index.html",
    ]:
        html_cnt += check_html_links(hp)

    print(f"[SYNC & LINK AUDIT OK] Verified {md_cnt} Markdown links + {html_cnt} HTML links/assets with 0 broken targets.")


if __name__ == "__main__":
    main()
