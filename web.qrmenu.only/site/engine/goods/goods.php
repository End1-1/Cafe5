<?php
# (C) 2024-2025 Kudryashov Vasili
# Last modifed - 2025-03-22 13:40:14
require_once __DIR__ . "/../app.php";

class Goods extends PClass
{
    private $id;
    public function __construct()
    {
        parent::__construct();
        $this->id = empty($this->params->id) ? 0 : $this->params->id;
    }

    public function open()
    {
        $imageRow = stmtall(
            "select f_image from c_goods_images where f_id=?",
            "i",
            [$this->id]
        )->fetch_assoc();
        $this->result["image"] = $imageRow["f_image"] ?? "";

        $goods = stmtall("select * from c_goods where f_id=?", "i", [$this->id])->fetch_assoc();
        $typename = stmtall("select f_value from l_dictionary where f_dict='c_goods_type' and f_lang='hy' and f_dict_id=?", "i", [$goods["f_type"]])->fetch_assoc();
        $goods["f_type_name"] = $typename["f_value"];
        $this->result["goods"] = $goods;

        $complect = stmtall("select c.f_id, c.f_goods, concat(g.f_name, if(g.f_scancode is null, '', concat(' ', g.f_scancode))) as f_goodsname, "
            . "c.f_qty, u.f_name as f_unitname, "
            . "g.f_lastinputprice, c.f_qty*g.f_lastinputprice as f_total "
            . "from c_goods_complectation c "
            . "left join c_goods g on g.f_id=c.f_goods "
            . "left join c_units u on u.f_id=g.f_unit "
            . "where c.f_base=?", "i", [$this->id])->fetch_all(MYSQLI_ASSOC);
        $this->result["complect"] = $complect;

        $goodsPrices = stmtall("select * from c_goods_prices where f_goods=?", "i", [$this->id])->fetch_all(MYSQLI_ASSOC);
        $this->result["goods_prices"] = $goodsPrices;

        $astable = stmtall("select f_asdbid, f_ascode from as_convert where f_table='c_goods' and f_tableid=?", "i", [$this->id])->fetch_all(MYSQLI_ASSOC);
        $this->result["astable"] = $astable;

        $bc = $this->stmtall("select f_id from c_goods_multiscancode where f_goods=?", "i", [$this->id])->fetch_all(MYSQLI_NUM);
        $barcodes = [];
        foreach ($bc as $b) {
            array_push($barcodes, $b[0]);
        }
        $this->result["barcodes"] = $barcodes;

        $sql = <<<EOD
        SELECT m.f_id, m.f_name as f_menu_name, mm.f_price, mm.f_store, mm.f_print1, mm.f_print2, mm.f_state, mm.f_recent
        FROM c_menu_names m
        LEFT JOIN c_menu mm ON mm.f_menu=m.f_id and  mm.f_dish=?
        EOD;
        $menu = stmtall($sql, "i", [$this->id])->fetch_all(MYSQLI_ASSOC);
        $this->result["menu"] = $menu;
        $storages = stmtall("select f_id, f_name from c_storages where f_state=1")->fetch_all(MYSQLI_ASSOC);
        $this->result["storages"] = $storages;
        $printers = stmtall("select f_name from d_printers")->fetch_all(MYSQLI_ASSOC);
        try {
            $aliases = stmtall(
                "SELECT DISTINCT TRIM(f_alias) AS f_name FROM d_print_aliases
                 WHERE LENGTH(TRIM(IFNULL(f_alias, ''))) > 0"
            )->fetch_all(MYSQLI_ASSOC);
            $seen = [];
            foreach ($printers as $p) {
                $n = trim((string)($p["f_name"] ?? ""));
                if ($n !== "") {
                    $seen[mb_strtolower($n)] = true;
                }
            }
            foreach ($aliases as $a) {
                $n = trim((string)($a["f_name"] ?? ""));
                if ($n === "" || isset($seen[mb_strtolower($n)])) {
                    continue;
                }
                $seen[mb_strtolower($n)] = true;
                $printers[] = ["f_name" => $n];
            }
        } catch (Exception $e) {
        }
        $this->result["printers"] = $printers;

        require_once __DIR__ . "/../v2/worker/locale.php";
        $this->result["translations"] = load_entity_translations(null, "c_goods_tr", "f_goods_id", (int)$this->id);

        $packAsBase = $this->stmtall(
            "SELECT p.f_id, p.f_goods, p.f_base, p.f_qty, g.f_name AS f_goods_name, u.f_name AS f_unit_name
             FROM c_goods_packaging p
             LEFT JOIN c_goods g ON g.f_id = p.f_goods
             LEFT JOIN c_units u ON u.f_id = g.f_unit
             WHERE p.f_base=?
             ORDER BY g.f_name",
            "i",
            [$this->id]
        )->fetch_all(MYSQLI_ASSOC);
        $this->result["packaging_variants"] = $packAsBase;

        // Places that block deleteGoods() (except legacy d_recipes — those are deleted on remove).
        $this->result["used_in_recipes"] = $this->usedInRecipesList((int)$this->id);

        $this->echoResult();
    }

