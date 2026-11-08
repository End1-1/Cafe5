<?php
# © 2025 , Kudryashov Vasili
# Created: 2025-06-25 13:12:11
# Last Modified: 2026-10-31 16:54:00

require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../waiter/order.php";
require_once __DIR__ . "/../worker/dict-payment.php";
require_once __DIR__ . "/../worker/cash-ops-helper.php";
require_once __DIR__ . "/../../worker/uuid.php";

/**
 * FrontDesk sale document (retail / wholesale).
 * Writes o_header/o_goods, cash_operations, cash_debts and store output like a closed Waiter order;
 * the cash operations are bound to the open shift of the chosen cashbox, or to no shift (session 0).
 */
class SaleDoc extends Order
{
    private const SOURCE_SALE_DOC = 2;
    private const SALE_RETAIL = 1;
    private const SALE_WHOLESALE = 2;
    private const SALE_RETURN = 4;

    private const LEGACY_PAYMENT_COLUMNS = [
        PAYMENT_TYPE_CASH => "f_amountcash",
        PAYMENT_TYPE_CARD => "f_amountcard",
        PAYMENT_TYPE_BANK => "f_amountbank",
        PAYMENT_TYPE_IDRAM => "f_amountidram",
        PAYMENT_TELCELL => "f_amounttelcell",
        PAYMENT_DEBT => "f_amountdebt",
        PAYMENT_PREPAID => "f_amountprepaid",
    ];

    /** @return int[] payment types offered in the document */
    private function docPaymentTypes(): array
    {
        return [
            PAYMENT_TYPE_CASH,
            PAYMENT_TYPE_CARD,
            PAYMENT_TYPE_BANK,
            PAYMENT_TYPE_IDRAM,
            PAYMENT_TELCELL,
            PAYMENT_DEBT,
            PAYMENT_PREPAID,
        ];
    }

    public function Init($params)
    {
        unset($params);
        $this->result["halls"] = $this->select("SELECT f_id, f_name FROM h_halls ORDER BY f_name")->fetch_all(MYSQLI_ASSOC);
        $this->result["cashboxes"] = $this->select(
            "SELECT f_id, f_name, f_currency_id FROM cash_box ORDER BY f_name"
        )->fetch_all(MYSQLI_ASSOC);
        $this->result["stores"] = $this->select("SELECT f_id, f_name FROM c_storages ORDER BY f_name")->fetch_all(MYSQLI_ASSOC);
        $this->result["currencies"] = $this->select("SELECT f_id, f_name FROM e_currency ORDER BY f_id")->fetch_all(MYSQLI_ASSOC);
        $payments = [];
        foreach ($this->docPaymentTypes() as $pt) {
            $payments[] = ["f_id" => $pt, "f_name" => payment_type_name($this, $pt)];
        }
        $this->result["payment_types"] = $payments;
        $this->result["company"] = $this->mainCompany();
        $this->echoResult();
    }

    public function Partner($params)
    {
        $this->result["partner"] = $this->partnerInfo((int)($params->id ?? 0));
        $this->echoResult();
    }

    private function partnerInfo(int $partnerId): array
    {
        if ($partnerId <= 0) {
            return [];
        }
        $p = $this->select(
            "SELECT f_id, f_taxcode, f_taxname, f_name, f_contact, f_phone, f_email, f_address, f_legal_address,
                    COALESCE(f_permanent_discount, 0) AS f_permanent_discount,
                    COALESCE(f_price_politic, 1) AS f_price_politic
             FROM c_partners WHERE f_id=?",
            "i",
            [$partnerId]
        )->fetch_assoc();
        if (!$p) {
            dieWithCode(Translator::t("Partner not found"));
        }
        $debt = $this->select(
            "SELECT COALESCE(SUM(COALESCE(f_debit,0) - COALESCE(f_credit,0)), 0) AS f_debt FROM cash_debts WHERE f_partner=?",
            "i",
            [$partnerId]
        )->fetch_assoc();
        $p["f_id"] = (int)$p["f_id"];
        $p["f_permanent_discount"] = (float)$p["f_permanent_discount"];
        $p["f_price_politic"] = (int)$p["f_price_politic"];
        $p["f_debt"] = round((float)($debt["f_debt"] ?? 0), 2);
        return $p;
    }

    /**
     * Firm details of the settings profile named Main.
     * On production sys_json_config.f_id often does not match s_settings_names.f_id,
     * so the same name is also looked up directly in sys_json_config.
     */
    private function mainCompany(): array
    {
        $cfg = $this->configOfSql(
            "SELECT j.f_config
             FROM s_settings_names n
             LEFT JOIN sys_json_config j ON j.f_id = n.f_id
             WHERE LOWER(TRIM(n.f_name)) = 'main'
             LIMIT 1"
        );
        if ($this->configText($cfg, "companyname") === "" && $this->configText($cfg, "companytin") === "") {
            $byName = $this->configOfSql(
                "SELECT f_config FROM sys_json_config
                 WHERE LOWER(TRIM(f_name)) = 'main'
                 ORDER BY (f_config IS NOT NULL AND TRIM(f_config) NOT IN ('', '{}')) DESC, f_id
                 LIMIT 1"
            );
            if ($byName) {
                $cfg = $byName;
            }
        }
        $out = [];
        foreach (["companydata", "companyname", "companytin", "companyaddress", "companybank", "companybankaccount"] as $key) {
            $out[$key] = $this->configText($cfg, $key);
        }
        return $out;
    }

    private function configOfSql(string $sql): array
    {
        $row = $this->select($sql)->fetch_assoc();
        $raw = $row["f_config"] ?? null;
        if (!is_string($raw) || trim($raw) === "") {
            return [];
        }
        $cfg = json_decode($raw, true);
        if (is_string($cfg)) {
            $cfg = json_decode($cfg, true);
        }
        return is_array($cfg) ? $cfg : [];
    }

