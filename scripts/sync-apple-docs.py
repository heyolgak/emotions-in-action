#!/usr/bin/env python3
"""Seed docs/apple/ from Apple's DocC JSON API.

Apple's HIG and Technology Overview pages are SPAs whose content lives in
sibling JSON documents under /tutorials/data/<path>.json. We fetch that JSON
and render the DocC content model to GitHub-flavored markdown.

Usage: python3 scripts/sync-apple-docs.py
Re-run after major Apple updates (typically post-WWDC).
"""
from __future__ import annotations

import json
import sys
import urllib.request
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = REPO_ROOT / "docs" / "apple"

HIG_PAGES = [
    "https://developer.apple.com/design/human-interface-guidelines/",
    "https://developer.apple.com/design/human-interface-guidelines/designing-for-ios",
    "https://developer.apple.com/design/human-interface-guidelines/tab-bars",
    "https://developer.apple.com/design/human-interface-guidelines/navigation-bars",
    "https://developer.apple.com/design/human-interface-guidelines/sheets",
    "https://developer.apple.com/design/human-interface-guidelines/buttons",
    "https://developer.apple.com/design/human-interface-guidelines/lists-and-tables",
    "https://developer.apple.com/design/human-interface-guidelines/materials",
    "https://developer.apple.com/design/human-interface-guidelines/typography",
    "https://developer.apple.com/design/human-interface-guidelines/color",
    "https://developer.apple.com/design/human-interface-guidelines/accessibility",
]

LIQUID_GLASS_PAGES = [
    "https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass",
]


def page_url_to_json_url(page_url: str) -> str:
    path = page_url.removeprefix("https://developer.apple.com/").rstrip("/")
    return f"https://developer.apple.com/tutorials/data/{path}.json"


def page_url_to_slug(page_url: str) -> str:
    trimmed = page_url.rstrip("/").rsplit("/", 1)[-1]
    return trimmed or "index"