    /**
     * Replace current goods with another component in selected complectation/packaging recipes.
     * Params: id (old goods), new_goods, items: [{f_id, f_source}, ...]
     */
    public function replaceInRecipes()
    {
        $oldId = (int)$this->id;
        $newId = (int)($this->params->new_goods ?? 0);
        if ($oldId <= 0) {
            exitError(tr("Goods is not saved"));
        }
        if ($newId <= 0) {
            exitError(tr("Select goods"));
        }
        if ($newId === $oldId) {
            exitError(tr("Cannot replace with the same goods"));
        }
        $newExists = $this->stmtall("select f_id from c_goods where f_id=?", "i", [$newId])->fetch_assoc();
        if (empty($newExists)) {
            exitError(tr("Goods not found"));
        }

        $items = $this->params->items ?? [];
        if (is_object($items)) {
            $items = (array)$items;
        }
        if (!is_array($items) || count($items) === 0) {
            exitError(tr("Nothing selected"));
        }

        $this->db->begin_transaction();
        $replaced = 0;
        foreach ($items as $it) {
            $row = is_object($it) ? get_object_vars($it) : (array)$it;
            $baseId = (int)($row["f_id"] ?? 0);
            $source = (string)($row["f_source"] ?? "");
            if ($baseId <= 0) {
                continue;
            }
            if ($source === "Own complectation") {
                $this->db->rollback();
                exitError(tr("Own complectation cannot be replaced this way"));
            }
            if ($source === "Complectation") {
                if ($newId === $baseId) {
                    $this->db->rollback();
                    exitError(tr("Cannot add the same goods as a component"));
                }
                if (!$this->replaceComplectationComponent($baseId, $oldId, $newId)) {
                    $this->db->rollback();
                    exitError(tr("Component not found in recipe") . " #" . $baseId);
                }
                $replaced++;
            } elseif ($source === "Packaging") {
                if ($newId === $baseId) {
                    $this->db->rollback();
                    exitError(tr("Packaging cannot be the same as the base goods"));
                }
                $err = $this->replacePackagingComponent($baseId, $oldId, $newId);
                if ($err !== "") {
                    $this->db->rollback();
                    exitError($err);
                }
                $replaced++;
            } else {
                $this->db->rollback();
                exitError(tr("Unknown source"));
            }
        }
        if ($replaced === 0) {
            $this->db->rollback();
            exitError(tr("Nothing selected"));
        }
        $this->db->commit();

        $this->result["replaced"] = $replaced;
        $this->result["used_in_recipes"] = $this->usedInRecipesList($oldId);
        $this->echoResult();
    }

