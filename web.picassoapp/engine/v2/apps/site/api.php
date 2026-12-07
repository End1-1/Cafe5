<?php
# © 2025 , Kudryashov Vasili
# Created: 2025-11-27 09:51:33
# Last Modified: 2026-03-02
require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../waiter/order.php";
require_once __DIR__ . "/../waiter/cashbox.php";
require_once __DIR__ . "/../shop/view-order.php";
require_once __DIR__ . "/../officen/editors/apikeys.php";
require_once __DIR__ . "/../worker/dict-payment.php";

class Api extends Auth
{
    /** @var array<string,mixed>|null */
    private $websaleKey = null;

    /**
     * Site sale endpoints authenticate with a websale API key (Bearer = raw token).
     * Login sessions are not used for this path.
     */
    public function auth()
    {
        global $bearerToken;
        if (empty($bearerToken)) {
            return false;
        }
        $hash = hash("sha256", trim((string)$bearerToken));
        $row = $this->select(
            "SELECT k.f_id, k.f_partner, k.f_table_id, k.f_store_id, k.f_enabled, k.f_token,
                    k.f_cashbox_cash_id, k.f_cashbox_card_id, k.f_cashbox_idram_id, k.f_cashbox_telcell_id
             FROM external_api_key k
             WHERE k.f_enabled = 1
               AND k.f_partner = ?
               AND k.f_token_hash = ?
             LIMIT 1",
            "ss",
            [ApiKeys::PARTNER_WEBSALE, $hash]
        )->fetch_assoc();
        if (!$row) {
            return false;
        }
        $tableId = (int)($row["f_table_id"] ?? 0);
        $storeId = (int)($row["f_store_id"] ?? 0);
        $cashCash = (int)($row["f_cashbox_cash_id"] ?? 0);
        $cashCard = (int)($row["f_cashbox_card_id"] ?? 0);
        $cashIdram = (int)($row["f_cashbox_idram_id"] ?? 0);
        $cashTelcell = (int)($row["f_cashbox_telcell_id"] ?? 0);
        if ($tableId <= 0 || $storeId <= 0 || $cashCash <= 0 || $cashCard <= 0 || $cashIdram <= 0 || $cashTelcell <= 0) {
            dieWithCode("websale API key is not fully configured (table, store, cash/card/idram/telcell cashboxes)", 400);
        }
        $table = $this->select("SELECT f_id FROM h_tables WHERE f_id=? LIMIT 1", "i", [$tableId])->fetch_assoc();
        if (!$table) {
            dieWithCode("websale table not found: " . $tableId, 400);
        }
        $this->websaleKey = $row;
        $this->authAsServiceActor("Online", "Sale");
        return true;
    }

    /**
     * @return array{
     *   f_id:int,f_table_id:int,f_store_id:int,
     *   f_cashbox_cash_id:int,f_cashbox_card_id:int,f_cashbox_idram_id:int,f_cashbox_telcell_id:int
     * }
     */
    private function requireWebsaleKey(): array
    {
        if ($this->websaleKey === null) {
            dieWithCode("Unauthorized", 401);
        }
        return [
            "f_id" => (int)$this->websaleKey["f_id"],
            "f_table_id" => (int)$this->websaleKey["f_table_id"],
            "f_store_id" => (int)$this->websaleKey["f_store_id"],
            "f_cashbox_cash_id" => (int)$this->websaleKey["f_cashbox_cash_id"],
            "f_cashbox_card_id" => (int)$this->websaleKey["f_cashbox_card_id"],
            "f_cashbox_idram_id" => (int)$this->websaleKey["f_cashbox_idram_id"],
            "f_cashbox_telcell_id" => (int)$this->websaleKey["f_cashbox_telcell_id"],
        ];
    }

    private function cashboxForPaymentMethod(array $key, int $method): int
    {
        if ($method === PAYMENT_TYPE_CASH) {
            return (int)$key["f_cashbox_cash_id"];
        }
        if ($method === PAYMENT_TYPE_CARD) {
            return (int)$key["f_cashbox_card_id"];
        }
        if ($method === PAYMENT_TYPE_IDRAM) {
            return (int)$key["f_cashbox_idram_id"];
        }
        if ($method === PAYMENT_TELCELL) {
            return (int)$key["f_cashbox_telcell_id"];
        }
        dieWithCode("payment-method is required (1 cash, 2 card, 4 idram, 7 telcell)", 400);
        return 0;
    }

    /** Pick cashbox from original site sale payment amounts. */
    private function cashboxForOrderData(array $key, array $odata): int
    {
        if ((float)($odata["f_amount_card"] ?? 0) > 0.0001) {
            return (int)$key["f_cashbox_card_id"];
        }
        if ((float)($odata["f_amount_idram"] ?? 0) > 0.0001) {
            return (int)$key["f_cashbox_idram_id"];
        }
        if ((float)($odata["f_amount_telcell"] ?? 0) > 0.0001) {
            return (int)$key["f_cashbox_telcell_id"];
        }
        return (int)$key["f_cashbox_cash_id"];
    }