def fetch_json(url: str) -> dict:
    req = urllib.request.Request(url, headers={"User-Agent": "sync-apple-docs/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)


def render_inline(items: list, refs: dict) -> str:
    out = []
    for item in items or []:
        t = item.get("type")
        if t == "text":
            out.append(item.get("text", ""))
        elif t == "strong":
            out.append(f"**{render_inline(item.get('inlineContent', []), refs)}**")
        elif t == "emphasis":
            out.append(f"*{render_inline(item.get('inlineContent', []), refs)}*")
        elif t == "codeVoice":
            out.append(f"`{item.get('code', '')}`")
        elif t == "reference":
            ref = refs.get(item.get("identifier", ""), {})
            title = ref.get("title") or item.get("identifier", "")
            url = ref.get("url", "")
            if url.startswith("/"):
                url = "https://developer.apple.com" + url
            out.append(f"[{title}]({url})" if url else title)
        elif t == "link":
            out.append(f"[{item.get('title', item.get('destination', ''))}]({item.get('destination', '')})")
        elif t == "image":
            ref = refs.get(item.get("identifier", ""), {})
            variants = ref.get("variants", [])
            src = variants[0].get("url", "") if variants else ""
            if src.startswith("/"):
                src = "https://developer.apple.com" + src
            alt = ref.get("alt") or ref.get("title") or ""
            out.append(f"![{alt}]({src})")
        elif t == "icon":
            pass
    return "".join(out)


def render_blocks(blocks: list, refs: dict, depth: int = 0) -> str:
    lines: list[str] = []
    for blk in blocks or []:
        t = blk.get("type") or blk.get("kind")
        if t == "heading":
            level = max(1, min(6, blk.get("level", 2)))
            lines.append(f"{'#' * level} {blk.get('text', '')}")
            lines.append("")
        elif t == "paragraph":
            text = render_inline(blk.get("inlineContent", []), refs).strip()
            if text:
                lines.append(text)
                lines.append("")
        elif t == "unorderedList":
            for it in blk.get("items", []):
                sub = render_blocks(it.get("content", []), refs, depth + 1).rstrip()
                if not sub:
                    continue
                sub_lines = sub.splitlines()
                lines.append(f"{'  ' * depth}- {sub_lines[0]}")
                for sl in sub_lines[1:]:
                    lines.append(f"{'  ' * depth}  {sl}")
            lines.append("")
        elif t == "orderedList":
            for i, it in enumerate(blk.get("items", []), 1):
                sub = render_blocks(it.get("content", []), refs, depth + 1).rstrip()
                if not sub:
                    continue
                sub_lines = sub.splitlines()
                lines.append(f"{'  ' * depth}{i}. {sub_lines[0]}")
                for sl in sub_lines[1:]:
                    lines.append(f"{'  ' * depth}   {sl}")
            lines.append("")
        elif t == "aside":
            style = blk.get("style", "note").capitalize()
            inner = render_blocks(blk.get("content", []), refs, depth).strip()
            lines.append(f"> **{style}**")
            for ln in inner.splitlines():
                lines.append(f"> {ln}")
            lines.append("")
        elif t == "codeListing":
            syntax = blk.get("syntax") or ""
            lines.append(f"```{syntax}")
            lines.extend(blk.get("code", []))
            lines.append("```")
            lines.append("")
        elif t == "table":
            rows = blk.get("rows") or []
            for ri, row in enumerate(rows):
                cells = [render_blocks(cell, refs).strip().replace("\n", " ") for cell in row]
                lines.append("| " + " | ".join(cells) + " |")
                if ri == 0:
                    lines.append("| " + " | ".join("---" for _ in cells) + " |")
            lines.append("")
        elif t == "content":  # nested content section
            lines.append(render_blocks(blk.get("content", []), refs, depth))
        elif t == "row":
            for col in blk.get("columns", []):
                lines.append(render_blocks(col.get("content", []), refs, depth))
    return "\n".join(lines)


def render_topic_sections(sections: list, refs: dict) -> str:
    if not sections:
        return ""
    out = ["## Topics", ""]
    for sec in sections:
        title = sec.get("title")
        if title:
            out.append(f"### {title}")
            out.append("")
        for ident in sec.get("identifiers", []):
            ref = refs.get(ident, {})
            title = ref.get("title", ident)
            url = ref.get("url", "")
            if url.startswith("/"):
                url = "https://developer.apple.com" + url
            abstract = render_inline(ref.get("abstract", []), refs).strip()
            line = f"- [{title}]({url})" if url else f"- {title}"
            if abstract:
                line += f" — {abstract}"
            out.append(line)
        out.append("")
    return "\n".join(out)


def render_page(page_url: str, doc: dict) -> str:
    meta = doc.get("metadata", {})
    refs = doc.get("references", {})
    title = meta.get("title", page_url)
    parts = [f"# {title}", "", f"Source: <{page_url}>", ""]
    abstract = render_inline(doc.get("abstract", []), refs).strip()
    if abstract:
        parts.extend([abstract, ""])
    for section in doc.get("primaryContentSections", []):
        if section.get("kind") == "content":
            parts.append(render_blocks(section.get("content", []), refs))
    topics = render_topic_sections(doc.get("topicSections", []), refs)
    if topics:
        parts.append(topics)
    return "\n".join(parts).rstrip() + "\n"


def seed(pages: list[str], subdir: str) -> list[tuple[Path, int, str]]:
    out_dir = OUT_DIR / subdir
    out_dir.mkdir(parents=True, exist_ok=True)
    results: list[tuple[Path, int, str]] = []
    for page_url in pages:
        slug = page_url_to_slug(page_url)
        out_path = out_dir / f"{slug}.md"
        json_url = page_url_to_json_url(page_url)
        try:
            doc = fetch_json(json_url)
        except Exception as e:
            results.append((out_path, 0, f"FETCH FAILED: {e}"))
            continue
        md = render_page(page_url, doc)
        out_path.write_text(md, encoding="utf-8")
        body = md.split("\n", 4)[-1].strip()
        status = "OK" if len(body) > 200 else "EMPTY/THIN"
        results.append((out_path, len(md), status))
        print(f"  {status:10s} {len(md):>6d} bytes  {out_path.relative_to(REPO_ROOT)}")
    return results


def main() -> int:
    print(f"Seeding {OUT_DIR.relative_to(REPO_ROOT)}/ from DocC JSON")
    print("HIG:")
    hig = seed(HIG_PAGES, "hig")
    print("Liquid Glass:")
    lg = seed(LIQUID_GLASS_PAGES, "liquid-glass")
    all_results = hig + lg
    bad = [r for r in all_results if r[2] != "OK"]
    print()
    print(f"Done. {len(all_results) - len(bad)}/{len(all_results)} pages OK.")
    if bad:
        print("Pages needing attention:")
        for path, size, status in bad:
            print(f"  {status}: {path.relative_to(REPO_ROOT)} ({size} bytes)")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