    private function configText(array $cfg, string $key): string
    {
        return trim((string)($cfg[$key] ?? ""));
    }

    /**
     * Goods line for the document: by id or barcode, with price for the sale type,
     * partner special price and stock on the given store.
     */
    public function GoodsInfo($params)
    {
        $goodsId = (int)($params->id ?? 0);
        $barcode = trim((string)($params->barcode ?? ""));
        if ($goodsId <= 0 && $barcode !== "") {
            $row = $this->select(
                "SELECT f_id FROM c_goods WHERE f_scancode=? LIMIT 1",
                "s",
                [$barcode]
            )->fetch_assoc();
            if (!$row) {
                $row = $this->select(
                    "SELECT f_goods AS f_id FROM c_goods_multiscancode WHERE f_id=? LIMIT 1",
                    "s",
                    [$barcode]
                )->fetch_assoc();
            }
            $goodsId = (int)($row["f_id"] ?? 0);
        }
        if ($goodsId <= 0) {
            dieWithCode(Translator::t("Goods not found") . ($barcode !== "" ? ": " . $barcode : ""));
        }

        $saleType = (int)($params->sale_type ?? self::SALE_RETAIL);
        $currencyId = (int)($params->currency_id ?? 1);
        $partnerId = (int)($params->partner ?? 0);
        $storeId = (int)($params->store ?? 0);

        $g = $this->select(
            "SELECT g.f_id, g.f_name, g.f_scancode, COALESCE(u.f_name, '') AS f_unit_name,
                    IF(LENGTH(COALESCE(g.f_adg, '')) > 0, g.f_adg, COALESCE(gr.f_adgcode, '')) AS f_adgt,
                    COALESCE(gr.f_taxdept, 0) AS f_taxdept,
                    COALESCE(g.f_service, 0) AS f_service,
                    COALESCE(g.f_wholenumber, 0) AS f_wholenumber,
                    COALESCE(g.f_nospecial_price, 0) AS f_nospecial_price,
                    COALESCE(g.f_saleprice, 0) AS f_saleprice,
                    COALESCE(g.f_saleprice2, 0) AS f_saleprice2,
                    gp.f_price1, gp.f_price1disc, gp.f_price2, gp.f_price2disc
             FROM c_goods g
             LEFT JOIN c_units u ON u.f_id = g.f_unit
             LEFT JOIN c_groups gr ON gr.f_id = g.f_group
             LEFT JOIN c_goods_prices gp ON gp.f_goods = g.f_id AND gp.f_currency = ?
             WHERE g.f_id = ?",
            "ii",
            [$currencyId, $goodsId]
        )->fetch_assoc();
        if (!$g) {
            dieWithCode(Translator::t("Goods not found") . ": #" . $goodsId);
        }

        if ($saleType === self::SALE_WHOLESALE) {
            $price = (float)($g["f_price2disc"] ?? 0) > 0 ? (float)$g["f_price2disc"] : (float)($g["f_price2"] ?? 0);
            if ($price <= 0) {
                $price = (float)$g["f_saleprice2"];
            }
        } else {
            $price = (float)($g["f_price1disc"] ?? 0) > 0 ? (float)$g["f_price1disc"] : (float)($g["f_price1"] ?? 0);
            if ($price <= 0) {
                $price = (float)$g["f_saleprice"];
            }
        }

        $special = false;
        if ($partnerId > 0 && (int)$g["f_nospecial_price"] === 0) {
            $sp = $this->select(
                "SELECT f_price FROM c_goods_special_prices WHERE f_partner=? AND f_goods=? LIMIT 1",
                "ii",
                [$partnerId, $goodsId]
            )->fetch_assoc();
            if ($sp && (float)$sp["f_price"] > 0) {
                $price = (float)$sp["f_price"];
                $special = true;
            }
        }

        $stock = 0.0;
        if ($storeId > 0) {
            $st = $this->select(
                "SELECT COALESCE(SUM(ss.f_qty_left), 0) AS f_qty
                 FROM store_stock ss
                 INNER JOIN c_goods g ON g.f_storeid = ss.f_item_id
                 WHERE ss.f_store_id = ? AND g.f_id = ?",
                "ii",
                [$storeId, $goodsId]
            )->fetch_assoc();
            $stock = (float)($st["f_qty"] ?? 0);
        }

        $this->result["goods"] = [
            "f_id" => (int)$g["f_id"],
            "f_name" => $g["f_name"],
            "f_scancode" => $g["f_scancode"] ?? "",
            "f_unit_name" => $g["f_unit_name"],
            "f_adgt" => $g["f_adgt"],
            "f_taxdept" => (int)$g["f_taxdept"],
            "f_service" => (int)$g["f_service"],
            "f_wholenumber" => (int)$g["f_wholenumber"],
            "f_price" => round($price, 2),
            "f_special_price" => $special,
            "f_stock" => $stock,
        ];
        $this->echoResult();
    }

