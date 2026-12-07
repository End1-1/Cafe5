<?php
# Guest QR menu catalog (published c_qrmenu only).
# POST /engine/v2/qrmenu/menu/catalog  { "locale": "hy" }
# Auth: Bearer = $qrmenu_api_token (checked inside Catalog — name is in publicMethods).

require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../../worker/locale.php";

class Menu extends QrmenuAuth
{
    private function normalizeBlockType(string $type): string
    {
        $type = strtolower(trim($type));
        if (!in_array($type, ["grid", "list", "pricelist", "package"], true)) {
            return "grid";
        }
        return $type;
    }

    private function resolveItemPrice(array $item, ?array $dish): array
    {
        $mode = strtolower(trim((string)($item["f_price_mode"] ?? "from_menu")));
        if (!in_array($mode, ["from_menu", "fixed", "dual", "range", "none"], true)) {
            $mode = "from_menu";
        }
        $menuPrice = $dish !== null ? (float)($dish["f_price"] ?? 0) : 0.0;
        $p = $item["f_price"] !== null && $item["f_price"] !== "" ? (float)$item["f_price"] : null;
        $pMin = $item["f_price_min"] !== null && $item["f_price_min"] !== "" ? (float)$item["f_price_min"] : null;
        $pMax = $item["f_price_max"] !== null && $item["f_price_max"] !== "" ? (float)$item["f_price_max"] : null;

        if ($mode === "from_menu") {
            return [
                "f_price_mode" => "from_menu",
                "f_price" => $menuPrice,
                "f_price_min" => null,
                "f_price_max" => null,
            ];
        }
        if ($mode === "fixed") {
            return [
                "f_price_mode" => "fixed",
                "f_price" => $p !== null ? $p : $menuPrice,
                "f_price_min" => null,
                "f_price_max" => null,
            ];
        }
        if ($mode === "dual") {
            $a = $p !== null ? $p : $menuPrice;
            $b = $pMax !== null ? $pMax : $a;
            return [
                "f_price_mode" => "dual",
                "f_price" => $a,
                "f_price_min" => null,
                "f_price_max" => $b,
            ];
        }
        if ($mode === "range") {
            $lo = $pMin !== null ? $pMin : ($p !== null ? $p : $menuPrice);
            $hi = $pMax !== null ? $pMax : $lo;
            return [
                "f_price_mode" => "range",
                "f_price" => null,
                "f_price_min" => $lo,
                "f_price_max" => $hi,
            ];
        }
        return [
            "f_price_mode" => "none",
            "f_price" => null,
            "f_price_min" => null,
            "f_price_max" => null,
        ];
    }

    /** Build virtual blocks from legacy groups when c_qrmenu_blocks is empty. */
    private function legacyBlocksFromGroups(array $groupList, array $dishesByGroup): array
    {
        $blocks = [];
        foreach ($groupList as $g) {
            $gid = (int)$g["f_id"];
            $type = $this->normalizeBlockType((string)($g["f_layout"] ?? "grid"));
            if ($type !== "list") {
                $type = "grid";
            }
            $items = [];
            foreach ($dishesByGroup[$gid] ?? [] as $d) {
                $items[] = [
                    "f_id" => 0,
                    "f_kind" => "dish",
                    "f_qrmenu_id" => (int)$d["f_id"],
                    "f_dish" => (int)$d["f_dish"],
                    "f_name" => (string)$d["f_name"],
                    "f_queue" => (int)($d["f_queue"] ?? 0),
                    "f_price_mode" => "from_menu",
                    "f_price" => (float)$d["f_price"],
                    "f_price_min" => null,
                    "f_price_max" => null,
                    "f_stoplist" => (int)($d["f_stoplist"] ?? -999),
                ];
            }
            if (!$items) {
                continue;
            }
            $blocks[] = [
                "f_id" => -1 * max(1, $gid),
                "f_section_id" => (int)($g["f_qr_section"] ?? 0),
                "f_type" => $type,
                "f_name" => (string)($g["f_name"] ?? ""),
                "f_order" => (int)($g["f_order"] ?? 0),
                "f_columns" => 1,
                "f_price_mode" => "none",
                "f_price" => null,
                "f_price_min" => null,
                "f_price_max" => null,
                "f_image" => ["webp" => "", "jpeg" => ""],
                "items" => $items,
            ];
        }
        return $blocks;
    }

