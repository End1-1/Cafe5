#!/usr/bin/env python3
"""
Import Docs/Flint Word.docx kitchen menu into c_groups / c_goods / c_menu.

Does NOT wipe the bar:
  - never DELETE all goods
  - optional --force removes only groups with f_class=2 (kitchen) and their goods/menu

Defaults:
  c_groups.f_class = 2
  c_menu.f_print1  = 'kit'

Usage:
  python Docs/import_flint_kitchen.py --sql Docs/flint_kitchen_menu.sql
  python Docs/import_flint_kitchen.py --force --sql Docs/flint_kitchen_menu.sql
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

try:
    from docx import Document
except ImportError:
    print("pip install python-docx", file=sys.stderr)
    raise

ROOT = Path(__file__).resolve().parent
DEFAULT_DOCX = ROOT / "Flint Word.docx"

PRICE_RE = re.compile(
    r"^(?:\d+[.)]\s*)?(.+?)[\s\-–—]+(\d{3,5})\s*$",
    re.UNICODE,
)


def clean(s: str) -> str:
    return re.sub(r"\s+", " ", (s or "").strip())


def sql_str(s: str) -> str:
    return "'" + s.replace("\\", "\\\\").replace("'", "''") + "'"


def _var(name: str) -> str:
    # Keep ASCII-ish var names for user variables
    v = re.sub(r"[^a-zA-Z0-9]+", "_", name).strip("_").lower()
    if not v:
        v = "cat"
    if v[0].isdigit():
        v = "c_" + v
    # Armenian names collapse to empty after ASCII filter — use hash
    if not re.search(r"[a-zA-Z]", v):
        v = "cat_" + format(abs(hash(name)) % 10_000_000, "d")
    return v[:40]


def parse_docx(path: Path) -> list[dict]:
    doc = Document(path)
    items: list[dict] = []
    cat: str | None = None
    queue = 0

    for p in doc.paragraphs:
        text = clean(p.text)
        if not text:
            continue
        style = (p.style.name if p.style else "") or ""

        m = PRICE_RE.match(text)
        if style.startswith("Heading 1"):
            cat = text[:32]
            continue

        # Section titles without price (Խավարտ, Բաո)
        if not m and style in ("Normal", "Heading 2"):
            cat = text[:32]
            continue

        if not m:
            continue

        name = clean(m.group(1))
        name = re.sub(r"^\d+[.)]\s*", "", name).strip()
        price = float(m.group(2))
        if not cat:
            cat = "Kitchen"
        queue += 10
        items.append({"category": cat[:32], "name": name, "price": price, "queue": queue})

    return items


def build_sql(
    items: list[dict],
    *,
    menu_id: int,
    store_id: int,
    unit_id: int,
    printer: str,
    goods_type: int,
    group_class: int,
    taxdept: int,
    adgcode: str,
    force: bool,
) -> str:
    cats: list[str] = []
    for it in items:
        if it["category"] not in cats:
            cats.append(it["category"])

    lines: list[str] = []
    lines.append("-- Flint kitchen menu (from Docs/Flint Word.docx)")
    lines.append("-- Tables: c_groups (f_class=2) / c_goods / c_menu (f_print1=kit)")
    lines.append(f"-- Goods: {len(items)}, groups: {len(cats)}")
    lines.append("-- BAR IS NOT TOUCHED. --force only removes previous kitchen (f_class=2).")
    lines.append("SET NAMES utf8mb4;")
    lines.append("SET FOREIGN_KEY_CHECKS = 0;")
    lines.append("START TRANSACTION;")
    lines.append("")

    if force:
        lines.append("-- Remove previous kitchen only (f_class = 2)")
        lines.append(
            "DELETE mm FROM c_menu mm "
            "INNER JOIN c_goods g ON g.f_id = mm.f_dish "
            "INNER JOIN c_groups gr ON gr.f_id = g.f_group "
            f"WHERE gr.f_class = {group_class};"
        )
        lines.append(
            "DELETE sl FROM c_stoplist sl "
            "INNER JOIN c_goods g ON g.f_id = sl.f_dish "
            "INNER JOIN c_groups gr ON gr.f_id = g.f_group "
            f"WHERE gr.f_class = {group_class};"
        )
        lines.append(
            "DELETE gi FROM c_goods_images gi "
            "INNER JOIN c_goods g ON g.f_id = gi.f_id "
            "INNER JOIN c_groups gr ON gr.f_id = g.f_group "
            f"WHERE gr.f_class = {group_class};"
        )
        lines.append(
            "DELETE ms FROM c_goods_multiscancode ms "
            "INNER JOIN c_goods g ON g.f_id = ms.f_goods "
            "INNER JOIN c_groups gr ON gr.f_id = g.f_group "
            f"WHERE gr.f_class = {group_class};"
        )
        lines.append(
            "DELETE cc FROM c_goods_complectation cc "
            "INNER JOIN c_goods g ON g.f_id = cc.f_base "
            "INNER JOIN c_groups gr ON gr.f_id = g.f_group "
            f"WHERE gr.f_class = {group_class};"
        )
        lines.append(
            "DELETE g FROM c_goods g "
            "INNER JOIN c_groups gr ON gr.f_id = g.f_group "
            f"WHERE gr.f_class = {group_class};"
        )
        lines.append(f"DELETE FROM c_groups WHERE f_class = {group_class};")
        lines.append("")

    lines.append(f"-- Ensure menu id={menu_id}")
    lines.append(
        "INSERT INTO c_menu_names (f_id, f_name, f_dateStart, f_dateEnd, f_comment, f_enabled) "
        f"SELECT {menu_id}, 'Հիմնական', CURRENT_DATE(), DATE_ADD(CURRENT_DATE(), INTERVAL 10 YEAR), '', 1 "
        f"FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_menu_names WHERE f_id={menu_id});"
    )
    lines.append("")
    lines.append(f"-- Ensure store id={store_id}")
    lines.append(
        f"INSERT INTO c_storages (f_id, f_name) SELECT {store_id}, 'Պահեստ' "
        f"FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_storages WHERE f_id={store_id});"
    )
    lines.append("")
    lines.append(f"-- Ensure unit id={unit_id}")
    lines.append(
        f"INSERT INTO c_units (f_id, f_name, f_fullname) SELECT {unit_id}, 'հատ', 'հատ' "
        f"FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_units WHERE f_id={unit_id});"
    )
    lines.append("")
    lines.append(f"-- Service printer '{printer}'")
    lines.append(
        f"INSERT INTO d_printers (f_name) SELECT {sql_str(printer)} FROM DUAL "
        f"WHERE NOT EXISTS (SELECT 1 FROM d_printers WHERE f_name={sql_str(printer)});"
    )
    lines.append("")

    # Stable vars even for Armenian category names
    cat_vars = {cat: f"kit_{i}" for i, cat in enumerate(cats, start=1)}

    lines.append(f"-- Kitchen groups (f_class={group_class})")
    for i, cat in enumerate(cats, start=1):
        var = cat_vars[cat]
        lines.append(
            "INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) "
            f"VALUES ({sql_str(cat)}, {taxdept}, {sql_str(adgcode)}, {i * 10}, {group_class});"
        )
        lines.append(f"SET @{var} = LAST_INSERT_ID();")
    lines.append("")

    lines.append("-- Kitchen goods + menu prices")
    for it in items:
        var = cat_vars[it["category"]]
        lines.append(
            "INSERT INTO c_goods ("
            "f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, "
            "f_enabled, f_service, f_queue, f_color, f_candiscount, f_data"
            ") VALUES ("
            f"{goods_type}, @{var}, {unit_id}, {sql_str(it['name'])}, "
            f"{it['price']:.2f}, 0, 1, 1, {it['queue']}, -1, 1, "
            "'{\"f_count_service\":true,\"f_count_discount\":true}'"
            ");"
        )
        lines.append("SET @goods_id = LAST_INSERT_ID();")
        lines.append(
            "INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) "
            f"VALUES ({menu_id}, @goods_id, {it['price']:.2f}, {store_id}, {sql_str(printer)}, '', 1, 0);"
        )
        lines.append("")

    lines.append(
        "INSERT INTO s_app (f_app, f_version) VALUES ('menu', '1') "
        "ON DUPLICATE KEY UPDATE f_version = CAST(CAST(f_version AS UNSIGNED) + 1 AS CHAR);"
    )
    lines.append("")
    lines.append("COMMIT;")
    lines.append("SET FOREIGN_KEY_CHECKS = 1;")
    lines.append("")
    lines.append(
        "SELECT 'bar_groups' AS t, COUNT(*) AS c FROM c_groups WHERE f_class IS NULL OR f_class <> 2 "
        "UNION ALL SELECT 'kit_groups', COUNT(*) FROM c_groups WHERE f_class = 2 "
        "UNION ALL SELECT 'goods', COUNT(*) FROM c_goods "
        "UNION ALL SELECT 'menu', COUNT(*) FROM c_menu;"
    )
    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser(description="Import Flint kitchen Word menu (keeps bar)")
    ap.add_argument("--docx", default=str(DEFAULT_DOCX))
    ap.add_argument("--sql", metavar="FILE")
    ap.add_argument("--force", action="store_true", help="Replace previous kitchen (f_class=2) only")
    ap.add_argument("--menu", type=int, default=1)
    ap.add_argument("--store", type=int, default=1)
    ap.add_argument("--unit", type=int, default=1)
    ap.add_argument("--printer", default="kit")
    ap.add_argument("--class", type=int, default=2, dest="group_class")
    ap.add_argument("--type", type=int, default=1, dest="goods_type")
    ap.add_argument("--taxdept", type=int, default=1)
    ap.add_argument("--adgcode", default="56.10")
    args = ap.parse_args()

    items = parse_docx(Path(args.docx))
    if not items:
        print("No items parsed from", args.docx, file=sys.stderr)
        return 1

    print(f"Parsed {len(items)} kitchen dishes in {len({i['category'] for i in items})} groups:")
    by_cat: dict[str, int] = {}
    for it in items:
        by_cat[it["category"]] = by_cat.get(it["category"], 0) + 1
    for cat, n in by_cat.items():
        print(f"  {cat}: {n}")

    sql = build_sql(
        items,
        menu_id=args.menu,
        store_id=args.store,
        unit_id=args.unit,
        printer=args.printer,
        goods_type=args.goods_type,
        group_class=args.group_class,
        taxdept=args.taxdept,
        adgcode=args.adgcode,
        force=args.force,
    )

    if args.sql:
        Path(args.sql).write_text(sql, encoding="utf-8")
        print(f"Wrote {args.sql}")
    else:
        print("Dry-run. Pass --sql Docs/flint_kitchen_menu.sql")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