    public function Get($params)
    {
        $id = trim((string)($params->id ?? ""));
        if ($id === "") {
            dieWithCode(Translator::t("Missing id"));
        }
        $h = $this->select(
            "SELECT oh.*, h.f_name AS f_hall_name,
                    CONCAT_WS(' ', us.f_last, us.f_first) AS f_staff_name,
                    CONCAT_WS(' ', uc.f_last, uc.f_first) AS f_cashier_name,
                    cur.f_name AS f_currency_name
             FROM o_header oh
             LEFT JOIN h_halls h ON h.f_id = oh.f_hall
             LEFT JOIN s_user us ON us.f_id = oh.f_staff
             LEFT JOIN s_user uc ON uc.f_id = oh.f_cashier
             LEFT JOIN e_currency cur ON cur.f_id = oh.f_currency
             WHERE oh.f_id = ?",
            "s",
            [$id]
        )->fetch_assoc();
        if (!$h) {
            dieWithCode(Translator::t("Document is not exists"));
        }
        $odata = json_decode($h["f_data"] ?? "{}", true) ?: [];
        $payment = require __DIR__ . "/../worker/dict-payment.php";

        $payments = [];
        $fromData = false;
        foreach ($this->docPaymentTypes() as $pt) {
            $field = $payment["fields"][$pt];
            if (array_key_exists($field, $odata)) {
                $fromData = true;
            }
        }
        foreach ($this->docPaymentTypes() as $pt) {
            $amount = $fromData
                ? (float)($odata[$payment["fields"][$pt]] ?? 0)
                : (float)($h[self::LEGACY_PAYMENT_COLUMNS[$pt]] ?? 0);
            $payments[] = ["f_id" => $pt, "f_amount" => round($amount, 2)];
        }

        $goods = $this->select(
            "SELECT og.f_id, og.f_goods, og.f_qty, og.f_price, COALESCE(og.f_discountfactor, 0) AS f_discountfactor,
                    og.f_total, og.f_store, COALESCE(og.f_returnedqty, 0) AS f_returnedqty, og.f_returnfrom,
                    g.f_name, g.f_scancode, COALESCE(u.f_name, '') AS f_unit_name,
                    COALESCE(s.f_name, '') AS f_store_name,
                    IF(LENGTH(COALESCE(g.f_adg, '')) > 0, g.f_adg, COALESCE(gr.f_adgcode, '')) AS f_adgt,
                    COALESCE(gr.f_taxdept, 0) AS f_taxdept,
                    COALESCE(g.f_service, 0) AS f_service,
                    COALESCE(g.f_wholenumber, 0) AS f_wholenumber
             FROM o_goods og
             LEFT JOIN c_goods g ON g.f_id = og.f_goods
             LEFT JOIN c_units u ON u.f_id = g.f_unit
             LEFT JOIN c_groups gr ON gr.f_id = g.f_group
             LEFT JOIN c_storages s ON s.f_id = og.f_store
             WHERE og.f_header = ? AND (og.f_state = 1 OR og.f_state IS NULL)
             ORDER BY og.f_row",
            "s",
            [$id]
        )->fetch_all(MYSQLI_ASSOC);

        $serialsByRow = [];
        foreach ($this->select("SELECT f_row, f_serial FROM o_goods_serial WHERE f_header=? ORDER BY f_id", "s", [$id])->fetch_all(MYSQLI_ASSOC) as $s) {
            $serialsByRow[$s["f_row"]][] = $s["f_serial"];
        }

        $returnedAny = false;
        foreach ($goods as $i => &$g) {
            $g["f_goods"] = (int)$g["f_goods"];
            $g["f_qty"] = (float)$g["f_qty"];
            $g["f_price"] = (float)$g["f_price"];
            $g["f_discount"] = round((float)$g["f_discountfactor"] * 100, 3);
            $g["f_total"] = (float)$g["f_total"];
            $g["f_store"] = (int)$g["f_store"];
            $g["f_returnedqty"] = (float)$g["f_returnedqty"];
            $g["f_qty_available"] = max(0.0, $g["f_qty"] - $g["f_returnedqty"]);
            $g["f_taxdept"] = (int)$g["f_taxdept"];
            $g["f_service"] = (int)$g["f_service"];
            $g["f_wholenumber"] = (int)$g["f_wholenumber"];
            $g["f_fiscal_row"] = $i;
            $g["f_serials"] = $serialsByRow[$g["f_id"]] ?? [];
            unset($g["f_discountfactor"]);
            if ($g["f_returnedqty"] > 0.0001) {
                $returnedAny = true;
            }
        }
        unset($g);

        $emarks = [];
        foreach ($this->select("SELECT f_qr FROM o_qr WHERE f_header=? ORDER BY f_id", "s", [$id])->fetch_all(MYSQLI_ASSOC) as $q) {
            $decoded = base64_decode((string)$q["f_qr"], true);
            $emarks[] = $decoded !== false ? $decoded : (string)$q["f_qr"];
        }

        $fiscal = $odata["f_fiscal"] ?? [];
        if (empty($fiscal) || (int)($fiscal["rseq"] ?? 0) <= 0) {
            $tax = $this->select(
                "SELECT f_out FROM o_tax_log WHERE f_order=? AND f_state=1 ORDER BY f_date DESC, f_time DESC LIMIT 1",
                "s",
                [$id]
            )->fetch_assoc();
            $fiscal = $tax ? (json_decode($tax["f_out"] ?? "{}", true) ?: []) : [];
            if (!empty($odata["f_fiscal_taxback_at"]) && empty($odata["f_fiscal"]["rseq"])) {
                $fiscal = [];
            }
        }

        $delivery = $odata["f_delivery"] ?? [];
        $deliveryManId = (int)($delivery["man"] ?? 0);
        if ($deliveryManId <= 0) {
            $opt = $this->select("SELECT f_deliveryman FROM o_header_options WHERE f_id=?", "s", [$id])->fetch_assoc();
            $deliveryManId = (int)($opt["f_deliveryman"] ?? 0);
        }
        $deliveryManName = "";
        if ($deliveryManId > 0) {
            $u = $this->select("SELECT CONCAT_WS(' ', f_last, f_first) AS f_name FROM s_user WHERE f_id=?", "i", [$deliveryManId])->fetch_assoc();
            $deliveryManName = $u["f_name"] ?? "";
        }

        $cashboxId = (int)($odata["f_cashbox_id"] ?? 0);
        $cashboxName = "";
        if ($cashboxId > 0) {
            $cb = $this->select("SELECT f_name FROM cash_box WHERE f_id=?", "i", [$cashboxId])->fetch_assoc();
            $cashboxName = $cb["f_name"] ?? "";
        }
        $storeId = (int)($odata["f_store"] ?? 0);
        $storeName = "";
        if ($storeId > 0) {
            $st = $this->select("SELECT f_name FROM c_storages WHERE f_id=?", "i", [$storeId])->fetch_assoc();
            $storeName = $st["f_name"] ?? "";
        }

        $isSaleDoc = !empty($odata["f_sale_doc"]);
        $hasFiscal = (int)($fiscal["rseq"] ?? 0) > 0;
        $state = (int)$h["f_state"];
        $saleType = (int)$h["f_saletype"];

        $this->result["header"] = [
            "f_id" => $h["f_id"],
            "f_number" => trim((string)($h["f_prefix"] ?? "") . (string)($h["f_hallid"] ?? "")),
            "f_state" => $state,
            "f_saletype" => $saleType,
            "f_date" => $h["f_datecash"],
            "f_time" => $h["f_timeclose"] ?? "",
            "f_hall" => (int)$h["f_hall"],
            "f_hall_name" => $h["f_hall_name"] ?? "",
            "f_cashbox_id" => $cashboxId,
            "f_cashbox_name" => $cashboxName,
            "f_cash_session_id" => (int)($h["f_cash_session_id"] ?? 0),
            "f_currency_id" => (int)($odata["f_currency_id"] ?? $h["f_currency"] ?? 1),
            "f_currency_name" => $h["f_currency_name"] ?? "",
            "f_staff" => (int)$h["f_staff"],
            "f_staff_name" => $h["f_staff_name"] ?? "",
            "f_cashier_name" => $h["f_cashier_name"] ?? "",
            "f_comment" => $h["f_comment"] ?? "",
            "f_amounttotal" => (float)$h["f_amounttotal"],
            "f_amountdiscount" => (float)($odata["f_discount_amount"] ?? $h["f_amountdiscount"] ?? 0),
            "f_store" => $storeId,
            "f_store_name" => $storeName,
            "f_return_from" => $odata["f_return_from"] ?? "",
            "f_delivery_date" => $delivery["date"] ?? "",
            "f_delivery_address" => $delivery["address"] ?? "",
            "f_delivery_man" => $deliveryManId,
            "f_delivery_man_name" => $deliveryManName,
            "f_sale_doc" => $isSaleDoc,
        ];
        $this->result["partner"] = $this->partnerInfo((int)($h["f_partner"] ?? 0));
        $this->result["payments"] = $payments;
        $this->result["goods"] = $goods;
        $this->result["emarks"] = $emarks;
        $this->result["fiscal"] = $hasFiscal ? $fiscal : new stdClass();
        $this->result["editable"] = $isSaleDoc && $state === ORDER_STATE_CLOSED && $saleType !== self::SALE_RETURN
            && !$hasFiscal && !$returnedAny;
        $this->result["returnable"] = $state === ORDER_STATE_CLOSED && $saleType !== self::SALE_RETURN;
        $this->echoResult();
    }