    public function Catalog($params)
    {
        if (!$this->auth()) {
            dieWithCode("Unauthorized", 401);
        }

        $langSettings = $this->loadPublicLangSettings();
        $enabledLocales = [];
        foreach (["hy", "ru", "en"] as $code) {
            if (!empty($langSettings["lang_" . $code])) {
                $enabledLocales[] = $code;
            }
        }
        if (!$enabledLocales) {
            $enabledLocales = ["hy"];
        }
        $locale = resolve_menu_locale($params, $enabledLocales[0]);
        if (!in_array($locale, $enabledLocales, true)) {
            $locale = $enabledLocales[0];
        }
        $groupFilter = (int)($params->group ?? 0);

        // Align cached group before catalog (dish may have moved in FrontDesk).
        $this->select(
            "UPDATE c_qrmenu q
             INNER JOIN c_goods g ON g.f_id = q.f_dish
             SET q.f_group = g.f_group
             WHERE COALESCE(q.f_group, 0) <> COALESCE(g.f_group, 0)",
            "",
            [],
            true
        );

        $sql = <<<SQL
        SELECT
            q.f_id,
            q.f_menu,
            q.f_dish,
            COALESCE(g.f_group, q.f_group) AS f_group,
            COALESCE(mm.f_price, 0) AS f_price,
            q.f_queue,
            COALESCE(NULLIF(TRIM(gr.f_qr_layout), ''), q.f_layout, 'grid') AS f_layout,
            q.f_enabled,
            q.f_image_avif,
            q.f_image_webp,
            q.f_image_jpeg,
            q.f_thumb_webp,
            q.f_thumb_jpeg,
            q.f_image_w,
            q.f_image_h,
            COALESCE(NULLIF(TRIM(gtr.f_name), ''), g.f_name) AS f_name,
            COALESCE(NULLIF(TRIM(gtr.f_description), ''), g.f_description) AS f_description,
            COALESCE(NULLIF(TRIM(grtr.f_name), ''), gr.f_name) AS f_group_name,
            COALESCE(gr.f_order, 9999) AS f_group_order,
            gr.f_qr_section,
            sec.f_num AS f_section_num,
            COALESCE(NULLIF(TRIM(sectr.f_name), ''), sec.f_name) AS f_section_name,
            COALESCE(sec.f_order, 9999) AS f_section_order,
            CAST(COALESCE(sl.f_qty, -999) AS SIGNED) AS f_stoplist
        FROM c_qrmenu q
        INNER JOIN c_goods g ON g.f_id = q.f_dish
        LEFT JOIN c_menu mm ON mm.f_menu = q.f_menu AND mm.f_dish = q.f_dish
        LEFT JOIN c_goods_tr gtr ON gtr.f_goods_id = g.f_id AND gtr.f_lang = ?
        LEFT JOIN c_groups gr ON gr.f_id = COALESCE(g.f_group, q.f_group)
        LEFT JOIN c_qrmenu_sections sec ON sec.f_id = gr.f_qr_section
        LEFT JOIN c_qrmenu_sections_tr sectr ON sectr.f_section_id = sec.f_id AND sectr.f_lang = ?
        LEFT JOIN c_groups_tr grtr ON grtr.f_group_id = gr.f_id AND grtr.f_lang = ?
        LEFT JOIN c_stoplist sl ON sl.f_dish = q.f_dish
        WHERE q.f_enabled = 1
        SQL;
        $types = "sss";
        $binds = [$locale, $locale, $locale];
        if ($groupFilter > 0) {
            $sql .= " AND COALESCE(g.f_group, q.f_group) = ? ";
            $types .= "i";
            $binds[] = $groupFilter;
        }
        $sql .= " ORDER BY COALESCE(sec.f_order, 9999),
                          CASE WHEN gr.f_qr_section IS NULL OR gr.f_qr_section = 0 THEN 1 ELSE 0 END,
                          COALESCE(gr.f_order, 9999), f_group_name,
                          COALESCE(q.f_queue, 9999), f_name, q.f_id ";

        $rows = $this->select($sql, $types, $binds)->fetch_all(MYSQLI_ASSOC);

        $sections = [];
        $hiddenSectionIds = [];
        // All QR sections (including empty — no groups/blocks yet)
        try {
            $secRows = $this->select(
                "SELECT sec.f_id, sec.f_num, sec.f_order, sec.f_enabled, sec.f_show_in_menu,
                        COALESCE(NULLIF(TRIM(sectr.f_name), ''), sec.f_name) AS f_name
                 FROM c_qrmenu_sections sec
                 LEFT JOIN c_qrmenu_sections_tr sectr
                   ON sectr.f_section_id = sec.f_id AND sectr.f_lang = ?
                 ORDER BY sec.f_order, sec.f_num, sec.f_id",
                "s",
                [$locale]
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($secRows as $sr) {
                $sid = (int)($sr["f_id"] ?? 0);
                if ($sid <= 0) {
                    continue;
                }
                // Hidden sections are omitted from public catalog entirely.
                if (!(int)($sr["f_enabled"] ?? 1)) {
                    $hiddenSectionIds[$sid] = true;
                    continue;
                }
                $sections[$sid] = [
                    "f_id" => $sid,
                    "f_num" => (int)($sr["f_num"] ?? 0),
                    "f_name" => (string)($sr["f_name"] ?? ""),
                    "f_order" => (int)($sr["f_order"] ?? 9999),
                    "f_enabled" => 1,
                    "f_show_in_menu" => (int)($sr["f_show_in_menu"] ?? 1) ? 1 : 0,
                ];
            }
        } catch (Throwable $e) {
            // Table may be missing on old DBs — sections filled from dishes/blocks below.
        }
        $groups = [];
        $dishes = [];
        $dishesById = [];
        $dishesByGroup = [];
        foreach ($rows as $row) {
            $gid = (int)($row["f_group"] ?? 0);
            $sid = (int)($row["f_qr_section"] ?? 0);
            // Dish/group belongs to a hidden section — skip from public catalog.
            if ($sid > 0 && isset($hiddenSectionIds[$sid])) {
                continue;
            }
            if ($sid > 0 && !isset($sections[$sid])) {
                $sections[$sid] = [
                    "f_id" => $sid,
                    "f_num" => (int)($row["f_section_num"] ?? 0),
                    "f_name" => (string)($row["f_section_name"] ?? ""),
                    "f_order" => (int)($row["f_section_order"] ?? 9999),
                    "f_enabled" => 1,
                    "f_show_in_menu" => 1,
                ];
            }
            if ($gid > 0 && !isset($groups[$gid])) {
                $lay = strtolower((string)($row["f_layout"] ?? "grid"));
                if ($lay !== "list") {
                    $lay = "grid";
                }
                $groups[$gid] = [
                    "f_id" => $gid,
                    "f_name" => (string)($row["f_group_name"] ?? ""),
                    "f_order" => (int)($row["f_group_order"] ?? 9999),
                    "f_layout" => $lay,
                    "f_qr_section" => $sid,
                    "f_section_num" => $sid > 0 ? (int)($row["f_section_num"] ?? 0) : 0,
                    "f_section_name" => $sid > 0 ? (string)($row["f_section_name"] ?? "") : "",
                    "f_section_order" => $sid > 0 ? (int)($row["f_section_order"] ?? 9999) : 9999,
                ];
            }

            $dish = [
                "f_id" => (int)$row["f_id"],
                "f_dish" => (int)$row["f_dish"],
                "f_group" => $gid,
                "f_name" => (string)($row["f_name"] ?? ""),
                "f_description" => (string)($row["f_description"] ?? ""),
                "f_price" => (float)$row["f_price"],
                "f_queue" => (int)($row["f_queue"] ?? 0),
                "f_layout" => (string)($row["f_layout"] ?? "grid"),
                "f_stoplist" => (int)$row["f_stoplist"],
                "f_image_w" => $row["f_image_w"] !== null ? (int)$row["f_image_w"] : null,
                "f_image_h" => $row["f_image_h"] !== null ? (int)$row["f_image_h"] : null,
                "f_image" => [
                    "avif" => $this->absoluteMediaUrl($row["f_image_avif"] ?? ""),
                    "webp" => $this->absoluteMediaUrl($row["f_image_webp"] ?? ""),
                    "jpeg" => $this->absoluteMediaUrl($row["f_image_jpeg"] ?? ""),
                ],
                "f_thumb" => [
                    "webp" => $this->absoluteMediaUrl($row["f_thumb_webp"] ?? ""),
                    "jpeg" => $this->absoluteMediaUrl($row["f_thumb_jpeg"] ?? ""),
                ],
            ];
            $dishes[] = $dish;
            $dishesById[(int)$dish["f_id"]] = $dish;
            if ($gid > 0) {
                if (!isset($dishesByGroup[$gid])) {
                    $dishesByGroup[$gid] = [];
                }
                $dishesByGroup[$gid][] = $dish;
            }
        }

        $sectionList = array_values($sections);
        usort($sectionList, static function ($a, $b) {
            if ($a["f_order"] === $b["f_order"]) {
                return $a["f_num"] <=> $b["f_num"];
            }
            return $a["f_order"] <=> $b["f_order"];
        });

        $groupList = array_values($groups);
        usort($groupList, static function ($a, $b) {
            $aUn = ((int)$a["f_qr_section"] === 0) ? 1 : 0;
            $bUn = ((int)$b["f_qr_section"] === 0) ? 1 : 0;
            if ($aUn !== $bUn) {
                return $aUn <=> $bUn;
            }
            if ($a["f_section_order"] !== $b["f_section_order"]) {
                return $a["f_section_order"] <=> $b["f_section_order"];
            }
            if ($a["f_order"] === $b["f_order"]) {
                return strcmp($a["f_name"], $b["f_name"]);
            }
            return $a["f_order"] <=> $b["f_order"];
        });

        // Presentation blocks
        $blockRows = [];
        try {
            $blockRows = $this->select(
                "SELECT b.f_id, b.f_section_id, b.f_type, b.f_name, b.f_order, b.f_columns,
                        b.f_show_bullets,
                        b.f_price_mode, b.f_price, b.f_price_min, b.f_price_max,
                        b.f_image_webp, b.f_image_jpeg,
                        COALESCE(NULLIF(TRIM(btr.f_name), ''), b.f_name) AS f_name_loc,
                        sec.f_num AS f_section_num,
                        COALESCE(NULLIF(TRIM(sectr.f_name), ''), sec.f_name) AS f_section_name,
                        COALESCE(sec.f_order, 9999) AS f_section_order,
                        COALESCE(sec.f_enabled, 1) AS f_section_enabled,
                        COALESCE(sec.f_show_in_menu, 1) AS f_section_show_in_menu
                 FROM c_qrmenu_blocks b
                 LEFT JOIN c_qrmenu_blocks_tr btr ON btr.f_block_id = b.f_id AND btr.f_lang = ?
                 LEFT JOIN c_qrmenu_sections sec ON sec.f_id = b.f_section_id
                 LEFT JOIN c_qrmenu_sections_tr sectr ON sectr.f_section_id = sec.f_id AND sectr.f_lang = ?
                 ORDER BY COALESCE(sec.f_order, 9999),
                          CASE WHEN b.f_section_id IS NULL OR b.f_section_id = 0 THEN 1 ELSE 0 END,
                          b.f_order, b.f_id",
                "ss",
                [$locale, $locale]
            )->fetch_all(MYSQLI_ASSOC);
        } catch (Throwable $e) {
            $blockRows = [];
        }

        $blocks = [];
        if ($blockRows) {
            $blockIds = [];
            foreach ($blockRows as $br) {
                $bid = (int)$br["f_id"];
                $sid = (int)($br["f_section_id"] ?? 0);
                if ($sid > 0 && (isset($hiddenSectionIds[$sid]) || !(int)($br["f_section_enabled"] ?? 1))) {
                    continue;
                }
                $blockIds[] = $bid;
                if ($sid > 0 && !isset($sections[$sid])) {
                    $sections[$sid] = [
                        "f_id" => $sid,
                        "f_num" => (int)($br["f_section_num"] ?? 0),
                        "f_name" => (string)($br["f_section_name"] ?? ""),
                        "f_order" => (int)($br["f_section_order"] ?? 9999),
                        "f_enabled" => 1,
                        "f_show_in_menu" => (int)($br["f_section_show_in_menu"] ?? 1) ? 1 : 0,
                    ];
                }
                $blocks[$bid] = [
                    "f_id" => $bid,
                    "f_section_id" => $sid,
                    "f_section_num" => $sid > 0 ? (int)($br["f_section_num"] ?? 0) : 0,
                    "f_section_name" => $sid > 0 ? (string)($br["f_section_name"] ?? "") : "",
                    "f_section_order" => $sid > 0 ? (int)($br["f_section_order"] ?? 9999) : 9999,
                    "f_type" => $this->normalizeBlockType((string)($br["f_type"] ?? "grid")),
                    "f_name" => (string)($br["f_name_loc"] ?? $br["f_name"] ?? ""),
                    "f_order" => (int)($br["f_order"] ?? 0),
                    "f_columns" => max(1, min(3, (int)($br["f_columns"] ?? 1))),
                    "f_show_bullets" => (int)($br["f_show_bullets"] ?? 1) ? 1 : 0,
                    "f_price_mode" => strtolower((string)($br["f_price_mode"] ?? "none")),
                    "f_price" => $br["f_price"] !== null ? (float)$br["f_price"] : null,
                    "f_price_min" => $br["f_price_min"] !== null ? (float)$br["f_price_min"] : null,
                    "f_price_max" => $br["f_price_max"] !== null ? (float)$br["f_price_max"] : null,
                    "f_image" => [
                        "webp" => $this->absoluteMediaUrl($br["f_image_webp"] ?? ""),
                        "jpeg" => $this->absoluteMediaUrl($br["f_image_jpeg"] ?? ""),
                    ],
                    "items" => [],
                ];
            }

            if ($blockIds) {
                $in = implode(",", array_map("intval", $blockIds));
                $itemRows = $this->select(
                    "SELECT bi.f_id, bi.f_block_id, bi.f_kind, bi.f_qrmenu_id, bi.f_dish,
                            bi.f_name, bi.f_queue, bi.f_price_mode, bi.f_price, bi.f_price_min, bi.f_price_max,
                            COALESCE(NULLIF(TRIM(bitr.f_name), ''), bi.f_name) AS f_name_loc
                     FROM c_qrmenu_block_items bi
                     LEFT JOIN c_qrmenu_block_items_tr bitr ON bitr.f_item_id = bi.f_id AND bitr.f_lang = ?
                     WHERE bi.f_block_id IN ($in)
                     ORDER BY bi.f_block_id, bi.f_queue, bi.f_id",
                    "s",
                    [$locale]
                )->fetch_all(MYSQLI_ASSOC);

                foreach ($itemRows as $ir) {
                    $bid = (int)$ir["f_block_id"];
                    if (!isset($blocks[$bid])) {
                        continue;
                    }
                    $kind = strtolower(trim((string)($ir["f_kind"] ?? "dish")));
                    if (!in_array($kind, ["dish", "header", "text", "price"], true)) {
                        $kind = "dish";
                    }
                    $qid = (int)($ir["f_qrmenu_id"] ?? 0);
                    $dish = $qid > 0 ? ($dishesById[$qid] ?? null) : null;
                    $name = trim((string)($ir["f_name_loc"] ?? ""));
                    if ($name === "" && $dish) {
                        $name = (string)$dish["f_name"];
                    }
                    if ($kind === "price") {
                        $irPrice = $ir;
                        if (empty($irPrice["f_price_mode"]) || $irPrice["f_price_mode"] === "from_menu") {
                            $irPrice["f_price_mode"] = "fixed";
                        }
                        $price = $this->resolveItemPrice($irPrice, null);
                    } else {
                        $price = $this->resolveItemPrice($ir, $dish);
                    }
                    $item = [
                        "f_id" => (int)$ir["f_id"],
                        "f_kind" => $kind,
                        "f_qrmenu_id" => $qid > 0 ? $qid : null,
                        "f_dish" => $dish ? (int)$dish["f_dish"] : ((int)($ir["f_dish"] ?? 0) ?: null),
                        "f_name" => $name,
                        "f_queue" => (int)($ir["f_queue"] ?? 0),
                        "f_price_mode" => $price["f_price_mode"],
                        "f_price" => $price["f_price"],
                        "f_price_min" => $price["f_price_min"],
                        "f_price_max" => $price["f_price_max"],
                        "f_stoplist" => $dish ? (int)$dish["f_stoplist"] : -999,
                    ];
                    // Skip dish items that are not published / not in catalog.
                    if ($kind === "dish" && !$dish) {
                        continue;
                    }
                    $blocks[$bid]["items"][] = $item;
                }
            }

            $blocks = array_values(array_filter($blocks, static function ($b) {
                return !empty($b["items"]) || in_array($b["f_type"], ["package", "pricelist"], true);
            }));

            // Refresh section list if blocks added sections.
            $sectionList = array_values($sections);
            usort($sectionList, static function ($a, $b) {
                if ($a["f_order"] === $b["f_order"]) {
                    return $a["f_num"] <=> $b["f_num"];
                }
                return $a["f_order"] <=> $b["f_order"];
            });
        } else {
            $blocks = $this->legacyBlocksFromGroups($groupList, $dishesByGroup);
        }

        $this->result["locale"] = $locale;
        $this->result["locales"] = $enabledLocales;
        $this->result["settings"] = [
            "lang_hy" => !empty($langSettings["lang_hy"]) ? 1 : 0,
            "lang_ru" => !empty($langSettings["lang_ru"]) ? 1 : 0,
            "lang_en" => !empty($langSettings["lang_en"]) ? 1 : 0,
        ];
        $this->result["sections"] = $sectionList;
        $this->result["groups"] = $groupList;
        $this->result["blocks"] = $blocks;
        $this->result["dishes"] = $dishes;
        $this->result["dish_total"] = count($dishes);
        // Editor changes (block type/layout) must show up immediately on guest site.
        header("Cache-Control: private, no-store");
        $this->echoResult();
    }

    /** @return array{lang_hy:int,lang_ru:int,lang_en:int} */
    private function loadPublicLangSettings(): array
    {
        $out = ["lang_hy" => 1, "lang_ru" => 1, "lang_en" => 1];
        try {
            $rows = $this->select(
                "SELECT f_key, f_value FROM c_qrmenu_settings"
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($rows as $row) {
                $key = (string)($row["f_key"] ?? "");
                if (!array_key_exists($key, $out)) {
                    continue;
                }
                $out[$key] = (int)($row["f_value"] ?? 0) ? 1 : 0;
            }
        } catch (Throwable $e) {
            // Migration 265 not applied yet — all languages on.
        }
        if (($out["lang_hy"] + $out["lang_ru"] + $out["lang_en"]) < 1) {
            $out["lang_hy"] = 1;
        }
        return $out;
    }
}
