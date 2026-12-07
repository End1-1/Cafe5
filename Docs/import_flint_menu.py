#!/usr/bin/env python3
"""
Import Docs/flint.xlsx into Picasso goods + waiter menu.

Modern schema (what FrontDesk «Товары» and Waiter use):
  c_groups
  c_goods   (f_type=1)
  c_menu + c_menu_names
  d_printers 'Bar' if missing

Usage:
  python Docs/import_flint_menu.py --sql Docs/flint_menu.sql
  python Docs/import_flint_menu.py --host HOST --user USER --password PASS --database DB --apply
  python Docs/import_flint_menu.py --host ... --apply --force   # wipe c_menu/c_goods/c_groups first
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

try:
    import openpyxl
except ImportError:
    print("pip install openpyxl", file=sys.stderr)
    raise

ROOT = Path(__file__).resolve().parent
DEFAULT_XLSX = ROOT / "flint.xlsx"

SHEET_CATEGORY = {
    "cocktail": "Cocktail",
    "coffee": "Coffee",
    "soft drinks beer": "Soft drinks / Beer",
    "tea": "Tea",
    "fresh juice": "Fresh juice",
}

# c_groups.f_name is varchar(32)
CAT_ALIASES = {
    "Cognac/Brandy/Pisco & Spirit Drink": "Cognac / Brandy",
}


def clean(s) -> str:
    if s is None:
        return ""
    return re.sub(r"\s+", " ", str(s)).strip()


def sql_str(s: str) -> str:
    return "'" + s.replace("\\", "\\\\").replace("'", "''") + "'"


def parse_xlsx(path: Path) -> list[dict]:
    wb = openpyxl.load_workbook(path, data_only=True)
    rows: list[dict] = []
    queue = 0

    for sheet_name in wb.sheetnames:
        ws = wb[sheet_name]
        sheet_key = sheet_name.strip().lower()
        fixed_cat = SHEET_CATEGORY.get(sheet_key)
        current_subcat = None
        by_50ml = False

        for row in ws.iter_rows(min_row=1, max_col=2, values_only=True):
            name_raw, price = row[0], row[1]
            name = clean(name_raw)
            if not name:
                continue

            price_text = clean(price) if isinstance(price, str) else ""
            if price_text and re.search(r"price", price_text, re.I):
                current_subcat = CAT_ALIASES.get(name, name)
                if len(current_subcat) > 32:
                    current_subcat = current_subcat[:32].rstrip()
                by_50ml = "50" in price_text
                continue

            if name.lower() in ("cocktail name", "name", "product name"):
                continue

            if not isinstance(price, (int, float)):
                continue

            if fixed_cat:
                cat = fixed_cat
                dish = name
            else:
                cat = current_subcat or sheet_name.strip()
                dish = name
                if by_50ml and "50" not in dish.lower() and "ml" not in dish.lower():
                    dish = f"{dish} 50ml"

            if dish.lower() == "long island":
                dish = "Long Island"

            queue += 10
            rows.append(
                {
                    "category": cat[:32],
                    "name": dish,
                    "price": float(price),
                    "queue": queue,
                }
            )

    return rows


def _var(name: str) -> str:
    v = re.sub(r"[^a-zA-Z0-9]+", "_", name).strip("_").lower()
    if not v or v[0].isdigit():
        v = "c_" + v
    return v[:40]


def build_sql(
    items: list[dict],
    *,
    menu_id: int,
    store_id: int,
    unit_id: int,
    printer: str,
    goods_type: int,
    taxdept: int,
    adgcode: str,
    force: bool,
) -> str:
    cats: list[str] = []
    for it in items:
        if it["category"] not in cats:
            cats.append(it["category"])

    lines: list[str] = []
    lines.append("-- Flint menu import (from Docs/flint.xlsx)")
    lines.append("-- Tables: c_groups / c_goods / c_menu  (FrontDesk Товары + Waiter)")
    lines.append(f"-- Goods: {len(items)}, groups: {len(cats)}, type={goods_type}")
    lines.append("SET NAMES utf8mb4;")
    lines.append("SET FOREIGN_KEY_CHECKS = 0;")
    lines.append("START TRANSACTION;")
    lines.append("")

    if force:
        lines.append("-- --force: wipe menu goods/groups")
        lines.append("DELETE FROM c_menu;")
        lines.append("DELETE FROM c_stoplist;")
        lines.append("DELETE FROM c_goods_complectation;")
        lines.append("DELETE FROM c_goods_images;")
        lines.append("DELETE FROM c_goods_multiscancode;")
        lines.append("DELETE FROM c_goods;")
        lines.append("DELETE FROM c_groups;")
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
    lines.append(f"-- Ensure unit id={unit_id} (piece)")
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

    lines.append("-- Groups (c_groups)")
    for i, cat in enumerate(cats, start=1):
        lines.append(
            "INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) "
            f"VALUES ({sql_str(cat)}, {taxdept}, {sql_str(adgcode)}, {i * 10});"
        )
        lines.append(f"SET @g_{_var(cat)} = LAST_INSERT_ID();")
    lines.append("")

    lines.append("-- Goods (c_goods) + menu prices (c_menu)")
    for it in items:
        var = _var(it["category"])
        # f_type=1 — Товар (appears in FrontDesk goods + Waiter menu)
        lines.append(
            "INSERT INTO c_goods ("
            "f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, "
            "f_enabled, f_service, f_queue, f_color, f_candiscount, f_data"
            ") VALUES ("
            f"{goods_type}, @g_{var}, {unit_id}, {sql_str(it['name'])}, "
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

    lines.append("-- Bump menu cache version")
    lines.append(
        "INSERT INTO s_app (f_app, f_version) VALUES ('menu', '1') "
        "ON DUPLICATE KEY UPDATE f_version = CAST(CAST(f_version AS UNSIGNED) + 1 AS CHAR);"
    )
    lines.append("")
    lines.append("COMMIT;")
    lines.append("SET FOREIGN_KEY_CHECKS = 1;")
    lines.append("")
    lines.append(
        "SELECT 'groups' AS t, COUNT(*) AS c FROM c_groups "
        "UNION ALL SELECT 'goods', COUNT(*) FROM c_goods "
        "UNION ALL SELECT 'menu', COUNT(*) FROM c_menu;"
    )
    return "\n".join(lines)


def _split_sql(sql: str) -> list[str]:
    out: list[str] = []
    buf: list[str] = []
    for line in sql.splitlines():
        if line.strip().startswith("--"):
            continue
        buf.append(line)
        if ";" in line:
            chunk = "\n".join(buf)
            parts = chunk.split(";")
            for p in parts[:-1]:
                if p.strip():
                    out.append(p.strip())
            buf = [parts[-1]] if parts[-1].strip() else []
    if "".join(buf).strip():
        out.append("".join(buf).strip())
    return out


def apply_mysql(sql: str, args: argparse.Namespace) -> None:
    try:
        import pymysql
    except ImportError:
        print("pip install pymysql  (or use --sql and run the file in mysql client)", file=sys.stderr)
        raise SystemExit(1)

    conn = pymysql.connect(
        host=args.host,
        port=args.port,
        user=args.user,
        password=args.password,
        database=args.database,
        charset="utf8mb4",
        autocommit=False,
    )
    try:
        with conn.cursor() as cur:
            if not args.force:
                cur.execute("SELECT COUNT(*) FROM c_goods")
                n = cur.fetchone()[0]
                if n:
                    raise SystemExit(
                        f"ABORT: c_goods already has {n} rows. "
                        "Pass --force to wipe c_menu/c_goods/c_groups and reimport."
                    )
            for stmt in _split_sql(sql):
                if not stmt.strip():
                    continue
                cur.execute(stmt)
            conn.commit()
            cur.execute(
                "SELECT 'groups' AS t, COUNT(*) AS c FROM c_groups "
                "UNION ALL SELECT 'goods', COUNT(*) FROM c_goods "
                "UNION ALL SELECT 'menu', COUNT(*) FROM c_menu"
            )
            for row in cur.fetchall():
                print(f"{row[0]}: {row[1]}")
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def main() -> int:
    ap = argparse.ArgumentParser(description="Import flint.xlsx into c_goods / c_menu")
    ap.add_argument("--xlsx", default=str(DEFAULT_XLSX))
    ap.add_argument("--sql", metavar="FILE", help="Write SQL to FILE")
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--force", action="store_true", help="Wipe c_menu/c_goods/c_groups first")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=3306)
    ap.add_argument("--user", default="root")
    ap.add_argument("--password", default="")
    ap.add_argument("--database", default="")
    ap.add_argument("--menu", type=int, default=1)
    ap.add_argument("--store", type=int, default=1)
    ap.add_argument("--unit", type=int, default=1)
    ap.add_argument("--printer", default="Bar")
    ap.add_argument("--type", type=int, default=1, dest="goods_type", help="c_goods.f_type (1=товар)")
    ap.add_argument("--taxdept", type=int, default=1)
    ap.add_argument("--adgcode", default="56.10")
    args = ap.parse_args()

    items = parse_xlsx(Path(args.xlsx))
    if not items:
        print("No items parsed from", args.xlsx, file=sys.stderr)
        return 1

    print(f"Parsed {len(items)} goods in {len({i['category'] for i in items})} groups:")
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
        taxdept=args.taxdept,
        adgcode=args.adgcode,
        force=args.force,
    )

    if args.sql:
        Path(args.sql).write_text(sql, encoding="utf-8")
        print(f"Wrote {args.sql}")

    if args.apply:
        if not args.database:
            print("--database is required with --apply", file=sys.stderr)
            return 1
        apply_mysql(sql, args)
        print("Done.")
    elif not args.sql:
        print("\nDry-run only. Example:")
        print("  python Docs/import_flint_menu.py --sql Docs/flint_menu.sql")
        print("  mysql -h HOST -u USER -p DATABASE < Docs/flint_menu.sql")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