    public function Save($params)
    {
        $id = trim((string)($params->id ?? ""));
        $saleType = (int)($params->sale_type ?? self::SALE_RETAIL);
        if (!in_array($saleType, [self::SALE_RETAIL, self::SALE_WHOLESALE], true)) {
            $saleType = self::SALE_RETAIL;
        }
        $hallId = (int)($params->hall ?? 0);
        $cashboxId = (int)($params->cashbox_id ?? 0);
        $currencyId = (int)($params->currency_id ?? 1);
        $partnerId = (int)($params->partner ?? 0);
        $staffId = (int)($params->staff ?? 0);
        $defaultStore = (int)($params->store ?? 0);
        $comment = trim((string)($params->comment ?? ""));
        $date = (string)($params->date ?? "");
        $dt = DateTime::createFromFormat("Y-m-d", $date);
        if (!$dt || $dt->format("Y-m-d") !== $date) {
            dieWithCode(Translator::t("Date is not valid"));
        }
        if ($hallId <= 0) {
            dieWithCode(Translator::t("Hall is not valid"));
        }
        if ($saleType === self::SALE_WHOLESALE && $partnerId <= 0) {
            dieWithCode(Translator::t("Partner is required"));
        }
        if ($staffId <= 0) {
            $staffId = (int)$this->userid;
        }

        $items = $params->items ?? [];
        if (!is_array($items) || empty($items)) {
            dieWithCode(Translator::t("Empty document"));
        }

        $lines = [];
        $subTotal = 0.0;
        $discountTotal = 0.0;
        $grandTotal = 0.0;
        foreach (array_values($items) as $i => $it) {
            $it = (object)$it;
            $goodsId = (int)($it->goods ?? 0);
            $qty = (float)($it->qty ?? 0);
            $price = (float)($it->price ?? 0);
            $discount = max(0.0, min(100.0, (float)($it->discount ?? 0)));
            $store = (int)($it->store ?? 0);
            if ($store <= 0) {
                $store = $defaultStore;
            }
            $rowNo = $i + 1;
            $g = $this->select(
                "SELECT f_id, f_name, COALESCE(f_service, 0) AS f_service FROM c_goods WHERE f_id=?",
                "i",
                [$goodsId]
            )->fetch_assoc();
            if (!$g) {
                dieWithCode(Translator::t("Goods not found") . ": " . Translator::t("row") . " " . $rowNo);
            }
            if ($qty < 0.0001) {
                dieWithCode(Translator::t("Quantity not defined on row") . ": " . $rowNo);
            }
            if ($price < 0) {
                dieWithCode(Translator::t("Invalid price on row") . ": " . $rowNo);
            }
            $isService = (int)$g["f_service"] !== 0;
            if (!$isService && $store <= 0) {
                dieWithCode(Translator::t("Storage is not defined on row") . ": " . $rowNo);
            }
            $serials = [];
            foreach ((array)($it->serials ?? []) as $s) {
                $s = trim((string)$s);
                if ($s !== "") {
                    $serials[] = $s;
                }
            }
            if (!empty($serials) && abs(count($serials) - $qty) > 0.0001) {
                dieWithCode(Translator::t("Serial numbers count must equal quantity") . ": " . $g["f_name"]);
            }
            $gross = round($qty * $price, 2);
            $discountAmount = round($gross * $discount / 100, 2);
            $total = round($gross - $discountAmount, 2);
            $subTotal += $gross;
            $discountTotal += $discountAmount;
            $grandTotal += $total;
            $lines[] = [
                "goods" => $goodsId,
                "name" => $g["f_name"],
                "qty" => $qty,
                "price" => $price,
                "discount" => $discount,
                "discount_amount" => $discountAmount,
                "total" => $total,
                "store" => $store,
                "service" => $isService ? 1 : 0,
                "serials" => $serials,
            ];
        }
        $grandTotal = round($grandTotal, 2);

        $payment = require __DIR__ . "/../worker/dict-payment.php";
        $amounts = [];
        foreach ($this->docPaymentTypes() as $pt) {
            $amounts[$pt] = 0.0;
        }
        foreach ((array)($params->payments ?? []) as $p) {
            $p = (object)$p;
            $pt = (int)($p->id ?? 0);
            if (!array_key_exists($pt, $amounts)) {
                continue;
            }
            $amounts[$pt] = round(max(0.0, (float)($p->amount ?? 0)), 2);
        }
        $paid = round(array_sum($amounts), 2);
        if (abs($paid - $grandTotal) > 0.009) {
            dieWithCode(Translator::t("Incomplete payment") . ": " . $paid . " / " . $grandTotal);
        }
        $splits = [];
        $cashboxId = 0;
        $cashCount = 0;
        foreach ($amounts as $pt => $amt) {
            if ($amt < 0.00001) {
                continue;
            }
            $pt = (int)$pt;
            $box = ensure_cashbox_for_payment_type($this, $pt);
            if ($box <= 0) {
                continue;
            }
            if (payment_type_is_cash($this, $pt)) {
                $cashCount++;
                $cashboxId = $box;
            }
            $splits[] = [
                "payment_type_id" => $pt,
                "cashbox_id" => $box,
                "amount" => $amt,
            ];
        }
        if ($cashCount > 1) {
            dieWithCode(Translator::t("Only one cash payment method is allowed"));
        }
        if ($cashboxId <= 0 && $splits) {
            $cashboxId = (int)$splits[0]["cashbox_id"];
        }
        if ($cashboxId <= 0) {
            $cashboxId = cashbox_for_payment_type($this, PAYMENT_TYPE_CASH);
        }
        if ($cashboxId <= 0) {
            dieWithCode(Translator::t("Cashbox is not selected"));
        }
        $bankNeedsPartner = $amounts[PAYMENT_TYPE_BANK] > 0.00001 && payment_type_requires_partner($this, PAYMENT_TYPE_BANK);
        if (($amounts[PAYMENT_DEBT] > 0.00001 || $bankNeedsPartner) && $partnerId <= 0) {
            dieWithCode(Translator::t("A partner must be selected for deferred payments"));
        }

        $emarks = [];
        foreach ((array)($params->emarks ?? []) as $e) {
            $e = trim((string)$e);
            if ($e !== "") {
                $emarks[] = $e;
            }
        }

        $delivery = $params->delivery ?? null;
        $deliveryData = [];
        $deliveryMan = 0;
        if ($delivery) {
            $deliveryMan = (int)($delivery->man ?? 0);
            $deliveryData = [
                "date" => (string)($delivery->date ?? ""),
                "address" => trim((string)($delivery->address ?? "")),
                "man" => $deliveryMan,
            ];
        }

        $partnerTin = "";
        if ($partnerId > 0) {
            $partnerTin = (string)($this->partnerInfo($partnerId)["f_taxcode"] ?? "");
        }

        require_once __DIR__ . "/../waiter/cashbox.php";
        $cc = new Cashbox();
        $session = $cc->GetOpenedCashboxSessionId($cashboxId);
        $sessionId = (int)($session["f_id"] ?? 0);

        $this->beginTransaction();

        $existing = null;
        if ($id !== "") {
            $existing = $this->select("SELECT * FROM o_header WHERE f_id=? FOR UPDATE", "s", [$id])->fetch_assoc();
        }
        $odata = [];
        if ($existing) {
            $this->assertCanChange($id, $existing);
            $odata = json_decode($existing["f_data"] ?? "{}", true) ?: [];
            $this->rollbackSale($id, $existing);
            $prefix = (string)$existing["f_prefix"];
            $hallNumber = $existing["f_hallid"];
            $dateOpen = $existing["f_dateopen"] ?? date("Y-m-d");
            $timeOpen = $existing["f_timeopen"] ?? date("H:i:s");
        } else {
            if ($id === "") {
                $id = uuid_v4();
            }
            $prefix = $this->nextDocNumber($hallId);
            $hallNumber = null;
            $dateOpen = date("Y-m-d");
            $timeOpen = date("H:i:s");
        }

        $tableRow = $this->select("SELECT MIN(f_id) AS f_id FROM h_tables WHERE f_hall=?", "i", [$hallId])->fetch_assoc();
        $tableId = (int)($tableRow["f_id"] ?? 0);

        foreach ($payment["types"] as $pt) {
            $odata[$payment["fields"][$pt]] = (float)($amounts[$pt] ?? 0);
        }
        $odata["f_amount_paid"] = $grandTotal;
        $odata["f_amount_change"] = 0;
        $odata["f_sub_total"] = round($subTotal, 2);
        $odata["f_discount_amount"] = round($discountTotal, 2);
        $odata["f_service_amount"] = 0;
        $odata["f_currency_id"] = $currencyId;
        $odata["f_cashbox_id"] = $cashboxId;
        $odata["f_cash_splits"] = $splits;
        $odata["f_store"] = $defaultStore;
        $odata["f_sale_doc"] = true;
        $odata["f_date_open"] = $dateOpen;
        $odata["f_time_open"] = $timeOpen;
        $odata["f_date_close"] = $date;
        $odata["f_time_close"] = date("H:i:s");
        $odata["f_fiscal"] = $odata["f_fiscal"] ?? [];
        if (!empty($deliveryData)) {
            $odata["f_delivery"] = $deliveryData;
        } else {
            unset($odata["f_delivery"]);
        }
        if ($partnerId > 0) {
            $odata["f_debt_holder"] = ["f_id" => $partnerId];
        } else {
            unset($odata["f_debt_holder"]);
        }
        $odata["log"] = $odata["log"] ?? [];
        $odata["log"][] = [
            "ts" => date("Y-m-d H:i:s"),
            "host" => $this->remote_host,
            "action" => $existing ? "sale document changed" : "sale document created",
            "user" => $this->fullName(),
        ];

        $header = [
            "f_prefix" => $prefix,
            "f_hallid" => $hallNumber,
            "f_state" => ORDER_STATE_CLOSED,
            "f_cash_session_id" => $sessionId,
            "f_hall" => $hallId,
            "f_table" => $tableId,
            "f_dateopen" => $dateOpen,
            "f_dateclose" => date("Y-m-d"),
            "f_datecash" => $date,
            "f_timeopen" => $timeOpen,
            "f_timeclose" => $odata["f_time_close"],
            "f_cashier" => (int)$this->userid,
            "f_staff" => $staffId,
            "f_currentstaff" => $staffId,
            "f_comment" => $comment,
            "f_amounttotal" => $grandTotal,
            "f_amountdiscount" => round($discountTotal, 2),
            "f_source" => self::SOURCE_SALE_DOC,
            "f_saletype" => $saleType,
            "f_partner" => $partnerId > 0 ? $partnerId : null,
            "f_currency" => $currencyId,
            "f_taxpayertin" => $partnerTin,
            "f_data" => json_encode($odata, JSON_UNESCAPED_UNICODE),
        ];
        if ($existing) {
            $this->update("o_header", $header, $id);
        } else {
            $header["f_id"] = $id;
            $this->insert("o_header", $header);
        }

        $rowNo = 0;
        foreach ($lines as $line) {
            $rowNo += 100;
            $lineId = uuid_v4();
            $this->insert("o_goods", [
                "f_id" => $lineId,
                "f_header" => $id,
                "f_state" => 1,
                "f_type" => 1,
                "f_store" => $line["store"],
                "f_goods" => $line["goods"],
                "f_qty" => $line["qty"],
                "f_price" => $line["price"],
                "f_total" => $line["total"],
                "f_sign" => 1,
                "f_row" => $rowNo,
                "f_discountfactor" => $line["discount"] / 100,
                "f_discountmode" => 1,
                "f_discountAmount" => $line["discount_amount"],
                "f_isservice" => $line["service"],
                "f_returnedqty" => 0,
                "f_data" => json_encode([
                    "f_printed" => true,
                    "f_is_service" => (bool)$line["service"],
                    "f_append_time" => date("Y-m-d H:i:s"),
                    "f_append_user" => $this->fullName(),
                ], JSON_UNESCAPED_UNICODE),
            ]);
            foreach ($line["serials"] as $serial) {
                $this->insert("o_goods_serial", [
                    "f_header" => $id,
                    "f_row" => $lineId,
                    "f_goods" => $line["goods"],
                    "f_serial" => $serial,
                    "f_date" => $date,
                    "f_partner" => $partnerId > 0 ? $partnerId : null,
                ]);
            }
        }

        foreach ($emarks as $e) {
            $this->insert("o_qr", ["f_header" => $id, "f_qr" => base64_encode($e)]);
        }

        if ($deliveryMan > 0) {
            $this->insert("o_header_options", ["f_id" => $id, "f_deliveryman" => $deliveryMan, "f_currency" => $currencyId]);
        }

        if ($this->shouldBlockNegativeRemains()) {
            $this->assertStockAvailableForSale($id);
        }

        $docComment = Translator::t("Sale") . " " . $prefix;
        if ($amounts[PAYMENT_DEBT] > 0.00001) {
            $this->insert("cash_debts", [
                "f_date" => $date,
                "f_partner" => $partnerId,
                "f_doc_type" => 2,
                "f_doc_uuid" => $id,
                "f_credit" => 0,
                "f_debit" => $amounts[PAYMENT_DEBT],
                "f_currency_id" => $currencyId,
                "f_comment" => $docComment,
            ]);
        }
        if ($amounts[PAYMENT_TYPE_BANK] > 0.00001 && $partnerId > 0 && $bankNeedsPartner) {
            $this->insert("cash_debts", [
                "f_date" => $date,
                "f_partner" => $partnerId,
                "f_doc_type" => 2,
                "f_doc_uuid" => $id,
                "f_credit" => 0,
                "f_debit" => $amounts[PAYMENT_TYPE_BANK],
                "f_currency_id" => $currencyId,
                "f_comment" => $docComment,
            ]);
        }

        cash_ops_post_sale_payments(
            $this,
            $cashboxId,
            $sessionId,
            $id,
            (int)$this->userid,
            $amounts,
            $docComment,
            $currencyId
        );

        $this->CalculationOutput($id);
        $this->commit();

        $this->result["id"] = $id;
        $this->result["f_number"] = $prefix;
        $this->result["cash_session_id"] = $sessionId;
        $this->echoResult();
    }

