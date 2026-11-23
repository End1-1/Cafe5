# -*- coding: utf-8 -*-
"""Fill empty or still-English translations in FrontDesk_ru.ts from ru_dict.json."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DICT = json.loads((ROOT / "ru_dict.json").read_text(encoding="utf-8"))
RU_PATH = ROOT / "FrontDesk_ru.ts"

MSG = re.compile(
    r"(<message(?:\s[^>]*)?>\s*(?:<location[^>]*/>\s*)*<source>)(.*?)(</source>\s*)"
    r"(<translation(?:\s[^>]*)?>)(.*?)(</translation>)",
    re.S,
)


def unescape_xml(s: str) -> str:
    return (
        s.replace("&amp;", "&")
        .replace("&lt;", "<")
        .replace("&gt;", ">")
        .replace("&quot;", '"')
        .replace("&apos;", "'")
    )


def escape_xml(s: str) -> str:
    return (
        s.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
    )


def main() -> None:
    text = RU_PATH.read_text(encoding="utf-8")
    filled = 0

    def repl(m: re.Match) -> str:
        nonlocal filled
        src = unescape_xml(m.group(2))
        open_tr = m.group(4)
        current = unescape_xml(m.group(5)).strip()
        unfinished = "unfinished" in open_tr or current == ""
        same = current == src
        translated = DICT.get(src)
        if translated is None or not (unfinished or same):
            return m.group(0)
        if translated == current and "unfinished" not in open_tr:
            return m.group(0)
        filled += 1
        return (
            m.group(1)
            + m.group(2)
            + m.group(3)
            + "<translation>"
            + escape_xml(translated)
            + m.group(6)
        )

    new_text = MSG.sub(repl, text)
    RU_PATH.write_text(new_text, encoding="utf-8")
    print(f"filled {filled}")


if __name__ == "__main__":
    main()
