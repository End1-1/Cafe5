<?php
# © 2026 , Kudryashov Vasili
# Minimal goods create for store input: name, group, unit; type always goods (1).

require_once __DIR__ . "/index.php";

class GoodsCreate extends Auth
{
    public function create($params)
    {
        $name = trim(preg_replace('/\s+/u', ' ', (string)($params->f_name ?? "")));
        $groupId = (int)($params->f_group ?? 0);
        $unitId = (int)($params->f_unit ?? 0);
        $supplier = (int)($params->f_supplier ?? 0);

        if ($name === "") {
            dieWithCode(Translator::t("Name is required"));
        }
        if ($groupId <= 0) {
            dieWithCode(Translator::t("Group is required"));
        }
        if ($unitId <= 0) {
            dieWithCode(Translator::t("Unit is required"));
        }

        $group = $this->select("SELECT f_id FROM c_groups WHERE f_id=?", "i", [$groupId])->fetch_assoc();
        if (!$group) {
            dieWithCode(Translator::t("Group not found"));
        }
        $unit = $this->select("SELECT f_id, f_name FROM c_units WHERE f_id=?", "i", [$unitId])->fetch_assoc();
        if (!$unit) {
            dieWithCode(Translator::t("Unit not found"));
        }

        $goodsData = [
            "f_name" => $name,
            "f_type" => 1,
            "f_group" => $groupId,
            "f_unit" => $unitId,
            "f_iscomplect" => 0,
            "f_base_currency" => 1,
            "f_enabled" => 1,
            "f_service" => 0,
            "f_lastinputprice" => 0,
            "f_storeid" => 0,
        ];
        if ($supplier > 0) {
            $goodsData["f_supplier"] = $supplier;
        }

        $goodsId = (int)$this->insert("c_goods", $goodsData);
        $this->update("c_goods", ["f_storeid" => $goodsId], $goodsId);

        $currencies = $this->select("SELECT f_id FROM e_currency ORDER BY f_id", "", [])->fetch_all(MYSQLI_ASSOC);
        if (empty($currencies)) {
            $currencies = [["f_id" => 1]];
        }
        foreach ($currencies as $currency) {
            $this->insert("c_goods_prices", [
                "f_goods" => $goodsId,
                "f_currency" => (int)$currency["f_id"],
                "f_price1" => 0.0,
                "f_price2" => 0.0,
                "f_price1disc" => 0.0,
                "f_price2disc" => 0.0,
            ]);
        }

        $notify = require __DIR__ . "/../../worker/ws-notify.php";
        if (is_object($notify) && method_exists($notify, "notify")) {
            $notify->notify("goods", $goodsId, true);
        }

        $groupName = $this->select("SELECT f_name FROM c_groups WHERE f_id=?", "i", [$groupId])->fetch_assoc();

        $this->result["goods"] = [
            "id" => $goodsId,
            "name" => $name,
            "barcode" => "",
            "group_id" => $groupId,
            "group_name" => (string)($groupName["f_name"] ?? ""),
            "unit_id" => $unitId,
            "unit_name" => (string)($unit["f_name"] ?? ""),
            "last_price" => 0.0,
            "qty" => 0.0,
        ];
        $this->echoResult();
    }
}