    public function Remove($params)
    {
        $id = trim((string)($params->id ?? ""));
        if ($id === "") {
            dieWithCode(Translator::t("Missing id"));
        }
        $this->beginTransaction();
        $header = $this->select("SELECT * FROM o_header WHERE f_id=? FOR UPDATE", "s", [$id])->fetch_assoc();
        if (!$header) {
            $this->rollback();
            dieWithCode(Translator::t("Document is not exists"));
        }
        $this->assertCanChange($id, $header);
        $this->rollbackSale($id, $header);
        $this->select("DELETE FROM o_tax_log WHERE f_order=?", "s", [$id], true);
        $this->select("DELETE FROM o_header_flags WHERE f_id=?", "s", [$id], true);
        $this->select("DELETE FROM o_header WHERE f_id=?", "s", [$id], true);
        $this->commit();
        $this->result["removed"] = $id;
        $this->echoResult();
    }

    public function ReturnReasons($params)
    {
        unset($params);
        $this->result["reasons"] = $this->select("SELECT f_id, f_name FROM o_goods_return_reason ORDER BY f_id")->fetch_all(MYSQLI_ASSOC);
        $this->echoResult();
    }

    public function CreateReturn($params)
    {
        if ((int)($params->reason_id ?? 0) <= 0) {
            dieWithCode(Translator::t("The return reason must be specified."));
        }
        $cashboxId = (int)($params->cashbox_id ?? 0);
        if ($cashboxId <= 0) {
            $cashboxId = cashbox_for_payment_type($this, PAYMENT_TYPE_CASH);
        }
        if ($cashboxId <= 0) {
            dieWithCode(Translator::t("Cashbox is not selected"));
        }
        require_once __DIR__ . "/../waiter/cashbox.php";
        require_once __DIR__ . "/../shop/view-order.php";
        $cc = new Cashbox();
        $session = $cc->GetOpenedCashboxSessionId($cashboxId);
        $vo = new ViewOrder();
        if (!$vo->auth()) {
            dieWithCode("Unauthorized", 401);
        }
        $params->office = true;
        $params->cashbox_id = $cashboxId;
        $params->cash_session_id = (int)($session["f_id"] ?? 0);
        $result = $vo->performCreateReturn($params);
        $returnId = (string)($result["return_order_id"] ?? "");
        if ($returnId !== "") {
            $this->updateJsonField("o_header", $returnId, "f_data", "f_cashbox_id", $cashboxId);
            $this->select("UPDATE o_header SET f_source=? WHERE f_id=?", "is", [self::SOURCE_SALE_DOC, $returnId], true);
            $this->select(
                "UPDATE o_goods_serial s
                 INNER JOIN o_goods og ON og.f_returnfrom = s.f_row
                 SET s.f_returned = 1
                 WHERE og.f_header = ?",
                "s",
                [$returnId],
                true
            );
        }
        foreach ($result as $k => $v) {
            $this->result[$k] = $v;
        }
        $this->echoResult();
    }

