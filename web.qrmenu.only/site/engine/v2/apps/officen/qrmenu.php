<?php
# Staff QR menu publisher for FrontDesk form_qr_menu.
# POST /engine/v2/officen/qrmenu/{list|source|groups|sections|save-section|remove-section|blocks|save-block|move-blocks|remove-block|save-block-item|remove-block-item|settings|save-settings|set-group-section|set-group-layout|set-group-order|add|update|remove|upload|clear-image|image|websale-preview|websale-purchase|websale-token}
# Action "update" maps to Save() — cannot name Update() (clashes with Db::update).

require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../../worker/locale.php";

class Qrmenu extends Auth
{
    /** @return list<array{f_lang:string,f_name:string}> */
    private function normalizeNameTranslations($raw): array
    {
        $out = [];
        if ($raw === null) {
            return $out;
        }
        if (is_object($raw)) {
            $raw = (array)$raw;
        }
        if (!is_array($raw)) {
            return $out;
        }
        // Object keyed by lang: { "ru": { "f_name": "..." }, "en": {...} }
        $isList = array_keys($raw) === range(0, count($raw) - 1);
        if (!$isList) {
            foreach ($raw as $lang => $row) {
                if (is_object($row)) {
                    $row = (array)$row;
                }
                if (!is_array($row)) {
                    continue;
                }
                $langCode = strtolower(trim((string)$lang));
                if ($langCode === "" || $langCode === "hy") {
                    continue;
                }
                $out[] = [
                    "f_lang" => $langCode,
                    "f_name" => trim((string)($row["f_name"] ?? $row["name"] ?? "")),
                ];
            }
            return $out;
        }
        foreach ($raw as $row) {
            if (is_object($row)) {
                $row = (array)$row;
            }
            if (!is_array($row)) {
                continue;
            }
            $langCode = strtolower(trim((string)($row["f_lang"] ?? $row["lang"] ?? "")));
            if ($langCode === "" || $langCode === "hy") {
                continue;
            }
            $out[] = [
                "f_lang" => $langCode,
                "f_name" => trim((string)($row["f_name"] ?? $row["name"] ?? "")),
            ];
        }
        return $out;
    }

    /** @return list<array{f_lang:string,f_name:string}> */
    private function normalizeSectionTranslations($raw): array
    {
        return $this->normalizeNameTranslations($raw);
    }

    private function normalizeBlockType(string $type): string
    {
        $type = strtolower(trim($type));
        if (!in_array($type, ["grid", "list", "pricelist", "package"], true)) {
            return "grid";
        }
        return $type;
    }

    private function normalizeBlockPriceMode(string $mode): string
    {
        $mode = strtolower(trim($mode));
        if (!in_array($mode, ["none", "fixed", "range"], true)) {
            return "none";
        }
        return $mode;
    }

    private function normalizeItemPriceMode(string $mode): string
    {
        $mode = strtolower(trim($mode));
        if (!in_array($mode, ["from_menu", "fixed", "dual", "range", "none"], true)) {
            return "from_menu";
        }
        return $mode;
    }

    private function normalizeItemKind(string $kind): string
    {
        $kind = strtolower(trim($kind));
        if (!in_array($kind, ["dish", "header", "text", "price"], true)) {
            return "dish";
        }
        return $kind;
    }

    /** Clamp board columns: 1..3 (package / dense lists). */
    private function normalizeColumns(int $columns): int
    {
        if ($columns < 1) {
            return 1;
        }
        if ($columns > 3) {
            return 3;
        }
        return $columns;
    }

    /**
     * Idempotent: package board needs a leading header; optional trailing price from block fields.
     */
    private function ensurePackageBoardItems(int $blockId): void
    {
        if ($blockId <= 0) {
            return;
        }
        $block = $this->select(
            "SELECT f_id, f_type, f_name, f_price_mode, f_price, f_price_min, f_price_max
             FROM c_qrmenu_blocks WHERE f_id = ? LIMIT 1",
            "i",
            [$blockId]
        )->fetch_assoc();
        if (!$block || strtolower((string)($block["f_type"] ?? "")) !== "package") {
            return;
        }
        $hasHeader = $this->select(
            "SELECT f_id FROM c_qrmenu_block_items WHERE f_block_id = ? AND f_kind = 'header' LIMIT 1",
            "i",
            [$blockId]
        )->fetch_assoc();
        if (!$hasHeader) {
            $name = trim((string)($block["f_name"] ?? ""));
            if ($name === "") {
                $name = "Package";
            }
            $this->select(
                "UPDATE c_qrmenu_block_items SET f_queue = f_queue + 1 WHERE f_block_id = ?",
                "i",
                [$blockId],
                true
            );
            $this->insert("c_qrmenu_block_items", [
                "f_block_id" => $blockId,
                "f_kind" => "header",
                "f_name" => $name,
                "f_queue" => 0,
                "f_price_mode" => "none",
            ]);
        }
        $hasPrice = $this->select(
            "SELECT f_id FROM c_qrmenu_block_items WHERE f_block_id = ? AND f_kind = 'price' LIMIT 1",
            "i",
            [$blockId]
        )->fetch_assoc();
        if ($hasPrice) {
            return;
        }
        $mode = strtolower(trim((string)($block["f_price_mode"] ?? "none")));
        $price = $block["f_price"] !== null ? (float)$block["f_price"] : null;
        $pMin = $block["f_price_min"] !== null ? (float)$block["f_price_min"] : null;
        $pMax = $block["f_price_max"] !== null ? (float)$block["f_price_max"] : null;
        $need = false;
        $fields = [
            "f_block_id" => $blockId,
            "f_kind" => "price",
            "f_name" => "",
            "f_queue" => 999999,
            "f_price_mode" => "fixed",
        ];
        if ($mode === "fixed" && $price !== null && $price > 0) {
            $need = true;
            $fields["f_price_mode"] = "fixed";
            $fields["f_price"] = $price;
        } elseif ($mode === "range" && (($pMin !== null && $pMin > 0) || ($pMax !== null && $pMax > 0))) {
            $need = true;
            $fields["f_price_mode"] = "range";
            $fields["f_price_min"] = $pMin;
            $fields["f_price_max"] = $pMax;
        }
        if ($need) {
            $maxQ = $this->select(
                "SELECT COALESCE(MAX(f_queue), -1) AS mq FROM c_qrmenu_block_items WHERE f_block_id = ?",
                "i",
                [$blockId]
            )->fetch_assoc();
            $fields["f_queue"] = ((int)($maxQ["mq"] ?? -1)) + 1;
            $this->insert("c_qrmenu_block_items", $fields);
        }
    }

    private function nullableDecimal($v): ?float
    {
        if ($v === null || $v === "") {
            return null;
        }
        return (float)$v;
    }

    private function formatBlockRow(array $row): array
    {
        $id = (int)$row["f_id"];
        $tr = load_entity_translations($this, "c_qrmenu_blocks_tr", "f_block_id", $id);
        $name = (string)($row["f_name"] ?? "");
        return [
            "f_id" => $id,
            "f_section_id" => (int)($row["f_section_id"] ?? 0),
            "f_type" => $this->normalizeBlockType((string)($row["f_type"] ?? "grid")),
            "f_name" => $name,
            "f_name_hy" => $name,
            "f_name_ru" => (string)($tr["ru"]["f_name"] ?? ""),
            "f_name_en" => (string)($tr["en"]["f_name"] ?? ""),
            "f_order" => (int)($row["f_order"] ?? 0),
            "f_columns" => $this->normalizeColumns((int)($row["f_columns"] ?? 1)),
            "f_show_bullets" => (int)($row["f_show_bullets"] ?? 1) ? 1 : 0,
            "f_price_mode" => $this->normalizeBlockPriceMode((string)($row["f_price_mode"] ?? "none")),
            "f_price" => $row["f_price"] !== null ? (float)$row["f_price"] : null,
            "f_price_min" => $row["f_price_min"] !== null ? (float)$row["f_price_min"] : null,
            "f_price_max" => $row["f_price_max"] !== null ? (float)$row["f_price_max"] : null,
            "f_image_webp" => (string)($row["f_image_webp"] ?? ""),
            "f_image_jpeg" => (string)($row["f_image_jpeg"] ?? ""),
            "translations" => $tr,
            "f_item_count" => (int)($row["f_item_count"] ?? 0),
        ];
    }

