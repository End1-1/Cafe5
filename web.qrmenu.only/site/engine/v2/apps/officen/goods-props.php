<?php
# © 2026 , Kudryashov Vasili

require_once __DIR__ . "/index.php";

class GoodsProps extends Auth
{
    private const GOODS_FIELDS = ["f_group", "f_unit", "f_supplier"];
    private const PRICE_FIELDS = ["f_price1", "f_price2", "f_price1disc", "f_price2disc"];
    private const PRICE_CURRENCY = 1;

    public function Assign($params)
    {
        $ids = $this->goodsIds($params->goods ?? []);
        if (!$ids) {
            dieWithCode("No goods selected");
        }
        $changes = $this->changes($params->fields ?? null);
        if (!$changes) {
            dieWithCode("No properties selected");
        }

        $in = implode(",", $ids);
        $rows = $this->select(
            "SELECT g.f_id, g.f_group, g.f_unit, g.f_supplier,
                    p.f_price1, p.f_price2, p.f_price1disc, p.f_price2disc,
                    IF(p.f_goods IS NULL, 0, 1) AS has_price
             FROM c_goods g
             LEFT JOIN c_goods_prices p ON p.f_goods = g.f_id AND p.f_currency = " . self::PRICE_CURRENCY . "
             WHERE g.f_id IN ($in)"
        )->fetch_all(MYSQLI_ASSOC);
        if (!$rows) {
            dieWithCode("Goods not found");
        }

        $items = [];
        $this->beginTransaction();
        try {
            foreach ($rows as $row) {
                $goodsId = (int)$row["f_id"];
                $old = [];
                $new = [];
                $this->applyGoodsFields($goodsId, $row, $changes, $old, $new);
                $this->applyPriceFields($goodsId, $row, $changes, $old, $new);
                $items[] = [
                    "goods" => $goodsId,
                    "old" => $old,
                    "new" => $new,
                ];
            }
            $this->insert("c_goods_prop_log", [
                "f_user" => (int)$this->userid,
                "f_data" => json_encode([
                    "fields" => array_keys($changes),
                    "items" => $items,
                ], JSON_UNESCAPED_UNICODE),
            ]);
            $this->commit();
        } catch (Throwable $e) {
            $this->rollback();
            dieWithCode($e->getMessage());
        }

        $this->result["updated"] = count($items);
        $this->echoResult();
    }

    public function Log($params)
    {
        $rows = $this->select(
            "SELECT l.f_id,
                    DATE_FORMAT(l.f_date, '%d/%m/%Y %H:%i') AS f_date,
                    TRIM(CONCAT(COALESCE(u.f_last, ''), ' ', COALESCE(u.f_first, ''))) AS f_user_name,
                    l.f_rolled,
                    l.f_data
             FROM c_goods_prop_log l
             LEFT JOIN s_user u ON u.f_id = l.f_user
             ORDER BY l.f_id DESC
             LIMIT 50"
        )->fetch_all(MYSQLI_ASSOC);

        $out = [];
        foreach ($rows as $row) {
            $data = json_decode((string)($row["f_data"] ?? ""), true);
            if (!is_array($data)) {
                $data = [];
            }
            $out[] = [
                "f_id" => (int)$row["f_id"],
                "f_date" => (string)$row["f_date"],
                "f_user_name" => trim((string)$row["f_user_name"]),
                "f_count" => count($data["items"] ?? []),
                "f_fields" => array_values($data["fields"] ?? []),
                "f_rolled" => (int)$row["f_rolled"],
            ];
        }
        $this->result["rows"] = $out;
        $this->echoResult();
    }

    public function Rollback($params)
    {
        $id = (int)($params->id ?? 0);
        if ($id <= 0) {
            dieWithCode("Assignment not found");
        }
        $row = $this->select(
            "SELECT f_id, f_rolled, f_data FROM c_goods_prop_log WHERE f_id=?",
            "i",
            [$id]
        )->fetch_assoc();
        if (!$row) {
            dieWithCode("Assignment not found");
        }
        if ((int)$row["f_rolled"] === 1) {
            dieWithCode("Assignment is already rolled back");
        }
        $data = json_decode((string)$row["f_data"], true);
        $items = is_array($data["items"] ?? null) ? $data["items"] : [];

        $this->beginTransaction();
        try {
            foreach ($items as $item) {
                $this->restoreItem($item);
            }
            $this->select(
                "UPDATE c_goods_prop_log
                 SET f_rolled=1, f_rolled_date=NOW(), f_rolled_user=?
                 WHERE f_id=? AND f_rolled=0",
                "ii",
                [(int)$this->userid, $id],
                true
            );
            $this->commit();
        } catch (Throwable $e) {
            $this->rollback();
            dieWithCode($e->getMessage());
        }

        $this->result["rolled"] = $id;
        $this->echoResult();
    }

    private function goodsIds($raw): array
    {
        $ids = [];
        foreach ((array)$raw as $id) {
            $id = (int)$id;
            if ($id > 0) {
                $ids[$id] = $id;
            }
        }
        return array_values($ids);
    }