    /** Warranty lookup: where and when the serial number was sold. */
    public function FindSerial($params)
    {
        $serial = trim((string)($params->serial ?? ""));
        if ($serial === "") {
            dieWithCode(Translator::t("Serial number is empty"));
        }
        $this->result["rows"] = $this->select(
            "SELECT s.f_serial, s.f_header, s.f_date, s.f_returned,
                    TRIM(CONCAT(COALESCE(oh.f_prefix, ''), COALESCE(oh.f_hallid, ''))) AS f_number,
                    g.f_name AS f_goods_name,
                    CONCAT_WS(', ', NULLIF(p.f_taxname, ''), NULLIF(p.f_contact, ''), NULLIF(p.f_phone, '')) AS f_partner_name
             FROM o_goods_serial s
             INNER JOIN o_header oh ON oh.f_id = s.f_header
             LEFT JOIN c_goods g ON g.f_id = s.f_goods
             LEFT JOIN c_partners p ON p.f_id = s.f_partner
             WHERE s.f_serial LIKE ?
             ORDER BY s.f_date DESC
             LIMIT 50",
            "s",
            ["%" . $serial . "%"]
        )->fetch_all(MYSQLI_ASSOC);
        $this->echoResult();
    }

    public function GetEmarks($params)
    {
        $rows = $this->select("SELECT f_qr FROM o_qr WHERE f_header=?", "s", [$params->f_header ?? $params->id ?? ""])->fetch_all(MYSQLI_ASSOC);
        $this->result["emarks"] = array_column($rows, "f_qr");
        $this->echoResult();
    }

