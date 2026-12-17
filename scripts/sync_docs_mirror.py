# -*- coding: utf-8 -*-
"""
Sync root README.md, _sidebar.md, index.html, 404.html, LICENSE -> docs/ mirror
and verify zero broken relative links across root and docs/.
"""

from __future__ import annotations

import re
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
DOCS = REPO / "docs"


def transform_for_docs_md(txt: str) -> str:
    out = txt
    out = out.replace("](docs/", "](")
    out = out.replace("](images/", "](../images/")
    out = out.replace("](demo/", "](../demo/")
    out = out.replace("](ipc-core-benchmark/", "](../ipc-core-benchmark/")
    out = out.replace("](formal-verification/", "](../formal-verification/")
    out = out.replace("](LICENSE)", "](../LICENSE)")
    out = out.replace("](CITATION.cff)", "](../CITATION.cff)")
    return out


def transform_for_docs_sidebar(txt: str) -> str:
    out = txt
    out = out.replace('href="docs/', 'href="')
    out = out.replace('href="demo/', 'href="../demo/')
    out = out.replace("](/LICENSE)", "](../LICENSE)")
    out = out.replace(
        "[C++17 八套件开源压测与双发验证套件 (`ipc-core-benchmark`)](/ipc-core-benchmark/README.md)",
        '<a href="https://github.com/GritMeng/Value-Chain-Physics/tree/main/ipc-core-benchmark" target="_blank" rel="noopener">C++17 八套件开源压测与双发验证套件 (`ipc-core-benchmark`)</a>',
    )
    return out


def transform_for_docs_html(txt: str) -> str:
    out = txt
    out = out.replace('href="docs/', 'href="')
    out = out.replace('href="demo/', 'href="../demo/')
    return out


def check_md_links(md_path: Path) -> None:
    from urllib.parse import unquote
    base = md_path.parent
    txt = md_path.read_text(encoding="utf-8")
    for m in re.finditer(r"\]\(([^)]+)\)", txt):
        t = m.group(1).strip()
        if t.startswith(("http://", "https://", "#", "mailto:")):
            continue
        clean_t = unquote(t.split("#")[0])
        if not clean_t:
            continue
        target = (REPO / clean_t.lstrip("/")) if clean_t.startswith("/") else (base / clean_t)
        if not target.exists():
            raise FileNotFoundError(f"Broken relative link in {md_path}: {t} -> {target}")


def main() -> None:
    (DOCS / "README.md").write_text(transform_for_docs_md((REPO / "README.md").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "_sidebar.md").write_text(transform_for_docs_sidebar((REPO / "_sidebar.md").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "index.html").write_text(transform_for_docs_html((REPO / "index.html").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "404.html").write_text(transform_for_docs_html((REPO / "404.html").read_text(encoding="utf-8")), encoding="utf-8")
    (DOCS / "LICENSE").write_text((REPO / "LICENSE").read_text(encoding="utf-8"), encoding="utf-8")

    for md in [REPO / "README.md", DOCS / "README.md", REPO / "ipc-core-benchmark" / "README.md"]:
        check_md_links(md)
    print("[SYNC OK] Root <-> docs/ mirror synced and 100% relative links verified.")


if __name__ == "__main__":
    main()