    private function usedInRecipesList(int $goodsId): array
    {
        $usedInRecipes = [];

        $asComponent = $this->stmtall(
            "SELECT c.f_base AS f_id,
                    COALESCE(gr.f_name, '') AS f_group_name,
                    COALESCE(gb.f_name, '') AS f_name,
                    c.f_qty,
                    COALESCE(u.f_name, '') AS f_unit_name
             FROM c_goods_complectation c
             LEFT JOIN c_goods gb ON gb.f_id = c.f_base
             LEFT JOIN c_groups gr ON gr.f_id = gb.f_group
             LEFT JOIN c_goods gc ON gc.f_id = c.f_goods
             LEFT JOIN c_units u ON u.f_id = gc.f_unit
             WHERE c.f_goods = ?
             ORDER BY gr.f_name, gb.f_name",
            "i",
            [$goodsId]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($asComponent as $row) {
            $row["f_source"] = "Complectation";
            $usedInRecipes[] = $row;
        }

        // Own recipe (f_base = this goods) belongs on the Complectation tab, not here.

        $asPackaging = $this->stmtall(
            "SELECT p.f_base AS f_id,
                    COALESCE(gr.f_name, '') AS f_group_name,
                    COALESCE(gb.f_name, '') AS f_name,
                    p.f_qty,
                    COALESCE(u.f_name, '') AS f_unit_name
             FROM c_goods_packaging p
             LEFT JOIN c_goods gb ON gb.f_id = p.f_base
             LEFT JOIN c_groups gr ON gr.f_id = gb.f_group
             LEFT JOIN c_goods gc ON gc.f_id = p.f_goods
             LEFT JOIN c_units u ON u.f_id = gc.f_unit
             WHERE p.f_goods = ?
             ORDER BY gr.f_name, gb.f_name",
            "i",
            [$goodsId]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($asPackaging as $row) {
            $row["f_source"] = "Packaging";
            $usedInRecipes[] = $row;
        }

        return $usedInRecipes;
    }

    private function replaceComplectationComponent(int $baseId, int $oldId, int $newId): bool
    {
        $old = $this->stmtall(
            "select f_id, f_qty from c_goods_complectation where f_base=? and f_goods=?",
            "ii",
            [$baseId, $oldId]
        )->fetch_assoc();
        if (empty($old)) {
            return false;
        }
        $existing = $this->stmtall(
            "select f_id, f_qty from c_goods_complectation where f_base=? and f_goods=?",
            "ii",
            [$baseId, $newId]
        )->fetch_assoc();
        if (!empty($existing)) {
            $newQty = (float)$existing["f_qty"] + (float)$old["f_qty"];
            $this->stmtall(
                "update c_goods_complectation set f_qty=? where f_id=?",
                "di",
                [$newQty, (int)$existing["f_id"]]
            );
            $this->stmtall(
                "delete from c_goods_complectation where f_id=?",
                "i",
                [(int)$old["f_id"]]
            );
        } else {
            $this->stmtall(
                "update c_goods_complectation set f_goods=? where f_id=?",
                "ii",
                [$newId, (int)$old["f_id"]]
            );
        }
        return true;
    }

    /** @return string empty on success, error message otherwise */
    private function replacePackagingComponent(int $baseId, int $oldId, int $newId): string
    {
        $old = $this->stmtall(
            "select f_id, f_qty from c_goods_packaging where f_base=? and f_goods=?",
            "ii",
            [$baseId, $oldId]
        )->fetch_assoc();
        if (empty($old)) {
            return tr("Component not found in recipe") . " #" . $baseId;
        }
        $existing = $this->stmtall(
            "select f_id, f_base, f_qty from c_goods_packaging where f_goods=?",
            "i",
            [$newId]
        )->fetch_assoc();
        if (!empty($existing)) {
            if ((int)$existing["f_base"] === $baseId) {
                $newQty = (float)$existing["f_qty"] + (float)$old["f_qty"];
                $this->stmtall(
                    "update c_goods_packaging set f_qty=? where f_id=?",
                    "di",
                    [$newQty, (int)$existing["f_id"]]
                );
                $this->stmtall(
                    "delete from c_goods_packaging where f_id=?",
                    "i",
                    [(int)$old["f_id"]]
                );
                return "";
            }
            return tr("This packaging is already assigned to another goods");
        }
        $this->stmtall(
            "update c_goods_packaging set f_goods=? where f_id=?",
            "ii",
            [$newId, (int)$old["f_id"]]
        );
        return "";
    }

    public function save()
    {
        $this->db->begin_transaction();
        if (empty($this->params->goods->f_id)) {
            $isnew = true;
        } else {
            $checknew = $this->stmtall("select f_id from c_goods where f_id=?", "i", [$this->params->goods->f_id])->fetch_assoc();
            $isnew = empty($checknew);
        }

        $duplicateScancode = $this->stmtall(
            "select f_id from c_goods where f_scancode=? and f_id<>?",
            "si",
            [$this->params->goods->f_scancode, $this->params->goods->f_id]
        )->fetch_row();
        if (!empty($duplicateScancode)) {
            exitError(tr("Duplicate barcode"));
        }

        $v = get_object_vars($this->params->goods);
        if (isset($v["f_data"])) {
            if (is_object($v["f_data"])) {
                $incoming = json_decode(json_encode($v["f_data"]), true);
            } elseif (is_array($v["f_data"])) {
                $incoming = $v["f_data"];
            } else {
                $incoming = json_decode((string) $v["f_data"], true);
            }
            if (!is_array($incoming)) {
                $incoming = [];
            }

            if (!$isnew && !empty($this->params->goods->f_id)) {
                $existingRow = $this->stmtall(
                    "select f_data from c_goods where f_id=?",
                    "i",
                    [$this->params->goods->f_id]
                )->fetch_assoc();
                $existing = [];
                if (!empty($existingRow["f_data"])) {
                    $existing = json_decode($existingRow["f_data"], true);
                    if (!is_array($existing)) {
                        $existing = [];
                    }
                }
                $incoming = array_merge($existing, $incoming);
            }

            $v["f_data"] = json_encode($incoming, JSON_UNESCAPED_UNICODE);
        }
        $this->params->goods->f_id = $this->sinsertupdate("c_goods", $v, $this->params->goods->f_id, $isnew);
        if ($isnew) {
            if ($this->params->samestore) {
                $this->stmtall("update c_goods set f_storeid=? where f_id=?", "ii", [$this->params->goods->f_id, $this->params->goods->f_id]);
            }
        }

        $v["f_id"] = $this->params->goods->f_id;
        $this->sinsertupdate("c_goods_option", $v, $this->params->goods->f_id, $isnew);

        // Image row is independent from c_goods: existing goods may have no c_goods_images row yet.
        $imageRow = $this->stmtall(
            "select f_id from c_goods_images where f_id=?",
            "i",
            [$this->params->goods->f_id]
        )->fetch_assoc();
        $isnewImage = empty($imageRow);

        $imagePayload = is_string($this->params->image ?? null) ? $this->params->image : "";
        $imageSize = $imagePayload === "" ? 0 : strlen($imagePayload);
        $vImg = [
            "f_id" => $this->params->goods->f_id,
            "f_image" => $imagePayload,
            "f_size" => $imageSize,
        ];
        if ($imageSize == 0) {
            $vImg["f_bigimagesize"] = 0;
            $vImg["f_bigimage"] = null;
        }
        $bigImagePayload = is_string($this->params->bigimage ?? null) ? $this->params->bigimage : "";
        if ($bigImagePayload !== "") {
            $vImg["f_bigimage"] = $bigImagePayload;
            $vImg["f_bigimagesize"] = strlen($bigImagePayload);
        }
        $this->sinsertupdate("c_goods_images", $vImg, $this->params->goods->f_id, $isnewImage);

        $this->stmtall("delete from c_goods_complectation where f_base=?", "i", [$this->params->goods->f_id]);
        foreach ($this->params->c_goods_complectation as $c) {
            $v = get_object_vars($c);
            $v["f_base"] = $this->params->goods->f_id;
            $this->sinsert("c_goods_complectation", $v);
        }

        $this->stmtall("delete from c_goods_prices where f_goods=?", "i", [$this->params->goods->f_id]);
        foreach ($this->params->c_goods_prices as $c) {
            $v = get_object_vars($c);
            $v["f_goods"] = $this->params->goods->f_id;
            $this->sinsert("c_goods_prices", $v);
        }

        if ($this->params->scangenerated) {
            $this->stmtall("update c_goods_scancode_counter set f_counter=? where f_counter<?", "ii", [$this->params->scancounter, $this->params->scancounter]);
        }

        $this->stmtall("delete from as_convert where f_table=? and f_tableid=?", "si", [$this->params->astable, $this->params->astableid]);
        foreach ($this->params->asconver as $c) {
            $v = get_object_vars($c);
            $v["f_tableid"] = $this->params->goods->f_id;
            $this->sinsert("as_convert", $v);
        }

        $this->stmtall("delete from c_goods_multiscancode where f_goods=?", "i", [$this->params->goods->f_id]);
        foreach ($this->params->f_barcodes as $b) {
            $this->stmtall("delete from c_goods_multiscancode where f_id=?", "s", [$b]);
            $v["f_id"] = $b;
            $v["f_goods"] = $this->params->goods->f_id;
            $this->sinsert("c_goods_multiscancode", $v);
        }

        $this->stmtall("delete from c_menu where f_dish=?", "i", [$this->params->goods->f_id]);
        foreach ($this->params->menu as $m) {

            $m->f_dish = $this->params->goods->f_id;
            $this->sinsert("c_menu", $m);
        }

        require_once __DIR__ . "/../v2/worker/locale.php";
        $translations = [];
        if (!empty($this->params->translations)) {
            if (is_array($this->params->translations)) {
                $translations = $this->params->translations;
            } elseif (is_object($this->params->translations)) {
                foreach ((array)$this->params->translations as $lang => $row) {
                    if (is_object($row)) {
                        $row = (array)$row;
                    }
                    if (!is_array($row)) {
                        continue;
                    }
                    $row["f_lang"] = is_string($lang) ? $lang : ($row["f_lang"] ?? "");
                    $translations[] = $row;
                }
            }
        }
        // Also accept list form: [{f_lang,f_name,f_description}, ...]
        save_entity_translations(null, "c_goods_tr", "f_goods_id", (int)$this->params->goods->f_id, $translations, true);
        sync_ararix_menu_tr_from_goods(null, (int)$this->params->goods->f_id, $translations);

        $goodsId = (int)$this->params->goods->f_id;
        $this->stmtall("DELETE FROM c_goods_packaging WHERE f_base=?", "i", [$goodsId]);
        $variants = [];
        if (!empty($this->params->packaging_variants)) {
            if (is_array($this->params->packaging_variants)) {
                $variants = $this->params->packaging_variants;
            } elseif (is_object($this->params->packaging_variants)) {
                $variants = (array)$this->params->packaging_variants;
            }
        }
        foreach ($variants as $c) {
            $row = is_object($c) ? get_object_vars($c) : (array)$c;
            $packGoods = (int)($row["f_goods"] ?? 0);
            $packQty = (float)($row["f_qty"] ?? 0);
            if ($packGoods <= 0 || $packGoods === $goodsId || $packQty <= 0) {
                continue;
            }
            // One packaging card maps to a single base.
            $this->stmtall("DELETE FROM c_goods_packaging WHERE f_goods=?", "i", [$packGoods]);
            $packRow = [
                "f_goods" => $packGoods,
                "f_base" => $goodsId,
                "f_qty" => $packQty,
            ];
            $this->sinsert("c_goods_packaging", $packRow);
        }

        $this->result["f_id"] = $this->params->goods->f_id;
        $this->result["isnew"] = $isnew;
        $this->result["translations"] = load_entity_translations(null, "c_goods_tr", "f_goods_id", (int)$this->params->goods->f_id);
        $this->db->commit();

        // require (not require_once): require_once returns true on 2nd include, not the worker object.
        $notify = require __DIR__ . "/../v2/worker/ws-notify.php";
        if (is_object($notify) && method_exists($notify, "notify")) {
            $notify->notify("goods", (int)$this->params->goods->f_id, (bool)$isnew);
        }
        $this->echoResult();
    }
}