    public function stock($params)
    {
        $key = $this->requireWebsaleKey();
        $storeId = $key["f_store_id"];

        $types = "ii";
        $binds = [$storeId, $storeId];

        $skuFilter = "";
        if (!empty($params->sku) && is_array($params->sku)) {
            $skuList = array_values(array_filter(
                $params->sku,
                fn($x) => is_string($x) && $x !== ""
            ));
            if (!empty($skuList)) {
                $skuPlaceholders = implode(",", array_fill(0, count($skuList), "?"));
                $skuFilter = " AND g.f_scancode IN ($skuPlaceholders)";
                $types .= str_repeat("s", count($skuList));
                array_push($binds, ...$skuList);
            }
        }

        $sql = <<<SQL
            SELECT
                g.f_id AS f_goods_id,
                g.f_scancode AS sku,
                ? AS store,
                COALESCE(SUM(st.f_qty_left), 0) AS qty,
                cp.f_price1 AS price1,
                cp.f_price1disc AS price1disc,
                g.f_name AS name,
                gr.f_name AS groupname
            FROM c_goods g
            INNER JOIN c_groups gr ON gr.f_id = g.f_group
            LEFT JOIN c_goods_prices cp ON cp.f_goods = g.f_id AND cp.f_currency = 1
            LEFT JOIN store_stock st ON st.f_item_id = g.f_id AND st.f_store_id = ?
            WHERE g.f_enabled = 1
              AND CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
              {$skuFilter}
            GROUP BY g.f_id, g.f_scancode, cp.f_price1, cp.f_price1disc, g.f_name, gr.f_name
            ORDER BY g.f_name
        SQL;

        $this->result["data"] = $this->select($sql, $types, $binds)->fetch_all(MYSQLI_ASSOC);
        $this->result["store"] = $storeId;
        $this->echoResult();
    }

    public function ReserveCreate($params)
    {
        $this->echoResult();
    }

    public function ReserveCancel($params)
    {
        $this->echoResult();
    }

    public function PurchaseCreate($params)
    {
        $key = $this->requireWebsaleKey();
        $storeId = $key["f_store_id"];
        $tableId = $key["f_table_id"];

        if (empty($params->items)) {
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
        $cashboxId = $this->cashboxForPaymentMethod($key, $method);

        $order_id = (string)($params->{"query-id"} ?? "");
        if ($order_id === "" || $order_id === "auto") {
            $order_id = "auto";
        }

        $items = [];
        foreach ($params->items as $item) {
            $item = is_array($item) ? (object)$item : $item;
            $row = $this->select(
                "SELECT g.f_id, g.f_name, g.f_scancode, g.f_enabled,
                        CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) AS f_goods_online
                 FROM c_goods g
                 WHERE g.f_scancode=? LIMIT 1",
                "s",
                [$item->sku]
            )->fetch_assoc();
            if (!$row) {
                dieWithCode("Goods not found: " . $item->sku);
            }
            if ((int)$row["f_enabled"] !== 1) {
                dieWithCode("Goods is disabled: " . $item->sku);
            }
            if ((int)$row["f_goods_online"] !== 1) {
                dieWithCode("Goods not available for online sale: " . $item->sku);
            }

            $items[] = (object)[
                "goods_id" => (int)$row["f_id"],
                "dish" => (int)$row["f_id"],
                "name" => $row["f_name"],
                "store" => $storeId,
                "qty" => (float)$item->qty,
                "price" => (float)$item->price,
            ];
        }

        $ord = new Order();
        $ord->adoptAuthFrom($this);

        $cc = new Cashbox();
        $cc->adoptAuthFrom($this);
        // Own cashbox session — independent from Shop workstation shifts.
        $session = $cc->ensureDailyOpenSession($cashboxId, (int)$this->userid, 0);
        if (!$session || empty($session["f_id"])) {
            dieWithCode(Translator::t("No active cashbox session"));
        }

        $saleParams = (object)[
            "table" => $tableId,
            "cashbox_id" => $cashboxId,
            "cash_session_id" => (int)$session["f_id"],
            "staff_id" => 0,
            "order_id" => $order_id,
            "items" => $items,
            "payment_method" => $method,
            "service_factor" => 0,
            "discount_factor" => 0,
            "costumer" => $params->costumer ?? $params->customer ?? null,
            "allow_negative_stock" => true,
            "websale_api_key_id" => $key["f_id"],
        ];

        $order = $ord->createClosedSaleFromItems($saleParams);

        $this->result["f_id"] = (string)($order["f_id"] ?? "");
        $this->echoResult();
    }