    private function changes($raw): array
    {
        if (!is_object($raw) && !is_array($raw)) {
            return [];
        }
        $raw = (array)$raw;
        $changes = [];
        foreach (self::GOODS_FIELDS as $field) {
            if (!array_key_exists($field, $raw)) {
                continue;
            }
            $value = (int)$raw[$field];
            if ($value <= 0) {
                dieWithCode("Invalid value for $field");
            }
            $changes[$field] = $value;
        }
        foreach (self::PRICE_FIELDS as $field) {
            if (!array_key_exists($field, $raw)) {
                continue;
            }
            $value = (float)$raw[$field];
            if ($value < 0) {
                dieWithCode("Invalid value for $field");
            }
            $changes[$field] = $value;
        }
        return $changes;
    }

    private function applyGoodsFields(int $goodsId, array $row, array $changes, array &$old, array &$new): void
    {
        $set = [];
        $types = "";
        $values = [];
        foreach (self::GOODS_FIELDS as $field) {
            if (!array_key_exists($field, $changes)) {
                continue;
            }
            $old[$field] = (int)$row[$field];
            $new[$field] = (int)$changes[$field];
            $set[] = "$field=?";
            $types .= "i";
            $values[] = (int)$changes[$field];
        }
        if (!$set) {
            return;
        }
        $types .= "i";
        $values[] = $goodsId;
        $this->select(
            "UPDATE c_goods SET " . implode(", ", $set) . " WHERE f_id=?",
            $types,
            $values,
            true
        );
    }

    private function applyPriceFields(int $goodsId, array $row, array $changes, array &$old, array &$new): void
    {
        $touched = [];
        foreach (self::PRICE_FIELDS as $field) {
            if (array_key_exists($field, $changes)) {
                $touched[] = $field;
            }
        }
        if (!$touched) {
            return;
        }

        $hasPrice = (int)$row["has_price"] === 1;
        $old["has_price"] = $hasPrice ? 1 : 0;
        $new["has_price"] = 1;
        foreach ($touched as $field) {
            $old[$field] = $hasPrice ? (float)$row[$field] : null;
            $new[$field] = (float)$changes[$field];
        }

        if ($hasPrice) {
            $set = [];
            $types = "";
            $values = [];
            foreach ($touched as $field) {
                $set[] = "$field=?";
                $types .= "d";
                $values[] = (float)$changes[$field];
            }
            $types .= "ii";
            $values[] = $goodsId;
            $values[] = self::PRICE_CURRENCY;
            $this->select(
                "UPDATE c_goods_prices SET " . implode(", ", $set) . " WHERE f_goods=? AND f_currency=?",
                $types,
                $values,
                true
            );
            return;
        }

        $prices = [
            "f_price1" => 0,
            "f_price2" => 0,
            "f_price1disc" => 0,
            "f_price2disc" => 0,
        ];
        foreach ($touched as $field) {
            $prices[$field] = (float)$changes[$field];
        }
        $this->select(
            "INSERT INTO c_goods_prices (f_goods, f_currency, f_price1, f_price2, f_price1disc, f_price2disc)
             VALUES (?,?,?,?,?,?)",
            "iidddd",
            [
                $goodsId,
                self::PRICE_CURRENCY,
                $prices["f_price1"],
                $prices["f_price2"],
                $prices["f_price1disc"],
                $prices["f_price2disc"],
            ],
            true
        );
    }

    private function restoreItem($item): void
    {
        if (!is_array($item)) {
            return;
        }
        $goodsId = (int)($item["goods"] ?? 0);
        $old = $item["old"] ?? null;
        if ($goodsId <= 0 || !is_array($old)) {
            return;
        }
        $exists = $this->select("SELECT f_id FROM c_goods WHERE f_id=?", "i", [$goodsId])->fetch_assoc();
        if (!$exists) {
            return;
        }

        $set = [];
        $types = "";
        $values = [];
        foreach (self::GOODS_FIELDS as $field) {
            if (!array_key_exists($field, $old)) {
                continue;
            }
            $set[] = "$field=?";
            $types .= "i";
            $values[] = (int)$old[$field];
        }
        if ($set) {
            $types .= "i";
            $values[] = $goodsId;
            $this->select(
                "UPDATE c_goods SET " . implode(", ", $set) . " WHERE f_id=?",
                $types,
                $values,
                true
            );
        }

        if (!array_key_exists("has_price", $old)) {
            return;
        }
        if ((int)$old["has_price"] === 0) {
            $this->select(
                "DELETE FROM c_goods_prices WHERE f_goods=? AND f_currency=?",
                "ii",
                [$goodsId, self::PRICE_CURRENCY],
                true
            );
            return;
        }
        $set = [];
        $types = "";
        $values = [];
        foreach (self::PRICE_FIELDS as $field) {
            if (!array_key_exists($field, $old) || $old[$field] === null) {
                continue;
            }
            $set[] = "$field=?";
            $types .= "d";
            $values[] = (float)$old[$field];
        }
        if (!$set) {
            return;
        }
        $types .= "ii";
        $values[] = $goodsId;
        $values[] = self::PRICE_CURRENCY;
        $this->select(
            "UPDATE c_goods_prices SET " . implode(", ", $set) . " WHERE f_goods=? AND f_currency=?",
            $types,
            $values,
            true
        );
    }
}