    private function loadBlockItems(int $blockId): array
    {
        if ($blockId <= 0) {
            return [];
        }
        $rows = $this->select(
            "SELECT bi.f_id, bi.f_block_id, bi.f_kind, bi.f_qrmenu_id, bi.f_dish,
                    bi.f_name, bi.f_queue, bi.f_price_mode, bi.f_price, bi.f_price_min, bi.f_price_max,
                    g.f_name AS f_dish_name,
                    COALESCE(mm.f_price, 0) AS f_menu_price
             FROM c_qrmenu_block_items bi
             LEFT JOIN c_qrmenu q ON q.f_id = bi.f_qrmenu_id
             LEFT JOIN c_goods g ON g.f_id = COALESCE(bi.f_dish, q.f_dish)
             LEFT JOIN c_menu mm ON mm.f_menu = q.f_menu AND mm.f_dish = q.f_dish
             WHERE bi.f_block_id = ?
             ORDER BY bi.f_queue, bi.f_id",
            "i",
            [$blockId]
        )->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $row) {
            $id = (int)$row["f_id"];
            $tr = load_entity_translations($this, "c_qrmenu_block_items_tr", "f_item_id", $id);
            $name = (string)($row["f_name"] ?? "");
            $mode = $this->normalizeItemPriceMode((string)($row["f_price_mode"] ?? "from_menu"));
            $menuPrice = (float)($row["f_menu_price"] ?? 0);
            $price = $row["f_price"] !== null ? (float)$row["f_price"] : null;
            $priceMin = $row["f_price_min"] !== null ? (float)$row["f_price_min"] : null;
            $priceMax = $row["f_price_max"] !== null ? (float)$row["f_price_max"] : null;
            // Resolve display price for editor / clients (from_menu → c_menu).
            if ($mode === "from_menu") {
                $price = $menuPrice;
            } elseif ($mode === "dual" && $price === null) {
                $price = $menuPrice;
            } elseif ($mode === "fixed" && $price === null) {
                $price = $menuPrice;
            }
            $out[] = [
                "f_id" => $id,
                "f_block_id" => (int)$row["f_block_id"],
                "f_kind" => $this->normalizeItemKind((string)($row["f_kind"] ?? "dish")),
                "f_qrmenu_id" => (int)($row["f_qrmenu_id"] ?? 0),
                "f_dish" => (int)($row["f_dish"] ?? 0),
                "f_dish_name" => (string)($row["f_dish_name"] ?? ""),
                "f_name" => $name,
                "f_name_hy" => $name,
                "f_name_ru" => (string)($tr["ru"]["f_name"] ?? ""),
                "f_name_en" => (string)($tr["en"]["f_name"] ?? ""),
                "f_queue" => (int)($row["f_queue"] ?? 0),
                "f_price_mode" => $mode,
                "f_price" => $price,
                "f_price_min" => $priceMin,
                "f_price_max" => $priceMax,
                "f_menu_price" => $menuPrice,
                "translations" => $tr,
            ];
        }
        return $out;
    }

    private function loadQrMediaConfig(): void
    {
        static $loaded = false;
        if ($loaded) {
            return;
        }
        $path = __DIR__ . "/../../../qrmenu.cnf.php";
        if (is_file($path)) {
            require $path;
            $GLOBALS["qrmenu_media_dir"] = $qrmenu_media_dir ?? ($GLOBALS["qrmenu_media_dir"] ?? "");
            $GLOBALS["qrmenu_media_url"] = $qrmenu_media_url ?? ($GLOBALS["qrmenu_media_url"] ?? "/media/qrmenu");
        }
        $loaded = true;
    }

    /**
     * Disk folder for QR images.
     * Order: qrmenu.cnf.php path (create if missing — XAMPP/Windows OK),
     * then <webroot>/media/qrmenu next to engine/ (elitecafe.am / local site).
     */
    private function mediaDir(): string
    {
        $this->loadQrMediaConfig();
        $candidates = [];
        $configured = trim((string)($GLOBALS["qrmenu_media_dir"] ?? ""));
        if ($configured !== "") {
            $candidates[] = $configured;
        }
        // engine/v2/apps/officen → ../../../../media/qrmenu = <webroot>/media/qrmenu
        $candidates[] = __DIR__ . "/../../../../media/qrmenu";
        // engine junction under site/: also try sibling of engine via realpath(engine)
        $engineRoot = realpath(__DIR__ . "/../../..");
        if ($engineRoot !== false) {
            $candidates[] = dirname($engineRoot) . DIRECTORY_SEPARATOR . "media" . DIRECTORY_SEPARATOR . "qrmenu";
            // XAMPP-style: engine lives under web.picassoapp, guest site under web.qrmenu.only/site
            $repoRoot = dirname($engineRoot, 1);
            // engineRoot = .../web.picassoapp/engine → parent = web.picassoapp → sibling web.qrmenu.only/site/media/qrmenu
            $picassoParent = dirname($engineRoot); // web.picassoapp
            $repo = dirname($picassoParent); // cafe5
            $candidates[] = $repo . DIRECTORY_SEPARATOR . "web.qrmenu.only" . DIRECTORY_SEPARATOR . "site"
                . DIRECTORY_SEPARATOR . "media" . DIRECTORY_SEPARATOR . "qrmenu";
        }

        foreach ($candidates as $cand) {
            $cand = str_replace(["/", "\\"], DIRECTORY_SEPARATOR, $cand);
            if ($cand === "") {
                continue;
            }
            if (!is_dir($cand)) {
                @mkdir($cand, 0775, true);
            }
            if (is_dir($cand)) {
                $resolved = realpath($cand);
                if ($resolved !== false) {
                    return $resolved;
                }
                return $cand;
            }
        }

        $fallback = str_replace(["/", "\\"], DIRECTORY_SEPARATOR, __DIR__ . "/../../../../media/qrmenu");
        @mkdir($fallback, 0775, true);
        $resolved = realpath($fallback);
        return $resolved !== false ? $resolved : $fallback;
    }

    /** Resolve existing media file path; try mediaDir + basename, then webroot/media/qrmenu. */
    private function mediaFilePath(string $rel): string
    {
        $name = basename(str_replace("\\", "/", trim($rel)));
        if ($name === "" || $name === "." || $name === "..") {
            return "";
        }
        $primary = $this->mediaDir() . DIRECTORY_SEPARATOR . $name;
        if (is_file($primary)) {
            return $primary;
        }
        $engineRoot = realpath(__DIR__ . "/../../..");
        if ($engineRoot !== false) {
            $alt = dirname($engineRoot) . DIRECTORY_SEPARATOR . "media" . DIRECTORY_SEPARATOR . "qrmenu" . DIRECTORY_SEPARATOR . $name;
            if (is_file($alt)) {
                return $alt;
            }
        }
        return "";
    }

    private function relPath(string $filename): string
    {
        return $filename;
    }

    /** Raw image bytes from multipart or base64 body. */
    private function imageBinaryFromUploadParams(object $params): string
    {
        $file = null;
        if (!empty($params->_files["image"])) {
            $file = $params->_files["image"];
        } elseif (!empty($_FILES["image"])) {
            $file = $_FILES["image"];
        }
        if ($file && is_uploaded_file($file["tmp_name"] ?? "")) {
            $bin = file_get_contents($file["tmp_name"]);
            return ($bin === false || $bin === "") ? "" : $bin;
        }

        $b64 = (string)($params->image_base64 ?? $params->image ?? "");
        if ($b64 === "") {
            return "";
        }
        if (preg_match('#^data:image/[^;]+;base64,#i', $b64)) {
            $b64 = preg_replace('#^data:image/[^;]+;base64,#i', '', $b64);
        }
        $bin = base64_decode($b64, true);
        return ($bin === false || $bin === "") ? "" : $bin;
    }

    /** Write full JPEG (+ optional webp) and 25% thumbs via php-gd. */
    private function writeImageVariants(int $id, $img): array
    {
        $dir = $this->mediaDir();
        if (!is_dir($dir) && !@mkdir($dir, 0775, true) && !is_dir($dir)) {
            dieWithCode("media directory not writable: " . $dir, 500);
        }
        $base = "q" . $id;
        $w = imagesx($img);
        $h = imagesy($img);

        $jpegRel = $base . ".jpg";
        $webpRel = $base . ".webp";
        $thumbJpeg = $base . "_t.jpg";
        $thumbWebp = $base . "_t.webp";

        if (!@imagejpeg($img, $dir . DIRECTORY_SEPARATOR . $jpegRel, 85)) {
            dieWithCode("failed to write jpeg", 500);
        }
        $hasWebp = function_exists("imagewebp") && @imagewebp($img, $dir . DIRECTORY_SEPARATOR . $webpRel, 82);

        $tw = max(1, (int)round($w * 0.25));
        $th = max(1, (int)round($h * 0.25));
        $thumb = imagescale($img, $tw, $th);
        if ($thumb === false) {
            dieWithCode("failed to scale thumbnail", 500);
        }
        if (!@imagejpeg($thumb, $dir . DIRECTORY_SEPARATOR . $thumbJpeg, 80)) {
            imagedestroy($thumb);
            dieWithCode("failed to write thumb jpeg", 500);
        }
        $hasThumbWebp = function_exists("imagewebp") && @imagewebp($thumb, $dir . DIRECTORY_SEPARATOR . $thumbWebp, 80);
        imagedestroy($thumb);

        return [
            "f_image_jpeg" => $this->relPath($jpegRel),
            "f_image_webp" => $hasWebp ? $this->relPath($webpRel) : null,
            "f_image_avif" => null,
            "f_thumb_jpeg" => $this->relPath($thumbJpeg),
            "f_thumb_webp" => $hasThumbWebp ? $this->relPath($thumbWebp) : null,
            "f_image_w" => $w,
            "f_image_h" => $h,
        ];
    }

    /**
     * Prefer php-gd when present; otherwise store JPEG as-is (common on XAMPP
     * with ;extension=gd). No php.ini changes required.
     */
    private function storeUploadedImage(int $id, string $bin): array
    {
        if (function_exists("imagecreatefromstring") && function_exists("imagejpeg")) {
            $img = @imagecreatefromstring($bin);
            if ($img !== false) {
                $fields = $this->writeImageVariants($id, $img);
                imagedestroy($img);
                return $fields;
            }
        }

        // No GD / decode failed: accept JPEG bytes (FrontDesk encodes JPG).
        $info = @getimagesizefromstring($bin);
        if ($info === false) {
            dieWithCode("Unsupported or corrupt image", 400);
        }
        $mime = strtolower((string)($info["mime"] ?? ""));
        if ($mime !== "image/jpeg" && $mime !== "image/jpg") {
            dieWithCode(
                "php-gd is not available; upload JPEG, or enable extension=gd in PHP",
                503
            );
        }

        $dir = $this->mediaDir();
        if (!is_dir($dir) && !@mkdir($dir, 0775, true) && !is_dir($dir)) {
            dieWithCode("media directory not writable: " . $dir, 500);
        }
        $base = "q" . $id;
        $jpegRel = $base . ".jpg";
        $thumbJpeg = $base . "_t.jpg";
        $fullPath = $dir . DIRECTORY_SEPARATOR . $jpegRel;
        $thumbPath = $dir . DIRECTORY_SEPARATOR . $thumbJpeg;
        if (file_put_contents($fullPath, $bin) === false) {
            dieWithCode("failed to write jpeg", 500);
        }
        if (!@copy($fullPath, $thumbPath)) {
            $thumbJpeg = $jpegRel;
        }
        return [
            "f_image_jpeg" => $this->relPath($jpegRel),
            "f_image_webp" => null,
            "f_image_avif" => null,
            "f_thumb_jpeg" => $this->relPath($thumbJpeg),
            "f_thumb_webp" => null,
            "f_image_w" => (int)($info[0] ?? 0),
            "f_image_h" => (int)($info[1] ?? 0),
        ];
    }

    /** Keep denormalized c_qrmenu.f_group in sync with c_goods (group moves). */
    private function syncQrGroupsFromGoods(): void
    {
        $this->select(
            "UPDATE c_qrmenu q
             INNER JOIN c_goods g ON g.f_id = q.f_dish
             SET q.f_group = g.f_group
             WHERE COALESCE(q.f_group, 0) <> COALESCE(g.f_group, 0)",
            "",
            [],
            true
        );
    }

    public function List($params)
    {
        $this->syncQrGroupsFromGoods();
        $menuId = (int)($params->menu ?? $params->f_menu ?? 0);
        $groupId = (int)($params->group ?? $params->f_group ?? 0);
        // Price from c_menu; group from c_goods (q.f_group is denormalized cache).
        $sql = "SELECT q.*,
                       COALESCE(mm.f_price, 0) AS f_menu_price,
                       COALESCE(g.f_group, q.f_group) AS f_goods_group,
                       g.f_name AS f_goods_name,
                       gr.f_name AS f_group_name,
                       mn.f_name AS f_menu_name
                FROM c_qrmenu q
                LEFT JOIN c_menu mm ON mm.f_menu = q.f_menu AND mm.f_dish = q.f_dish
                LEFT JOIN c_goods g ON g.f_id = q.f_dish
                LEFT JOIN c_groups gr ON gr.f_id = COALESCE(g.f_group, q.f_group)
                LEFT JOIN c_qrmenu_sections sec ON sec.f_id = gr.f_qr_section
                LEFT JOIN c_menu_names mn ON mn.f_id = q.f_menu
                WHERE 1=1";
        $types = "";
        $binds = [];
        if ($menuId > 0) {
            $sql .= " AND q.f_menu = ?";
            $types .= "i";
            $binds[] = $menuId;
        }
        if ($groupId > 0) {
            $sql .= " AND COALESCE(g.f_group, q.f_group) = ?";
            $types .= "i";
            $binds[] = $groupId;
        }
        $sql .= " ORDER BY COALESCE(sec.f_order, 9999),
                          CASE WHEN gr.f_qr_section IS NULL OR gr.f_qr_section = 0 THEN 1 ELSE 0 END,
                          COALESCE(gr.f_order, 9999), gr.f_name, COALESCE(q.f_queue, 9999), q.f_id";
        $rows = $this->select($sql, $types, $binds)->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as &$row) {
            $row["f_price"] = (float)($row["f_menu_price"] ?? 0);
            unset($row["f_menu_price"]);
            $row["f_group"] = (int)($row["f_goods_group"] ?? $row["f_group"] ?? 0);
            unset($row["f_goods_group"]);
            $row["f_queue"] = (int)($row["f_queue"] ?? 0);
            $row["f_menu"] = (int)($row["f_menu"] ?? 0);
            $row["f_dish"] = (int)($row["f_dish"] ?? 0);
            $row["f_id"] = (int)($row["f_id"] ?? 0);
        }
        unset($row);
        $this->result["items"] = $rows;
        $this->echoResult();
    }

    /**
     * Existing c_groups that appear on the QR (published dishes).
     * Optional menu: also include groups present in that source c_menu
     * (for filters while picking dishes). No separate QR group table.
     */
    public function Groups($params)
    {
        $this->syncQrGroupsFromGoods();
        $menuId = (int)($params->menu ?? $params->f_menu ?? 0);

        // Groups of published QR rows; layout from c_groups.f_qr_layout (not dish majority).
        $pub = $this->select(
            "SELECT gr.f_id,
                    gr.f_name,
                    COALESCE(gr.f_order, 9999) AS f_order,
                    COALESCE(NULLIF(TRIM(gr.f_qr_layout), ''), 'grid') AS f_layout,
                    gr.f_qr_section,
                    sec.f_num AS f_section_num,
                    sec.f_name AS f_section_name,
                    COALESCE(sec.f_order, 9999) AS f_section_order,
                    COUNT(DISTINCT q.f_id) AS f_published
             FROM c_qrmenu q
             INNER JOIN c_goods g ON g.f_id = q.f_dish
             INNER JOIN c_groups gr ON gr.f_id = COALESCE(g.f_group, q.f_group)
             LEFT JOIN c_qrmenu_sections sec ON sec.f_id = gr.f_qr_section
             WHERE q.f_enabled = 1
             GROUP BY gr.f_id, gr.f_name, gr.f_order, gr.f_qr_layout, gr.f_qr_section,
                      sec.f_num, sec.f_name, sec.f_order
             ORDER BY COALESCE(sec.f_order, 9999), COALESCE(gr.f_order, 9999), gr.f_name"
        )->fetch_all(MYSQLI_ASSOC);

        $byId = [];
        foreach ($pub as $row) {
            $gid = (int)$row["f_id"];
            $lay = strtolower((string)$row["f_layout"]);
            if ($lay !== "list") {
                $lay = "grid";
            }
            $byId[$gid] = [
                "f_id" => $gid,
                "f_name" => (string)$row["f_name"],
                "f_order" => (int)$row["f_order"],
                "f_published" => (int)$row["f_published"],
                "f_dish_count" => 0,
                "f_layout" => $lay,
                "f_qr_section" => (int)($row["f_qr_section"] ?? 0),
                "f_section_num" => isset($row["f_section_num"]) ? (int)$row["f_section_num"] : 0,
                "f_section_name" => (string)($row["f_section_name"] ?? ""),
                "f_section_order" => (int)($row["f_section_order"] ?? 9999),
            ];
        }

        if ($menuId > 0) {
            $src = $this->select(
                "SELECT gr.f_id,
                        gr.f_name,
                        COALESCE(gr.f_order, 9999) AS f_order,
                        COALESCE(NULLIF(TRIM(gr.f_qr_layout), ''), 'grid') AS f_layout,
                        gr.f_qr_section,
                        sec.f_num AS f_section_num,
                        sec.f_name AS f_section_name,
                        COALESCE(sec.f_order, 9999) AS f_section_order,
                        COUNT(DISTINCT mm.f_dish) AS f_dish_count
                 FROM c_menu mm
                 INNER JOIN c_goods g ON g.f_id = mm.f_dish
                 INNER JOIN c_groups gr ON gr.f_id = g.f_group
                 LEFT JOIN c_qrmenu_sections sec ON sec.f_id = gr.f_qr_section
                 WHERE mm.f_menu = ? AND mm.f_state = 1 AND g.f_type IN (1, 2, 5)
                 GROUP BY gr.f_id, gr.f_name, gr.f_order, gr.f_qr_layout, gr.f_qr_section,
                          sec.f_num, sec.f_name, sec.f_order",
                "i",
                [$menuId]
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($src as $row) {
                $gid = (int)$row["f_id"];
                $lay = strtolower((string)$row["f_layout"]);
                if ($lay !== "list") {
                    $lay = "grid";
                }
                if (!isset($byId[$gid])) {
                    $byId[$gid] = [
                        "f_id" => $gid,
                        "f_name" => (string)$row["f_name"],
                        "f_order" => (int)$row["f_order"],
                        "f_published" => 0,
                        "f_dish_count" => (int)$row["f_dish_count"],
                        "f_layout" => $lay,
                        "f_qr_section" => (int)($row["f_qr_section"] ?? 0),
                        "f_section_num" => isset($row["f_section_num"]) ? (int)$row["f_section_num"] : 0,
                        "f_section_name" => (string)($row["f_section_name"] ?? ""),
                        "f_section_order" => (int)($row["f_section_order"] ?? 9999),
                    ];
                } else {
                    $byId[$gid]["f_dish_count"] = (int)$row["f_dish_count"];
                }
            }
        }

        $rows = array_values($byId);
        usort($rows, static function ($a, $b) {
            if ($a["f_section_order"] !== $b["f_section_order"]) {
                return $a["f_section_order"] <=> $b["f_section_order"];
            }
            // Unassigned sections (0) after real sections with same order bucket.
            $aSec = (int)$a["f_qr_section"];
            $bSec = (int)$b["f_qr_section"];
            if (($aSec === 0) !== ($bSec === 0)) {
                return $aSec === 0 ? 1 : -1;
            }
            if ($a["f_order"] === $b["f_order"]) {
                return strcmp($a["f_name"], $b["f_name"]);
            }
            return $a["f_order"] <=> $b["f_order"];
        });
        $this->result["groups"] = $rows;
        $this->echoResult();
    }

    public function Sections($params)
    {
        $rows = $this->select(
            "SELECT f_id, f_num, f_name, f_order, f_enabled, f_show_in_menu
             FROM c_qrmenu_sections
             ORDER BY f_order, f_num, f_id"
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as &$row) {
            $id = (int)$row["f_id"];
            $row["f_id"] = $id;
            $row["f_num"] = (int)$row["f_num"];
            $row["f_order"] = (int)$row["f_order"];
            $row["f_enabled"] = (int)($row["f_enabled"] ?? 1) ? 1 : 0;
            $row["f_show_in_menu"] = (int)($row["f_show_in_menu"] ?? 1) ? 1 : 0;
            $row["f_name"] = (string)$row["f_name"];
            $tr = load_entity_translations($this, "c_qrmenu_sections_tr", "f_section_id", $id);
            // Convenience flat fields for FrontDesk table.
            $row["f_name_hy"] = $row["f_name"];
            $row["f_name_ru"] = (string)($tr["ru"]["f_name"] ?? "");
            $row["f_name_en"] = (string)($tr["en"]["f_name"] ?? "");
            $row["translations"] = $tr;
        }
        unset($row);
        $this->result["sections"] = $rows;
        $this->echoResult();
    }

    public function SaveSection($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        $num = (int)($params->num ?? $params->f_num ?? 0);
        $nameHy = trim((string)($params->name_hy ?? $params->f_name_hy ?? ""));
        $name = trim((string)($params->name ?? $params->f_name ?? ""));
        if ($nameHy !== "") {
            $name = $nameHy;
        }
        $nameRu = trim((string)($params->name_ru ?? $params->f_name_ru ?? ""));
        $nameEn = trim((string)($params->name_en ?? $params->f_name_en ?? ""));
        $order = (int)($params->order ?? $params->f_order ?? 0);
        $hasEnabled = isset($params->enabled) || isset($params->f_enabled)
            || isset($params->show) || isset($params->f_show);
        $enabled = $hasEnabled
            ? ((int)($params->enabled ?? $params->f_enabled ?? $params->show ?? $params->f_show) ? 1 : 0)
            : 1;
        $hasShowInMenu = isset($params->show_in_menu) || isset($params->f_show_in_menu);
        $showInMenu = $hasShowInMenu
            ? ((int)($params->show_in_menu ?? $params->f_show_in_menu) ? 1 : 0)
            : 1;
        if ($num <= 0) {
            dieWithCode("num required (>0)", 400);
        }
        if ($name === "") {
            dieWithCode("name required (hy)", 400);
        }
        if ($order < 0) {
            $order = 0;
        }
        if ($order > 999999) {
            $order = 999999;
        }
        $dup = $this->select(
            "SELECT f_id FROM c_qrmenu_sections WHERE f_num = ? AND f_id <> ? LIMIT 1",
            "ii",
            [$num, $id]
        )->fetch_assoc();
        if ($dup) {
            dieWithCode("section number already used", 400);
        }
        if ($id > 0) {
            $exists = $this->select(
                "SELECT f_id, f_enabled, f_show_in_menu FROM c_qrmenu_sections WHERE f_id = ? LIMIT 1",
                "i",
                [$id]
            )->fetch_assoc();
            if (!$exists) {
                dieWithCode("section not found", 404);
            }
            if (!$hasEnabled) {
                $enabled = (int)($exists["f_enabled"] ?? 1) ? 1 : 0;
            }
            if (!$hasShowInMenu) {
                $showInMenu = (int)($exists["f_show_in_menu"] ?? 1) ? 1 : 0;
            }
            $this->update("c_qrmenu_sections", [
                "f_num" => $num,
                "f_name" => $name,
                "f_order" => $order,
                "f_enabled" => $enabled,
                "f_show_in_menu" => $showInMenu,
            ], $id);
        } else {
            $id = (int)$this->insert("c_qrmenu_sections", [
                "f_num" => $num,
                "f_name" => $name,
                "f_order" => $order,
                "f_enabled" => $enabled,
                "f_show_in_menu" => $showInMenu,
            ]);
        }

        $translations = $this->normalizeSectionTranslations($params->translations ?? null);
        // Flat ru/en from editor override / merge.
        $byLang = [];
        foreach ($translations as $tr) {
            $byLang[$tr["f_lang"]] = $tr;
        }
        if (isset($params->name_ru) || isset($params->f_name_ru) || $nameRu !== "") {
            $byLang["ru"] = ["f_lang" => "ru", "f_name" => $nameRu];
        }
        if (isset($params->name_en) || isset($params->f_name_en) || $nameEn !== "") {
            $byLang["en"] = ["f_lang" => "en", "f_name" => $nameEn];
        }
        save_entity_translations($this, "c_qrmenu_sections_tr", "f_section_id", $id, array_values($byLang), false);

        $tr = load_entity_translations($this, "c_qrmenu_sections_tr", "f_section_id", $id);
        $this->result["f_id"] = $id;
        $this->result["f_num"] = $num;
        $this->result["f_name"] = $name;
        $this->result["f_name_hy"] = $name;
        $this->result["f_name_ru"] = (string)($tr["ru"]["f_name"] ?? "");
        $this->result["f_name_en"] = (string)($tr["en"]["f_name"] ?? "");
        $this->result["f_order"] = $order;
        $this->result["f_enabled"] = $enabled;
        $this->result["f_show_in_menu"] = $showInMenu;
        $this->result["translations"] = $tr;
        $this->echoResult();
    }

    public function RemoveSection($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $this->select(
            "UPDATE c_groups SET f_qr_section = NULL WHERE f_qr_section = ?",
            "i",
            [$id],
            true
        );
        $this->select(
            "UPDATE c_qrmenu_blocks SET f_section_id = NULL WHERE f_section_id = ?",
            "i",
            [$id],
            true
        );
        $this->select(
            "DELETE FROM c_qrmenu_sections_tr WHERE f_section_id = ?",
            "i",
            [$id],
            true
        );
        $this->delete("c_qrmenu_sections", $id);
        $this->result["removed"] = $id;
        $this->echoResult();
    }

    public function Blocks($params)
    {
        $sectionId = (int)($params->section ?? $params->f_section_id ?? $params->f_section ?? -1);
        $withItems = !isset($params->with_items) || (int)$params->with_items !== 0;

        $sql = "SELECT b.f_id, b.f_section_id, b.f_type, b.f_name, b.f_order, b.f_columns,
                       b.f_show_bullets,
                       b.f_price_mode, b.f_price, b.f_price_min, b.f_price_max,
                       b.f_image_webp, b.f_image_jpeg,
                       (SELECT COUNT(*) FROM c_qrmenu_block_items bi WHERE bi.f_block_id = b.f_id) AS f_item_count
                FROM c_qrmenu_blocks b";
        $types = "";
        $binds = [];
        if ($sectionId >= 0) {
            if ($sectionId === 0) {
                $sql .= " WHERE b.f_section_id IS NULL OR b.f_section_id = 0";
            } else {
                $sql .= " WHERE b.f_section_id = ?";
                $types = "i";
                $binds[] = $sectionId;
            }
        }
        $sql .= " ORDER BY COALESCE(b.f_section_id, 0), b.f_order, b.f_id";
        $rows = $this->select($sql, $types, $binds)->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $row) {
            $bid = (int)($row["f_id"] ?? 0);
            if (strtolower((string)($row["f_type"] ?? "")) === "package") {
                $this->ensurePackageBoardItems($bid);
            }
            $block = $this->formatBlockRow($row);
            if ($withItems) {
                $block["items"] = $this->loadBlockItems($bid);
            }
            // Refresh count after ensure.
            $block["f_item_count"] = $withItems
                ? count($block["items"])
                : (int)($row["f_item_count"] ?? 0);
            $out[] = $block;
        }
        $this->result["blocks"] = $out;
        $this->echoResult();
    }

    public function SaveBlock($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        $sectionId = (int)($params->section ?? $params->f_section_id ?? $params->f_section ?? 0);
        $type = $this->normalizeBlockType((string)($params->type ?? $params->f_type ?? "grid"));
        $nameHy = trim((string)($params->name_hy ?? $params->f_name_hy ?? ""));
        $name = trim((string)($params->name ?? $params->f_name ?? ""));
        if ($nameHy !== "") {
            $name = $nameHy;
        }
        $nameRu = trim((string)($params->name_ru ?? $params->f_name_ru ?? ""));
        $nameEn = trim((string)($params->name_en ?? $params->f_name_en ?? ""));
        $order = (int)($params->order ?? $params->f_order ?? 0);
        $columns = $this->normalizeColumns((int)($params->columns ?? $params->f_columns ?? 1));
        $showBullets = 1;
        if (isset($params->show_bullets) || isset($params->f_show_bullets)) {
            $showBullets = ((int)($params->show_bullets ?? $params->f_show_bullets)) ? 1 : 0;
        }
        $priceMode = $this->normalizeBlockPriceMode((string)($params->price_mode ?? $params->f_price_mode ?? "none"));
        $price = $this->nullableDecimal($params->price ?? $params->f_price ?? null);
        $priceMin = $this->nullableDecimal($params->price_min ?? $params->f_price_min ?? null);
        $priceMax = $this->nullableDecimal($params->price_max ?? $params->f_price_max ?? null);

        if ($order < 0) {
            $order = 0;
        }
        if ($order > 999999) {
            $order = 999999;
        }
        if ($sectionId > 0) {
            $sec = $this->select(
                "SELECT f_id FROM c_qrmenu_sections WHERE f_id = ? LIMIT 1",
                "i",
                [$sectionId]
            )->fetch_assoc();
            if (!$sec) {
                dieWithCode("section not found", 404);
            }
        }

        $fields = [
            "f_section_id" => $sectionId > 0 ? $sectionId : null,
            "f_type" => $type,
            "f_name" => $name,
            "f_order" => $order,
            "f_columns" => $columns,
            "f_show_bullets" => $showBullets,
            "f_price_mode" => $priceMode,
            "f_price" => $price,
            "f_price_min" => $priceMin,
            "f_price_max" => $priceMax,
        ];

        if ($id > 0) {
            $exists = $this->select(
                "SELECT f_id FROM c_qrmenu_blocks WHERE f_id = ? LIMIT 1",
                "i",
                [$id]
            )->fetch_assoc();
            if (!$exists) {
                dieWithCode("block not found", 404);
            }
            if ($sectionId <= 0) {
                $this->select(
                    "UPDATE c_qrmenu_blocks SET f_section_id = NULL WHERE f_id = ?",
                    "i",
                    [$id],
                    true
                );
                unset($fields["f_section_id"]);
            }
            $this->update("c_qrmenu_blocks", $fields, $id);
            if ($sectionId <= 0) {
                // already nulled
            }
        } else {
            $id = (int)$this->insert("c_qrmenu_blocks", $fields);
        }

        $translations = $this->normalizeNameTranslations($params->translations ?? null);
        $byLang = [];
        foreach ($translations as $tr) {
            $byLang[$tr["f_lang"]] = $tr;
        }
        if (isset($params->name_ru) || isset($params->f_name_ru) || $nameRu !== "") {
            $byLang["ru"] = ["f_lang" => "ru", "f_name" => $nameRu];
        }
        if (isset($params->name_en) || isset($params->f_name_en) || $nameEn !== "") {
            $byLang["en"] = ["f_lang" => "en", "f_name" => $nameEn];
        }
        save_entity_translations($this, "c_qrmenu_blocks_tr", "f_block_id", $id, array_values($byLang), false);

        if ($type === "package") {
            $this->ensurePackageBoardItems($id);
        }

        $row = $this->select(
            "SELECT b.*, (SELECT COUNT(*) FROM c_qrmenu_block_items bi WHERE bi.f_block_id = b.f_id) AS f_item_count
             FROM c_qrmenu_blocks b WHERE b.f_id = ? LIMIT 1",
            "i",
            [$id]
        )->fetch_assoc();
        $block = $this->formatBlockRow($row ?: ["f_id" => $id, "f_name" => $name]);
        $block["items"] = $this->loadBlockItems($id);
        $block["f_item_count"] = count($block["items"]);
        $this->result["block"] = $block;
        $this->echoResult();
    }

    /** Move one or many blocks to a section (section=0 → unassigned). */
    public function MoveBlocks($params)
    {
        $sectionId = (int)($params->section ?? $params->f_section_id ?? $params->f_section ?? 0);
        $rawIds = $params->ids ?? $params->blocks ?? $params->f_ids ?? null;
        $ids = [];
        if (is_array($rawIds) || $rawIds instanceof Traversable) {
            foreach ($rawIds as $v) {
                $id = (int)$v;
                if ($id > 0) {
                    $ids[] = $id;
                }
            }
        } elseif (is_string($rawIds) && $rawIds !== "") {
            foreach (preg_split('/[\s,;]+/', $rawIds) as $part) {
                $id = (int)$part;
                if ($id > 0) {
                    $ids[] = $id;
                }
            }
        } else {
            $one = (int)($params->id ?? $params->f_id ?? 0);
            if ($one > 0) {
                $ids[] = $one;
            }
        }
        $ids = array_values(array_unique($ids));
        if (!$ids) {
            dieWithCode("ids required", 400);
        }
        if ($sectionId > 0) {
            $sec = $this->select(
                "SELECT f_id FROM c_qrmenu_sections WHERE f_id = ? LIMIT 1",
                "i",
                [$sectionId]
            )->fetch_assoc();
            if (!$sec) {
                dieWithCode("section not found", 404);
            }
        }

        $moved = [];
        foreach ($ids as $id) {
            $exists = $this->select(
                "SELECT f_id FROM c_qrmenu_blocks WHERE f_id = ? LIMIT 1",
                "i",
                [$id]
            )->fetch_assoc();
            if (!$exists) {
                continue;
            }
            if ($sectionId > 0) {
                $this->update("c_qrmenu_blocks", ["f_section_id" => $sectionId], $id);
            } else {
                $this->select(
                    "UPDATE c_qrmenu_blocks SET f_section_id = NULL WHERE f_id = ?",
                    "i",
                    [$id],
                    true
                );
            }
            $moved[] = $id;
        }

        $this->result["moved"] = $moved;
        $this->result["section"] = $sectionId;
        $this->echoResult();
    }

    public function RemoveBlock($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $itemIds = $this->select(
            "SELECT f_id FROM c_qrmenu_block_items WHERE f_block_id = ?",
            "i",
            [$id]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($itemIds as $it) {
            $iid = (int)$it["f_id"];
            $this->select(
                "DELETE FROM c_qrmenu_block_items_tr WHERE f_item_id = ?",
                "i",
                [$iid],
                true
            );
        }
        $this->select(
            "DELETE FROM c_qrmenu_block_items WHERE f_block_id = ?",
            "i",
            [$id],
            true
        );
        $this->select(
            "DELETE FROM c_qrmenu_blocks_tr WHERE f_block_id = ?",
            "i",
            [$id],
            true
        );
        $this->delete("c_qrmenu_blocks", $id);
        $this->result["removed"] = $id;
        $this->echoResult();
    }

    public function SaveBlockItem($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        $blockId = (int)($params->block ?? $params->f_block_id ?? $params->block_id ?? 0);
        $kindRaw = $params->kind ?? $params->f_kind ?? null;
        $kind = $kindRaw !== null
            ? $this->normalizeItemKind((string)$kindRaw)
            : "dish";
        $qrmenuId = (int)($params->qrmenu ?? $params->f_qrmenu_id ?? $params->qrmenu_id ?? 0);
        $dishId = (int)($params->dish ?? $params->f_dish ?? 0);
        $nameHy = trim((string)($params->name_hy ?? $params->f_name_hy ?? ""));
        $name = trim((string)($params->name ?? $params->f_name ?? ""));
        if ($nameHy !== "") {
            $name = $nameHy;
        }
        $nameRu = trim((string)($params->name_ru ?? $params->f_name_ru ?? ""));
        $nameEn = trim((string)($params->name_en ?? $params->f_name_en ?? ""));
        $hasQueue = isset($params->queue) || isset($params->f_queue);
        $queue = $hasQueue ? (int)($params->queue ?? $params->f_queue) : 0;
        $hasPriceMode = isset($params->price_mode) || isset($params->f_price_mode);
        $priceMode = $hasPriceMode
            ? $this->normalizeItemPriceMode((string)($params->price_mode ?? $params->f_price_mode))
            : "from_menu";
        $hasPrice = property_exists($params, "price") || property_exists($params, "f_price")
            || isset($params->price) || isset($params->f_price);
        $hasPriceMin = isset($params->price_min) || isset($params->f_price_min);
        $hasPriceMax = isset($params->price_max) || isset($params->f_price_max);
        $price = $hasPrice ? $this->nullableDecimal($params->price ?? $params->f_price ?? null) : null;
        $priceMin = $hasPriceMin ? $this->nullableDecimal($params->price_min ?? $params->f_price_min ?? null) : null;
        $priceMax = $hasPriceMax ? $this->nullableDecimal($params->price_max ?? $params->f_price_max ?? null) : null;

        $existing = null;
        if ($id > 0) {
            $existing = $this->select(
                "SELECT f_id, f_block_id, f_kind, f_qrmenu_id, f_dish, f_name, f_queue,
                        f_price_mode, f_price, f_price_min, f_price_max
                 FROM c_qrmenu_block_items WHERE f_id = ? LIMIT 1",
                "i",
                [$id]
            )->fetch_assoc();
            if (!$existing) {
                dieWithCode("item not found", 404);
            }
            if ($blockId <= 0) {
                $blockId = (int)($existing["f_block_id"] ?? 0);
            }
            if ($kindRaw === null) {
                $kind = $this->normalizeItemKind((string)($existing["f_kind"] ?? "dish"));
            }
            if ($qrmenuId <= 0) {
                $qrmenuId = (int)($existing["f_qrmenu_id"] ?? 0);
            }
            if ($dishId <= 0) {
                $dishId = (int)($existing["f_dish"] ?? 0);
            }
            if ($name === "" && $nameHy === "" && !isset($params->name) && !isset($params->f_name)
                && !isset($params->name_hy) && !isset($params->f_name_hy)) {
                $name = (string)($existing["f_name"] ?? "");
            }
            if (!$hasQueue) {
                $queue = (int)($existing["f_queue"] ?? 0);
            }
            if (!$hasPriceMode) {
                $priceMode = $this->normalizeItemPriceMode((string)($existing["f_price_mode"] ?? "from_menu"));
            }
            if (!$hasPrice) {
                $price = $existing["f_price"] !== null ? (float)$existing["f_price"] : null;
            }
            if (!$hasPriceMin) {
                $priceMin = $existing["f_price_min"] !== null ? (float)$existing["f_price_min"] : null;
            }
            if (!$hasPriceMax) {
                $priceMax = $existing["f_price_max"] !== null ? (float)$existing["f_price_max"] : null;
            }
        }
        if ($blockId <= 0) {
            dieWithCode("block required", 400);
        }
        $block = $this->select(
            "SELECT f_id FROM c_qrmenu_blocks WHERE f_id = ? LIMIT 1",
            "i",
            [$blockId]
        )->fetch_assoc();
        if (!$block) {
            dieWithCode("block not found", 404);
        }

        if ($kind === "dish") {
            $menuId = (int)($params->menu ?? $params->f_menu ?? 0);
            if ($qrmenuId <= 0 && $dishId > 0) {
                $qr = $this->select(
                    "SELECT f_id, f_dish FROM c_qrmenu WHERE f_dish = ? LIMIT 1",
                    "i",
                    [$dishId]
                )->fetch_assoc();
                if ($qr) {
                    $qrmenuId = (int)$qr["f_id"];
                    $dishId = (int)$qr["f_dish"];
                }
            }
            // Not published yet: publish from source menu, then attach to block
            if ($qrmenuId <= 0 && $dishId > 0) {
                if ($menuId <= 0) {
                    $any = $this->select(
                        "SELECT f_menu FROM c_menu WHERE f_dish = ? AND f_state = 1 ORDER BY f_menu LIMIT 1",
                        "i",
                        [$dishId]
                    )->fetch_assoc();
                    $menuId = (int)($any["f_menu"] ?? 0);
                }
                if ($menuId <= 0) {
                    dieWithCode("dish is not in any source menu", 400);
                }
                $row = $this->select(
                    "SELECT mm.f_price, g.f_group
                     FROM c_menu mm
                     INNER JOIN c_goods g ON g.f_id = mm.f_dish
                     WHERE mm.f_menu = ? AND mm.f_dish = ? AND mm.f_state = 1
                     LIMIT 1",
                    "ii",
                    [$menuId, $dishId]
                )->fetch_assoc();
                if (!$row) {
                    dieWithCode("Dish not in source menu", 404);
                }
                $groupId = (int)$row["f_group"];
                $layout = "grid";
                if ($groupId > 0) {
                    $gr = $this->select(
                        "SELECT f_qr_layout FROM c_groups WHERE f_id = ? LIMIT 1",
                        "i",
                        [$groupId]
                    )->fetch_assoc();
                    if ($gr) {
                        $gl = strtolower(trim((string)($gr["f_qr_layout"] ?? "")));
                        if ($gl === "list" || $gl === "grid") {
                            $layout = $gl;
                        }
                    }
                }
                $qrmenuId = (int)$this->insert("c_qrmenu", [
                    "f_menu" => $menuId,
                    "f_dish" => $dishId,
                    "f_group" => $groupId,
                    "f_price" => (float)$row["f_price"],
                    "f_queue" => 0,
                    "f_layout" => $layout,
                    "f_enabled" => 1,
                ]);
            }
            if ($qrmenuId > 0) {
                $qr = $this->select(
                    "SELECT f_id, f_dish FROM c_qrmenu WHERE f_id = ? LIMIT 1",
                    "i",
                    [$qrmenuId]
                )->fetch_assoc();
                if (!$qr) {
                    dieWithCode("published dish not found", 404);
                }
                $dishId = (int)$qr["f_dish"];
                // Re-enable if previously disabled
                $this->update("c_qrmenu", ["f_enabled" => 1], $qrmenuId);
            } else {
                dieWithCode("qrmenu or dish required for kind=dish", 400);
            }
            if ($priceMode === "from_menu" || $priceMode === "") {
                $priceMode = "from_menu";
            }
        } elseif ($kind === "price") {
            $qrmenuId = 0;
            $dishId = 0;
            if (!in_array($priceMode, ["fixed", "range"], true)) {
                $priceMode = "fixed";
            }
            if ($priceMode === "fixed" && ($price === null || $price <= 0) && $existing) {
                $price = $existing["f_price"] !== null ? (float)$existing["f_price"] : null;
            }
        } else {
            $qrmenuId = 0;
            $dishId = 0;
            if ($priceMode === "from_menu") {
                $priceMode = "none";
            }
        }

        if ($queue < 0) {
            $queue = 0;
        }
        if ($queue > 999999) {
            $queue = 999999;
        }

        $fields = [
            "f_block_id" => $blockId,
            "f_kind" => $kind,
            "f_name" => $name,
            "f_queue" => $queue,
            "f_price_mode" => $priceMode,
        ];
        if ($qrmenuId > 0) {
            $fields["f_qrmenu_id"] = $qrmenuId;
        }
        if ($dishId > 0) {
            $fields["f_dish"] = $dishId;
        }
        // Db::insert/update bind null as string; only send decimals when set.
        if ($price !== null) {
            $fields["f_price"] = $price;
        }
        if ($priceMin !== null) {
            $fields["f_price_min"] = $priceMin;
        }
        if ($priceMax !== null) {
            $fields["f_price_max"] = $priceMax;
        }

        if ($id > 0) {
            $this->update("c_qrmenu_block_items", $fields, $id);
            if ($kind !== "dish") {
                $this->select(
                    "UPDATE c_qrmenu_block_items SET f_qrmenu_id = NULL, f_dish = NULL WHERE f_id = ?",
                    "i",
                    [$id],
                    true
                );
            }
            if ($price === null || $priceMin === null || $priceMax === null) {
                $nullSql = "UPDATE c_qrmenu_block_items SET ";
                $parts = [];
                if ($price === null) {
                    $parts[] = "f_price = NULL";
                }
                if ($priceMin === null) {
                    $parts[] = "f_price_min = NULL";
                }
                if ($priceMax === null) {
                    $parts[] = "f_price_max = NULL";
                }
                if ($parts) {
                    $this->select($nullSql . implode(", ", $parts) . " WHERE f_id = ?", "i", [$id], true);
                }
            }
        } else {
            if ($kind !== "dish") {
                // leave f_qrmenu_id / f_dish as table defaults (NULL)
            }
            $id = (int)$this->insert("c_qrmenu_block_items", $fields);
        }

        $translations = $this->normalizeNameTranslations($params->translations ?? null);
        $byLang = [];
        foreach ($translations as $tr) {
            $byLang[$tr["f_lang"]] = $tr;
        }
        if (isset($params->name_ru) || isset($params->f_name_ru) || $nameRu !== "") {
            $byLang["ru"] = ["f_lang" => "ru", "f_name" => $nameRu];
        }
        if (isset($params->name_en) || isset($params->f_name_en) || $nameEn !== "") {
            $byLang["en"] = ["f_lang" => "en", "f_name" => $nameEn];
        }
        save_entity_translations($this, "c_qrmenu_block_items_tr", "f_item_id", $id, array_values($byLang), false);

        $items = $this->loadBlockItems($blockId);
        $item = null;
        foreach ($items as $it) {
            if ((int)$it["f_id"] === $id) {
                $item = $it;
                break;
            }
        }
        $this->result["item"] = $item;
        $this->result["items"] = $items;
        $this->echoResult();
    }

    public function RemoveBlockItem($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $row = $this->select(
            "SELECT f_id, f_block_id FROM c_qrmenu_block_items WHERE f_id = ? LIMIT 1",
            "i",
            [$id]
        )->fetch_assoc();
        if (!$row) {
            dieWithCode("item not found", 404);
        }
        $blockId = (int)$row["f_block_id"];
        $this->select(
            "DELETE FROM c_qrmenu_block_items_tr WHERE f_item_id = ?",
            "i",
            [$id],
            true
        );
        $this->delete("c_qrmenu_block_items", $id);
        $this->result["removed"] = $id;
        $this->result["items"] = $this->loadBlockItems($blockId);
        $this->echoResult();
    }

    public function SetGroupSection($params)
    {
        $groupId = (int)($params->group ?? $params->f_group ?? 0);
        $sectionId = (int)($params->section ?? $params->f_qr_section ?? $params->f_section ?? 0);
        if ($groupId <= 0) {
            dieWithCode("group required", 400);
        }
        $exists = $this->select(
            "SELECT f_id FROM c_groups WHERE f_id = ? LIMIT 1",
            "i",
            [$groupId]
        )->fetch_assoc();
        if (!$exists) {
            dieWithCode("group not found", 404);
        }
        if ($sectionId > 0) {
            $sec = $this->select(
                "SELECT f_id FROM c_qrmenu_sections WHERE f_id = ? LIMIT 1",
                "i",
                [$sectionId]
            )->fetch_assoc();
            if (!$sec) {
                dieWithCode("section not found", 404);
            }
            $this->update("c_groups", ["f_qr_section" => $sectionId], $groupId);
        } else {
            $this->select(
                "UPDATE c_groups SET f_qr_section = NULL WHERE f_id = ?",
                "i",
                [$groupId],
                true
            );
            $sectionId = 0;
        }
        $this->result["group"] = $groupId;
        $this->result["section"] = $sectionId;
        $this->echoResult();
    }

    /** Set f_layout for all published QR dishes in an existing goods group. */
    public function SetGroupLayout($params)
    {
        $groupId = (int)($params->group ?? $params->f_group ?? 0);
        $layout = strtolower(trim((string)($params->layout ?? $params->f_layout ?? "")));
        if ($groupId <= 0) {
            dieWithCode("group required", 400);
        }
        if (!in_array($layout, ["grid", "list"], true)) {
            dieWithCode("layout must be grid or list", 400);
        }
        $this->syncQrGroupsFromGoods();
        $this->select(
            "UPDATE c_groups SET f_qr_layout = ? WHERE f_id = ?",
            "si",
            [$layout, $groupId],
            true
        );
        $this->select(
            "UPDATE c_qrmenu q
             INNER JOIN c_goods g ON g.f_id = q.f_dish
             SET q.f_layout = ?, q.f_group = g.f_group
             WHERE g.f_group = ?",
            "si",
            [$layout, $groupId],
            true
        );
        $this->result["group"] = $groupId;
        $this->result["layout"] = $layout;
        $this->echoResult();
    }

    /** Set c_groups.f_order (QR catalog / nav sort: lower first). */
    public function SetGroupOrder($params)
    {
        $groupId = (int)($params->group ?? $params->f_group ?? 0);
        if ($groupId <= 0) {
            dieWithCode("group required", 400);
        }
        if (!isset($params->order) && !isset($params->f_order)) {
            dieWithCode("order required", 400);
        }
        $order = (int)($params->order ?? $params->f_order);
        if ($order < 0) {
            $order = 0;
        }
        if ($order > 999999) {
            $order = 999999;
        }
        $exists = $this->select(
            "SELECT f_id FROM c_groups WHERE f_id = ? LIMIT 1",
            "i",
            [$groupId]
        )->fetch_assoc();
        if (!$exists) {
            dieWithCode("group not found", 404);
        }
        $this->update("c_groups", ["f_order" => $order], $groupId);
        $this->result["group"] = $groupId;
        $this->result["order"] = $order;
        $this->echoResult();
    }

    public function Source($params)
    {
        $menuId = (int)($params->menu ?? $params->f_menu ?? 0);
        $menus = $this->select(
            "SELECT f_id, f_name FROM c_menu_names WHERE f_enabled = 1 ORDER BY f_name, f_id"
        )->fetch_all(MYSQLI_ASSOC);
        $this->result["menus"] = $menus;
        if ($menuId <= 0 && !empty($menus)) {
            foreach ($menus as $m) {
                if (strcasecmp((string)$m["f_name"], "Elite") === 0) {
                    $menuId = (int)$m["f_id"];
                    break;
                }
            }
            if ($menuId <= 0) {
                $menuId = (int)$menus[0]["f_id"];
            }
        }
        $dishes = [];
        if ($menuId > 0) {
            $dishes = $this->select(
                "SELECT mm.f_dish, mm.f_price, mm.f_state,
                        g.f_name, g.f_group, g.f_queue,
                        gr.f_name AS f_group_name,
                        CASE WHEN q.f_id IS NULL THEN 0 ELSE 1 END AS f_published
                 FROM c_menu mm
                 INNER JOIN c_goods g ON g.f_id = mm.f_dish
                 LEFT JOIN c_groups gr ON gr.f_id = g.f_group
                 LEFT JOIN c_qrmenu q ON q.f_dish = mm.f_dish
                 WHERE mm.f_menu = ? AND mm.f_state = 1 AND g.f_type IN (1, 2, 5)
                 ORDER BY COALESCE(gr.f_order, 9999), gr.f_name, COALESCE(g.f_queue, 9999), g.f_name",
                "i",
                [$menuId]
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($dishes as &$dish) {
                $dish["f_price"] = (float)($dish["f_price"] ?? 0);
                $dish["f_dish"] = (int)($dish["f_dish"] ?? 0);
                $dish["f_group"] = (int)($dish["f_group"] ?? 0);
                $dish["f_published"] = (int)($dish["f_published"] ?? 0);
            }
            unset($dish);
        }
        $this->result["menu_id"] = $menuId;
        $this->result["dishes"] = $dishes;
        $this->echoResult();
    }

    public function Add($params)
    {
        $menuId = (int)($params->menu ?? $params->f_menu ?? 0);
        $dishId = (int)($params->dish ?? $params->f_dish ?? 0);
        if ($menuId <= 0 || $dishId <= 0) {
            dieWithCode("menu and dish required", 400);
        }
        $row = $this->select(
            "SELECT mm.f_price, g.f_group
             FROM c_menu mm
             INNER JOIN c_goods g ON g.f_id = mm.f_dish
             WHERE mm.f_menu = ? AND mm.f_dish = ? AND mm.f_state = 1
             LIMIT 1",
            "ii",
            [$menuId, $dishId]
        )->fetch_assoc();
        if (!$row) {
            dieWithCode("Dish not in source menu", 404);
        }
        $groupId = (int)$row["f_group"];
        $layout = strtolower(trim((string)($params->layout ?? $params->f_layout ?? "")));
        if (!in_array($layout, ["grid", "list"], true)) {
            $layout = "grid";
        }
        // Prefer saved group QR layout (checkbox in editor).
        if ($groupId > 0) {
            $gr = $this->select(
                "SELECT f_qr_layout FROM c_groups WHERE f_id = ? LIMIT 1",
                "i",
                [$groupId]
            )->fetch_assoc();
            if ($gr) {
                $gl = strtolower(trim((string)($gr["f_qr_layout"] ?? "")));
                if ($gl === "list" || $gl === "grid") {
                    $layout = $gl;
                }
            }
        }
        // Keep column in sync with menu; display/API always join c_menu anyway.
        $menuPrice = (float)$row["f_price"];
        $queue = isset($params->queue) ? (int)$params->queue : 0;
        $existing = $this->select(
            "SELECT f_id FROM c_qrmenu WHERE f_dish = ? LIMIT 1",
            "i",
            [$dishId]
        )->fetch_assoc();
        if ($existing) {
            $this->update("c_qrmenu", [
                "f_menu" => $menuId,
                "f_group" => $groupId,
                "f_price" => $menuPrice,
                "f_queue" => $queue,
                "f_layout" => $layout,
                "f_enabled" => 1,
            ], (int)$existing["f_id"]);
            $this->result["f_id"] = (int)$existing["f_id"];
            $this->result["updated"] = true;
        } else {
            $id = $this->insert("c_qrmenu", [
                "f_menu" => $menuId,
                "f_dish" => $dishId,
                "f_group" => $groupId,
                "f_price" => $menuPrice,
                "f_queue" => $queue,
                "f_layout" => $layout,
                "f_enabled" => 1,
            ]);
            $this->result["f_id"] = (int)$id;
            $this->result["updated"] = false;
        }
        $this->echoResult();
    }

    public function Save($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $fields = [];
        // Price is owned by c_menu — ignore client price on QR update.
        if (isset($params->queue) || isset($params->f_queue)) {
            $fields["f_queue"] = (int)($params->queue ?? $params->f_queue);
        }
        if (isset($params->layout) || isset($params->f_layout)) {
            $layout = strtolower(trim((string)($params->layout ?? $params->f_layout)));
            if (in_array($layout, ["grid", "list"], true)) {
                $fields["f_layout"] = $layout;
            }
        }
        if (isset($params->enabled) || isset($params->f_enabled)) {
            $fields["f_enabled"] = (int)($params->enabled ?? $params->f_enabled) ? 1 : 0;
        }
        if (!$fields) {
            dieWithCode("nothing to update", 400);
        }
        $this->update("c_qrmenu", $fields, $id);
        $this->result["f_id"] = $id;
        $this->echoResult();
    }

    public function Remove($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $row = $this->select("SELECT * FROM c_qrmenu WHERE f_id = ? LIMIT 1", "i", [$id])->fetch_assoc();
        if ($row) {
            $this->deleteMediaSet($row);
            $this->delete("c_qrmenu", $id);
        }
        $this->result["removed"] = $id;
        $this->echoResult();
    }

    /**
     * Multipart: data JSON {id} + file field "image"
     * or JSON body: {id, image_base64} (raw or data-URL).
     */
    public function Upload($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $row = $this->select("SELECT * FROM c_qrmenu WHERE f_id = ? LIMIT 1", "i", [$id])->fetch_assoc();
        if (!$row) {
            dieWithCode("Not found", 404);
        }
        $bin = $this->imageBinaryFromUploadParams($params);
        if ($bin === "") {
            dieWithCode("image file or image_base64 required", 400);
        }

        $this->deleteMediaSet($row);
        $fields = $this->storeUploadedImage($id, $bin);
        $this->update("c_qrmenu", $fields, $id);
        $this->result["f_id"] = $id;
        $this->result["paths"] = $fields;
        $this->echoResult();
    }

    public function ClearImage($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $row = $this->select("SELECT * FROM c_qrmenu WHERE f_id = ? LIMIT 1", "i", [$id])->fetch_assoc();
        if (!$row) {
            dieWithCode("Not found", 404);
        }
        $this->deleteMediaSet($row);
        $this->update("c_qrmenu", [
            "f_image_avif" => null,
            "f_image_webp" => null,
            "f_image_jpeg" => null,
            "f_thumb_webp" => null,
            "f_thumb_jpeg" => null,
            "f_image_w" => null,
            "f_image_h" => null,
        ], $id);
        $this->result["f_id"] = $id;
        $this->echoResult();
    }

    /** Return JPEG as base64 for FrontDesk preview. Optional full=1 uses full image. */
    public function Image($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            dieWithCode("id required", 400);
        }
        $full = (int)($params->full ?? 0) === 1;
        $row = $this->select("SELECT * FROM c_qrmenu WHERE f_id = ? LIMIT 1", "i", [$id])->fetch_assoc();
        if (!$row) {
            dieWithCode("Not found", 404);
        }
        $rel = "";
        if ($full) {
            $rel = trim((string)($row["f_image_jpeg"] ?? ""));
            if ($rel === "") {
                $rel = trim((string)($row["f_image_webp"] ?? ""));
            }
        } else {
            $rel = trim((string)($row["f_thumb_jpeg"] ?? ""));
            if ($rel === "") {
                $rel = trim((string)($row["f_image_jpeg"] ?? ""));
            }
        }
        if ($rel === "") {
            $this->result["f_id"] = $id;
            $this->result["has_image"] = 0;
            $this->result["image_base64"] = "";
            $this->echoResult();
            return;
        }
        $path = $this->mediaFilePath($rel);
        if ($path === "" || !is_file($path)) {
            dieWithCode("image file missing on disk", 404);
        }
        $bin = file_get_contents($path);
        if ($bin === false || $bin === "") {
            dieWithCode("empty image file", 500);
        }
        $this->result["f_id"] = $id;
        $this->result["has_image"] = 1;
        $this->result["mime"] = "image/jpeg";
        $this->result["image_base64"] = base64_encode($bin);
        $this->echoResult();
    }

    private function deleteMediaSet(array $row): void
    {
        foreach (["f_image_avif", "f_image_webp", "f_image_jpeg", "f_thumb_webp", "f_thumb_jpeg"] as $key) {
            $rel = trim((string)($row[$key] ?? ""));
            if ($rel === "") {
                continue;
            }
            $path = $this->mediaFilePath($rel);
            if ($path === "" || !is_file($path)) {
                continue;
            }
            // @unlink still hits stacktrace_error_handler; swallow so Remove/ClearImage stay clean.
            $prev = set_error_handler(static function () {
                return true;
            });
            try {
                unlink($path);
            } finally {
                if ($prev !== null) {
                    set_error_handler($prev);
                } else {
                    restore_error_handler();
                }
            }
        }
    }

    /** Default QR settings when table missing / empty. */
    private function defaultQrSettings(): array
    {
        return [
            "lang_hy" => 1,
            "lang_ru" => 1,
            "lang_en" => 1,
        ];
    }

    /** @return array{lang_hy:int,lang_ru:int,lang_en:int} */
    private function loadQrSettings(): array
    {
        $out = $this->defaultQrSettings();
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
            // Table may be missing until migration 265.
        }
        if (($out["lang_hy"] + $out["lang_ru"] + $out["lang_en"]) < 1) {
            $out["lang_hy"] = 1;
        }
        return $out;
    }

    public function Settings($params)
    {
        $this->result["settings"] = $this->loadQrSettings();
        $this->echoResult();
    }

    public function SaveSettings($params)
    {
        $cur = $this->loadQrSettings();
        $src = $params->settings ?? $params;
        foreach (["lang_hy", "lang_ru", "lang_en"] as $key) {
            if (isset($src->$key) || (is_array($src) && isset($src[$key]))) {
                $v = is_object($src) ? $src->$key : $src[$key];
                $cur[$key] = (int)$v ? 1 : 0;
            }
        }
        if (($cur["lang_hy"] + $cur["lang_ru"] + $cur["lang_en"]) < 1) {
            dieWithCode("at least one language must be enabled", 400);
        }
        foreach ($cur as $key => $val) {
            $exists = $this->select(
                "SELECT f_key FROM c_qrmenu_settings WHERE f_key = ? LIMIT 1",
                "s",
                [$key]
            )->fetch_assoc();
            if ($exists) {
                $this->select(
                    "UPDATE c_qrmenu_settings SET f_value = ? WHERE f_key = ?",
                    "ss",
                    [(string)$val, $key],
                    true
                );
            } else {
                $this->insert("c_qrmenu_settings", [
                    "f_key" => $key,
                    "f_value" => (string)$val,
                ]);
            }
        }
        $this->result["settings"] = $cur;
        $this->echoResult();
    }

    /**
     * Plaintext websale API token for FrontDesk partner-site tester (current DB).
     * POST /engine/v2/officen/qrmenu/websale-token
     */
    public function WebsaleToken($params)
    {
        require_once __DIR__ . "/editors/apikeys.php";
        unset($params);
        $row = $this->select(
            "SELECT k.f_token
             FROM external_api_key k
             WHERE k.f_enabled = 1 AND k.f_partner = ?
             ORDER BY k.f_id DESC
             LIMIT 1",
            "s",
            [ApiKeys::PARTNER_WEBSALE]
        )->fetch_assoc();
        $this->result["token"] = (string)($row["f_token"] ?? "");
        $this->echoResult();
    }

    /**
     * Same payload the partner site gets (catalog + stock), for FrontDesk preview.
     * POST /engine/v2/officen/qrmenu/websale-preview
     */
    public function WebsalePreview($params)
    {
        require_once __DIR__ . "/editors/apikeys.php";
        unset($params);

        $groupsSql = <<<SQL
            SELECT
                gr.f_id,
                gr.f_name AS f_hy,
                COALESCE(NULLIF(TRIM(tr_ru.f_name), ''), 'To translate') AS f_ru,
                COALESCE(NULLIF(TRIM(tr_en.f_name), ''), 'To translate') AS f_en
            FROM c_groups gr
            LEFT JOIN c_groups_tr tr_ru ON tr_ru.f_group_id = gr.f_id AND tr_ru.f_lang = 'ru'
            LEFT JOIN c_groups_tr tr_en ON tr_en.f_group_id = gr.f_id AND tr_en.f_lang = 'en'
            WHERE (
                CAST(COALESCE(JSON_VALUE(gr.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
                OR EXISTS (
                    SELECT 1
                    FROM c_goods g
                    WHERE g.f_group = gr.f_id
                      AND g.f_enabled = 1
                      AND CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
                )
            )
            ORDER BY COALESCE(gr.f_order, 9999), gr.f_name
        SQL;

        $goodsSql = <<<SQL
            SELECT
                g.f_id,
                g.f_group,
                g.f_name AS f_hy,
                COALESCE(NULLIF(TRIM(tr_ru.f_name), ''), 'To translate') AS f_ru,
                COALESCE(NULLIF(TRIM(tr_en.f_name), ''), 'To translate') AS f_en,
                g.f_unit,
                g.f_scancode AS f_sku,
                gp.f_price1 AS f_retail,
                gp.f_price1disc AS f_retail_discounted,
                JSON_VALUE(g.f_data, '$.f_big_image_url') AS f_big_image_url,
                JSON_VALUE(g.f_data, '$.f_small_image_url') AS f_small_image_url
            FROM c_goods g
            LEFT JOIN c_goods_prices gp ON gp.f_goods = g.f_id AND gp.f_currency = 1
            LEFT JOIN c_goods_tr tr_ru ON tr_ru.f_goods_id = g.f_id AND tr_ru.f_lang = 'ru'
            LEFT JOIN c_goods_tr tr_en ON tr_en.f_goods_id = g.f_id AND tr_en.f_lang = 'en'
            WHERE g.f_enabled = 1
              AND CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
            ORDER BY g.f_name
        SQL;

        $storeId = 0;
        $keyRow = $this->select(
            "SELECT k.f_store_id
             FROM external_api_key k
             WHERE k.f_enabled = 1 AND k.f_partner = ?
             ORDER BY k.f_id DESC
             LIMIT 1",
            "s",
            [ApiKeys::PARTNER_WEBSALE]
        )->fetch_assoc();
        if ($keyRow) {
            $storeId = (int)($keyRow["f_store_id"] ?? 0);
        }
        if ($storeId <= 0) {
            $st = $this->select("SELECT f_id FROM c_storages ORDER BY f_id LIMIT 1")->fetch_assoc();
            $storeId = (int)($st["f_id"] ?? 0);
        }

        $qtyBySku = [];
        if ($storeId > 0) {
            $stockRows = $this->select(
                "SELECT g.f_scancode AS sku, COALESCE(SUM(st.f_qty_left), 0) AS qty
                 FROM c_goods g
                 LEFT JOIN store_stock st ON st.f_item_id = g.f_id AND st.f_store_id = ?
                 WHERE g.f_enabled = 1
                   AND CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
                 GROUP BY g.f_id, g.f_scancode",
                "i",
                [$storeId]
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($stockRows as $row) {
                $sku = (string)($row["sku"] ?? "");
                $qtyBySku[$sku] = (string)$row["qty"];
            }
        }

        $goods = $this->select($goodsSql)->fetch_all(MYSQLI_ASSOC);
        foreach ($goods as &$g) {
            $sku = (string)($g["f_sku"] ?? "");
            $g["f_qty"] = $qtyBySku[$sku] ?? "0";
            $g["f_small_image_url"] = $this->absolutePublicUrl((string)($g["f_small_image_url"] ?? ""));
            $g["f_big_image_url"] = $this->absolutePublicUrl((string)($g["f_big_image_url"] ?? ""));
        }
        unset($g);

        $this->result["groups"] = $this->select($groupsSql)->fetch_all(MYSQLI_ASSOC);
        $this->result["goods"] = $goods;
        $this->result["store"] = $storeId;
        $this->echoResult();
    }

    private function absolutePublicUrl(string $url): string
    {
        $url = trim($url);
        if ($url === "") {
            return "";
        }
        if (preg_match('#^https?://#i', $url)) {
            return $url;
        }
        $scheme = (!empty($_SERVER["HTTPS"]) && $_SERVER["HTTPS"] !== "off") ? "https" : "http";
        $host = (string)($_SERVER["HTTP_HOST"] ?? "");
        if ($host === "") {
            return $url;
        }
        return $scheme . "://" . $host . (str_starts_with($url, "/") ? $url : "/" . $url);
    }

    /**
     * Place a test order as the external websale partner would.
     * Auth: FrontDesk staff session. Uses configured websale API key settings.
     * POST /engine/v2/officen/qrmenu/websale-purchase
     * Body: { "payment-method": 1|2|4|7, "items": [ {"sku":"...","qty":1,"price":100}, ... ] }
     */
    public function WebsalePurchase($params)
    {
        require_once __DIR__ . "/editors/apikeys.php";
        require_once __DIR__ . "/../waiter/order.php";
        require_once __DIR__ . "/../waiter/cashbox.php";
        require_once __DIR__ . "/../worker/dict-payment.php";

        $keyRow = $this->select(
            "SELECT k.f_id, k.f_table_id, k.f_store_id, k.f_enabled,
                    k.f_cashbox_cash_id, k.f_cashbox_card_id, k.f_cashbox_idram_id, k.f_cashbox_telcell_id
             FROM external_api_key k
             WHERE k.f_enabled = 1 AND k.f_partner = ?
             ORDER BY k.f_id DESC
             LIMIT 1",
            "s",
            [ApiKeys::PARTNER_WEBSALE]
        )->fetch_assoc();
        if (!$keyRow) {
            dieWithCode("websale API key is not configured", 400);
        }
        $tableId = (int)($keyRow["f_table_id"] ?? 0);
        $storeId = (int)($keyRow["f_store_id"] ?? 0);
        $cashCash = (int)($keyRow["f_cashbox_cash_id"] ?? 0);
        $cashCard = (int)($keyRow["f_cashbox_card_id"] ?? 0);
        $cashIdram = (int)($keyRow["f_cashbox_idram_id"] ?? 0);
        $cashTelcell = (int)($keyRow["f_cashbox_telcell_id"] ?? 0);
        if ($tableId <= 0 || $storeId <= 0 || $cashCash <= 0 || $cashCard <= 0 || $cashIdram <= 0 || $cashTelcell <= 0) {
            dieWithCode("websale API key is not fully configured (table, store, cash/card/idram/telcell cashboxes)", 400);
        }

        if (empty($params->items) || !is_array($params->items)) {
            dieWithCode("Empty list of goods");
        }

        $method = (int)($params->{"payment-method"} ?? $params->payment_method ?? 0);
        $allowedPay = [
            PAYMENT_TYPE_CASH,
            PAYMENT_TYPE_CARD,
            PAYMENT_TYPE_IDRAM,
            PAYMENT_TELCELL,
        ];
        if (!in_array($method, $allowedPay, true)) {
            dieWithCode("payment-method is required (1 cash, 2 card, 4 idram, 7 telcell)", 400);
        }
        if ($method === PAYMENT_TYPE_CASH) {
            $cashboxId = $cashCash;
        } elseif ($method === PAYMENT_TYPE_CARD) {
            $cashboxId = $cashCard;
        } elseif ($method === PAYMENT_TYPE_IDRAM) {
            $cashboxId = $cashIdram;
        } else {
            $cashboxId = $cashTelcell;
        }

        $items = [];
        foreach ($params->items as $item) {
            $item = is_array($item) ? (object)$item : $item;
            $sku = trim((string)($item->sku ?? ""));
            if ($sku === "") {
                dieWithCode("SKU is required");
            }
            $qty = (float)($item->qty ?? 0);
            if ($qty < 0.0001) {
                dieWithCode("Invalid qty for SKU: " . $sku);
            }
            $row = $this->select(
                "SELECT g.f_id, g.f_name, g.f_scancode, g.f_enabled,
                        CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) AS f_goods_online
                 FROM c_goods g
                 WHERE g.f_scancode=? LIMIT 1",
                "s",
                [$sku]
            )->fetch_assoc();
            if (!$row) {
                dieWithCode("Goods not found: " . $sku);
            }
            if ((int)$row["f_enabled"] !== 1) {
                dieWithCode("Goods is disabled: " . $sku);
            }
            if ((int)$row["f_goods_online"] !== 1) {
                dieWithCode("Goods not available for online sale: " . $sku);
            }
            $price = isset($item->price) ? (float)$item->price : 0.0;
            if ($price < 0.0001) {
                $pr = $this->select(
                    "SELECT f_price1, f_price1disc FROM c_goods_prices WHERE f_goods=? AND f_currency=1 LIMIT 1",
                    "i",
                    [(int)$row["f_id"]]
                )->fetch_assoc();
                $disc = (float)($pr["f_price1disc"] ?? 0);
                $retail = (float)($pr["f_price1"] ?? 0);
                $price = ($disc > 0.0001 && $disc + 0.0001 < $retail) ? $disc : $retail;
            }
            $items[] = (object)[
                "goods_id" => (int)$row["f_id"],
                "dish" => (int)$row["f_id"],
                "name" => $row["f_name"],
                "store" => $storeId,
                "qty" => $qty,
                "price" => $price,
            ];
        }

        $ord = new Order();
        $ord->adoptAuthFrom($this);
        $cc = new Cashbox();
        $cc->adoptAuthFrom($this);
        $session = $cc->ensureDailyOpenSession($cashboxId, (int)$this->userid, 0);
        if (!$session || empty($session["f_id"])) {
            dieWithCode(Translator::t("No active cashbox session"));
        }

        $order = $ord->createClosedSaleFromItems((object)[
            "table" => $tableId,
            "cashbox_id" => $cashboxId,
            "cash_session_id" => (int)$session["f_id"],
            "staff_id" => 0,
            "order_id" => "auto",
            "items" => $items,
            "payment_method" => $method,
            "service_factor" => 0,
            "discount_factor" => 0,
            "costumer" => $params->costumer ?? $params->customer ?? null,
            "allow_negative_stock" => true,
            "websale_api_key_id" => (int)$keyRow["f_id"],
        ]);

        $this->result["f_id"] = (string)($order["f_id"] ?? "");
        $this->result["store"] = $storeId;
        $this->result["payment_method"] = $method;
        $this->echoResult();
    }
}
