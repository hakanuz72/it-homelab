"""Checks that every link between pages, and to a heading on a page, still works.

Run with: python tests/check_links.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def read(page):
    return re.sub(r"```.*?```", "", page.read_text(encoding="utf-8"), flags=re.S)


def headings(page):
    """The names GitHub gives to headings, such as "Fix A: fan" -> "fix-a-fan"."""
    found = re.findall(r"^#+ (.+)$", read(page), re.M)
    return {re.sub(r"[^\w\- ]", "", title.strip().lower()).replace(" ", "-") for title in found}


def main():
    count, broken = 0, []
    for page in sorted(ROOT.rglob("*.md")):
        for link in re.findall(r"\]\(([^)]+)\)", read(page)):
            if re.match(r"https?://|mailto:", link):
                continue
            count += 1
            name, _, heading = link.partition("#")
            target = (page.parent / name).resolve() if name else page
            if not target.exists() or (heading and heading not in headings(target)):
                broken.append(f"{page.relative_to(ROOT)}: {link}")
    print(f"{count} links between pages, {len(broken)} broken")
    print(*broken, sep="\n")
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main())