    public function AsDatabases($params)
    {
        unset($params);
        $this->result["databases"] = $this->select("SELECT f_id, f_name FROM as_list ORDER BY f_id")->fetch_all(MYSQLI_ASSOC);
        $this->echoResult();
    }

    /** Payload for Service5 "armsoft" command (ArmSoft::exportToAS). */
    public function AsExport($params)
    {
        $id = trim((string)($params->id ?? ""));
        $asdb = (int)($params->asdb ?? 0);
        $doctype = (int)($params->doctype ?? 6);
        $db = $this->select("SELECT f_id, f_connectionstring FROM as_list WHERE f_id=?", "i", [$asdb])->fetch_assoc();
        if (!$db) {
            dieWithCode(Translator::t("ArmSoft is not configured"));
        }
        $first = $this->select("SELECT MIN(f_id) AS f_id FROM as_list")->fetch_assoc();
        $vatDb = (int)($first["f_id"] ?? 0) === $asdb;

        $h = $this->select(
            "SELECT f_id, f_datecash, f_partner, f_saletype, f_amounttotal FROM o_header WHERE f_id=?",
            "s",
            [$id]
        )->fetch_assoc();
        if (!$h) {
            dieWithCode(Translator::t("Document is not exists"));
        }
        $conv = $this->select(
            "SELECT f_ascode FROM as_convert WHERE f_asdbid=? AND f_table='c_partners' AND f_tableid=?",
            "ii",
            [$asdb, (int)$h["f_partner"]]
        )->fetch_assoc();
        if (!$conv) {
            dieWithCode(Translator::t("No ArmSoft code for partner"));
        }
        $p = $this->select(
            "SELECT f_price_politic, f_address, f_legal_address, f_taxcode FROM c_partners WHERE f_id=?",
            "i",
            [(int)$h["f_partner"]]
        )->fetch_assoc() ?: [];

        $body = $this->select(
            "SELECT og.f_goods, a.f_ascode, g.f_name,
                    og.f_price - (og.f_price * COALESCE(og.f_discountfactor, 0)) AS f_price,
                    og.f_qty, og.f_price AS f_initprice, COALESCE(og.f_discountfactor, 0) AS f_discount,
                    COALESCE(g.f_service, 0) AS f_service, COALESCE(a2.f_ascode, '') AS f_asstore, '' AS f_dealtype
             FROM o_goods og
             LEFT JOIN c_goods g ON g.f_id = og.f_goods
             LEFT JOIN as_convert a ON a.f_tableid = g.f_id AND a.f_table = 'c_goods' AND a.f_asdbid = ?
             LEFT JOIN as_convert a2 ON a2.f_tableid = og.f_store AND a2.f_table = 'c_storages' AND a2.f_asdbid = ?
             WHERE og.f_header = ? AND (og.f_state = 1 OR og.f_state IS NULL)
             ORDER BY og.f_row",
            "iis",
            [$asdb, $asdb, $id]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($body as &$b) {
            if (trim((string)($b["f_ascode"] ?? "")) === "") {
                dieWithCode(Translator::t("No ArmSoft code for goods") . ": " . $b["f_name"]);
            }
            $b["f_goods"] = (int)$b["f_goods"];
            $b["f_price"] = (float)$b["f_price"];
            $b["f_qty"] = (float)$b["f_qty"];
            $b["f_initprice"] = (float)$b["f_initprice"];
            $b["f_discount"] = (float)$b["f_discount"];
            $b["f_service"] = (int)$b["f_service"];
        }
        unset($b);

        $this->result["payload"] = [
            "asconnectionstring" => $db["f_connectionstring"],
            "asdbid" => $asdb,
            "draftid" => $id,
            "doctype" => $doctype,
            "dealtype" => "",
            "vatpercent" => $vatDb ? 0.1667 : 0,
            "vattype" => $vatDb ? "5" : "3",
            "pricewithoutvat" => 1,
            "withvat" => 0,
            "header" => [
                "f_id" => $h["f_id"],
                "f_datecash" => $h["f_datecash"],
                "f_partner" => (int)$h["f_partner"],
                "f_saletype" => (int)$h["f_saletype"],
                "f_aspartnerid" => $conv["f_ascode"],
                "f_price_politic" => (int)($p["f_price_politic"] ?? 1),
                "f_address" => $p["f_address"] ?? "",
                "f_legaladdress" => $p["f_legal_address"] ?? "",
                "f_taxcode" => $p["f_taxcode"] ?? "",
            ],
            "body" => $body,
        ];
        $this->echoResult();
    }

    /** Fiscal printed or goods returned → the sale is frozen. */
    private function assertCanChange(string $id, array $header): void
    {
        $odata = json_decode($header["f_data"] ?? "{}", true) ?: [];
        if (empty($odata["f_sale_doc"])) {
            $this->rollback();
            dieWithCode(Translator::t("This document was created by an old version and cannot be changed"));
        }
        if ((int)$header["f_saletype"] === self::SALE_RETURN) {
            $this->rollback();
            dieWithCode(Translator::t("Return document cannot be changed"));
        }
        if ((int)($odata["f_fiscal"]["rseq"] ?? 0) > 0) {
            $this->rollback();
            dieWithCode(Translator::t("Cancel the fiscal receipt first"));
        }
        $ret = $this->select(
            "SELECT COUNT(*) AS c FROM o_goods r
             INNER JOIN o_goods s ON s.f_id = r.f_returnfrom
             WHERE s.f_header = ? AND r.f_header <> ?",
            "ss",
            [$id, $id]
        )->fetch_assoc();
        if ((int)($ret["c"] ?? 0) > 0) {
            $this->rollback();
            dieWithCode(Translator::t("The document has returns and cannot be changed"));
        }
    }

    /** Undo cash, debts, store output and lines of the sale; the header row stays. */
    private function rollbackSale(string $id, array $header): void
    {
        cash_ops_reverse_order_float($this, $id);
        $this->select("DELETE FROM cash_operations WHERE f_order_id=?", "s", [$id], true);
        $this->select("DELETE FROM cash_debts WHERE f_doc_uuid=?", "s", [$id], true);
        if ((int)($header["f_state"] ?? 0) === ORDER_STATE_CLOSED) {
            $this->rollbackStoreOutputForOrder($id, $header);
        }
        $this->select("DELETE FROM store_calc_queue WHERE f_doc_sale_id=?", "s", [$id], true);
        $this->select("DELETE FROM o_goods_serial WHERE f_header=?", "s", [$id], true);
        $this->select("DELETE FROM o_qr WHERE f_header=?", "s", [$id], true);
        $this->select("DELETE FROM o_goods WHERE f_header=?", "s", [$id], true);
        $this->select("DELETE FROM o_header_options WHERE f_id=?", "s", [$id], true);
    }

    private function nextDocNumber(int $hallId): string
    {
        $hall = $this->select(
            "SELECT f_prefix, IF(COALESCE(f_counterhall, 0) > 0, f_counterhall, f_id) AS f_counterhall
             FROM h_halls WHERE f_id=?",
            "i",
            [$hallId]
        )->fetch_assoc();
        if (!$hall) {
            $this->rollback();
            dieWithCode(Translator::t("Hall is not valid"));
        }
        $counterHall = (int)$hall["f_counterhall"];
        $c = $this->select(
            "SELECT COALESCE(f_counter, 0) + 1 AS f_counter FROM h_halls WHERE f_id=? FOR UPDATE",
            "i",
            [$counterHall]
        )->fetch_assoc();
        $counter = (int)($c["f_counter"] ?? 1);
        $this->update("h_halls", ["f_counter" => $counter], $counterHall);
        return (string)($hall["f_prefix"] ?? "") . $counter;
    }
}