    public function printFiscal($params)
    {
        $this->echoResult();
    }

    public function get($params)
    {
        $this->result["data"] = $this->select("select * from c_goods where f_id=?", "i", [$params->f_id])->fetch_assoc();
        $this->echoResult();
    }

    public function cancelPurchase($params)
    {
        $key = $this->requireWebsaleKey();
        $storeId = $key["f_store_id"];

        $orderId = (string)($params->{"query-id"} ?? $params->f_id ?? $params->order_id ?? $params->id ?? "");
        if ($orderId === "") {
            dieWithCode("Missing order id");
        }

        $src = $this->select("SELECT * FROM o_header WHERE f_id=?", "s", [$orderId])->fetch_assoc();
        if (!$src) {
            dieWithCode(Translator::t("Document is not exists"));
        }
        if ((int)$src["f_state"] !== 2 && (int)$src["f_state"] !== 1) {
            dieWithCode(Translator::t("Order is not closed"));
        }
        if ((int)($src["f_saletype"] ?? 0) === 4) {
            dieWithCode(Translator::t("You cannot return this item"));
        }

        $odata = json_decode($src["f_data"] ?? "{}", true) ?: [];
        if (($odata["f_source"] ?? "") !== "site") {
            dieWithCode("Not a site purchase");
        }
        $cashboxId = $this->cashboxForOrderData($key, $odata);

        $partialReturn = $this->select(
            "SELECT f_id FROM o_goods WHERE f_header=? AND COALESCE(f_returnedqty, 0) > 0 LIMIT 1",
            "s",
            [$orderId]
        )->fetch_assoc();
        if ($partialReturn) {
            dieWithCode("Purchase was already partially returned");
        }

        $returnDoc = $this->select(
            "SELECT f_id FROM o_header
             WHERE f_saletype=4 AND JSON_UNQUOTE(JSON_EXTRACT(f_data, '$.f_return_from'))=?
             LIMIT 1",
            "s",
            [$orderId]
        )->fetch_assoc();
        if ($returnDoc) {
            dieWithCode("Purchase was already cancelled");
        }

        $goodsRows = $this->select(
            "SELECT f_id, f_qty, COALESCE(f_returnedqty, 0) AS f_returnedqty, f_price, f_store
             FROM o_goods
             WHERE f_header=? AND f_state=1",
            "s",
            [$orderId]
        )->fetch_all(MYSQLI_ASSOC);

        $items = [];
        $lineStore = $storeId;
        foreach ($goodsRows as $row) {
            $available = (float)$row["f_qty"] - (float)$row["f_returnedqty"];
            if ($available < 0.0001 || (float)$row["f_price"] < 0) {
                continue;
            }
            $rowStore = (int)($row["f_store"] ?? 0);
            if ($rowStore > 0) {
                $lineStore = $rowStore;
            }
            $items[] = (object)[
                "id" => (string)$row["f_id"],
                "qty" => $available,
            ];
        }
        if (empty($items)) {
            dieWithCode(Translator::t("Nothing to return"));
        }

        $vo = new ViewOrder();
        $vo->adoptAuthFrom($this);

        $cc = new Cashbox();
        $cc->adoptAuthFrom($this);
        $session = $cc->ensureDailyOpenSession($cashboxId, (int)$this->userid, 0);
        if (!$session || empty($session["f_id"])) {
            dieWithCode(Translator::t("No active cashbox session"));
        }

        $result = $vo->performCreateReturn((object)[
            "id" => $orderId,
            "reason_id" => 0,
            "reason" => trim((string)($params->reason ?? "")),
            "items" => $items,
            "cash_session_id" => (int)$session["f_id"],
            "cashbox_id" => $cashboxId,
            "store_id" => $lineStore,
        ]);

        if ((int)$src["f_state"] === 1) {
            $odata = json_decode($src["f_data"] ?? "{}", true) ?: [];
            unset($odata["f_site_print_pending"]);
            $this->select(
                "UPDATE o_header SET f_state=2, f_data=? WHERE f_id=? AND f_state=1",
                "ss",
                [json_encode($odata, JSON_UNESCAPED_UNICODE), $orderId],
                true
            );
        } elseif (!empty(json_decode($src["f_data"] ?? "{}", true)["f_site_print_pending"])) {
            $odata = json_decode($src["f_data"] ?? "{}", true) ?: [];
            unset($odata["f_site_print_pending"]);
            $this->update(
                "o_header",
                ["f_data" => json_encode($odata, JSON_UNESCAPED_UNICODE)],
                $orderId
            );
        }

        $this->result["f_id"] = (string)($result["return_order_id"] ?? "");
        $this->echoResult();
    }
}
