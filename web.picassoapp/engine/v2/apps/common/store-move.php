<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-03-06 02:32:31
# Last Modified: 2026-07-30
require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../../worker/uuid.php";
require_once __DIR__ . "/../../worker/async-job.php";

class StoreInputError extends RuntimeException {}

class StoreMove extends Auth
{
    /** store_document.f_status: 1 = posted, 2 = draft (legacy 0 → 2). */
    private function normalizeDocStatus($status): int
    {
        $s = (int)($status ?? 2);
        return $s === 0 ? 2 : $s;
    }

    public function input($params)
    {
        try {
            $res = $this->postInput($params->doc);
        } catch (StoreInputError $e) {
            dieWithCode($e->getMessage());
        }
        $this->result = array_merge($this->result, $res);
        $this->echoResult();
    }

    /**
     * Same as input(), but answers immediately with job_id: covering a long run of negative
     * batches can outlast the Cloudflare proxy timeout. Poll common/jobs/status for the result.
     */
    public function inputAsync($params)
    {
        $doc = $params->doc ?? null;
        if (!is_object($doc)) {
            dieWithCode(Translator::t("Document is required"));
        }
        $jobId = async_job_create($this, "store_input", $this->currentUserId(), $doc);
        async_job_respond_and_continue(["job_id" => $jobId]);
        async_job_run($this, $jobId, function () use ($doc, $jobId) {
            return $this->postInput($doc, $jobId);
        });
    }

    /**
     * Replace packaging goods with base stock qty/price before posting.
     * Leaves pack_item_id / pack_qty on each line for store_user (v2 packing report).
     */
    private function applyPackagingToInputItems($doc): void
    {
        if (!isset($doc->items) || !is_array($doc->items) || count($doc->items) === 0) {
            return;
        }
        $ids = [];
        foreach ($doc->items as $item) {
            $row = (array)$item;
            $id = (int)($row["item_id"] ?? 0);
            if ($id > 0) {
                $ids[$id] = $id;
            }
        }
        if (empty($ids)) {
            return;
        }
        $idList = array_values($ids);
        $placeholders = implode(",", array_fill(0, count($idList), "?"));
        $types = str_repeat("i", count($idList));
        $rows = $this->select(
            "SELECT f_goods, f_base, f_qty FROM c_goods_packaging WHERE f_goods IN ($placeholders)",
            $types,
            $idList
        )->fetch_all(MYSQLI_ASSOC);
        if (empty($rows)) {
            return;
        }
        $map = [];
        foreach ($rows as $r) {
            $factor = (float)$r["f_qty"];
            if ($factor <= 0) {
                continue;
            }
            $map[(int)$r["f_goods"]] = [
                "base" => (int)$r["f_base"],
                "qty" => $factor,
            ];
        }
        if (empty($map)) {
            return;
        }
        foreach ($doc->items as $idx => $item) {
            $isObj = is_object($item);
            $row = $isObj ? (array)$item : $item;
            $packId = (int)($row["item_id"] ?? 0);
            if ($packId <= 0 || !isset($map[$packId])) {
                continue;
            }
            $packQty = (float)($row["qty"] ?? 0);
            $packPrice = (float)($row["price"] ?? $row["f_price"] ?? 0);
            $factor = (float)$map[$packId]["qty"];
            $stockQty = $packQty * $factor;
            if ($stockQty <= 0) {
                continue;
            }
            $stockPrice = ($packQty * $packPrice) / $stockQty;
            $row["pack_item_id"] = $packId;
            $row["pack_qty"] = $packQty;
            $row["item_id"] = (int)$map[$packId]["base"];
            $row["qty"] = $stockQty;
            $row["price"] = $stockPrice;
            $doc->items[$idx] = $isObj ? (object)$row : $row;
        }
    }

    /** @throws StoreInputError */
    private function postInput($doc, ?string $jobId = null): array
    {
        if ($jobId === null || $jobId === "") {
            $jobId = null;
        } else {
            $doc->job_id = $jobId;
            $lineCount = (isset($doc->items) && is_array($doc->items)) ? count($doc->items) : 0;
            $this->writeJobProgress($jobId, "start", 0, $lineCount, 0, 0);
        }
        $this->applyPackagingToInputItems($doc);
        $doc->doc_status = $this->normalizeDocStatus($doc->doc_status ?? 2);
        $json = json_encode($doc, JSON_UNESCAPED_UNICODE);
        $result = $this->runStoreOperation([(int)($doc->doc_store_in ?? 0)], function () use ($json) {
            $res = $this->callStoreFunction("sf_store2_input", $json);
            if (($res["status"] ?? 1) > 0) {
                throw new StoreInputError($this->inputErrorMessage($res));
            }
            return $res;
        });

        $items = [];
        foreach ($doc->items ?? [] as $item) {
            $item = (array)$item;
            $itemId = (int)($item["item_id"] ?? 0);
            $price = (float)($item["price"] ?? $item["f_price"] ?? 0);
            if ($itemId > 0 && $price > 0) {
                $items[] = ["item_id" => $itemId, "price" => $price];
            }
        }
        if (!empty($items)) {
            $this->updateLastInputPrices($items, $jobId);
            $worker = require __DIR__ . "/../../worker/ws-notify.php";
            $worker->updatePrices($items);
        }
        if ($jobId !== null) {
            $this->clearJobProgress($jobId);
        }
        return [
            "version" => (int)($result["version"] ?? 0),
            "paid_amount" => (float)($result["paid_amount"] ?? 0),
        ];
    }

    private function inputErrorMessage(array $result): string
    {
        $msg = (string)($result["msg"] ?? "");
        if ($msg === "paid_exceeds_sum") {
            return Translator::t("Paid amount cannot exceed document total");
        }
        if ($msg === "cashbox_required_for_paid") {
            return Translator::t("Payment type not specified");
        }
        if ($msg === "partner_required_for_debt") {
            return Translator::t("Partner not selected");
        }
        if ($msg === "version_conflict") {
            return Translator::t("Document was changed by another user");
        }
        return "Exit with {$result["status"]}" . ($msg !== "" ? ": {$msg}" : "");
    }

    private function postDraftErrorMessage(array $result): string
    {
        $msg = (string)($result["msg"] ?? "");
        if (in_array($msg, [
            "paid_exceeds_sum",
            "cashbox_required_for_paid",
            "partner_required_for_debt",
            "version_conflict",
        ], true)) {
            return $this->inputErrorMessage($result);
        }
        if ($msg === "Empty document") {
            return Translator::t("Empty document");
        }
        if ($msg === "Complectation goods and qty required") {
            return Translator::t("Complectation goods and qty required");
        }
        return $this->store2ErrorMessage($result);
    }

    /**
     * Catalog price is refreshed outside the posting transaction: c_goods is shared with the
     * menu editors, and holding it inside the stock transaction coupled their locks.
     */
    private function updateLastInputPrices(array $items, ?string $jobId = null): void
    {
        $total = count($items);
        $n = 0;
        foreach ($items as $item) {
            $n++;
            $itemId = (int)($item["item_id"] ?? 0);
            $price = (float)($item["price"] ?? 0);
            if ($itemId <= 0 || $price <= 0) {
                continue;
            }
            $this->select(
                "update c_goods set f_lastinputprice=? where f_id=coalesce(nullif((select f_storeid from (select f_storeid from c_goods where f_id=?) g), 0), ?)",
                "dii",
                [$price, $itemId, $itemId],
                true
            );
            if ($jobId !== null && ($n === 1 || $n === $total || $n % 10 === 0)) {
                $this->writeJobProgress($jobId, "price", $n, $total, 0, 0);
            }
        }
    }

    /** Visible to other sessions immediately: store_job_progress is MyISAM. */
    private function writeJobProgress(string $jobId, string $stage, int $done, int $total, int $subDone, int $subTotal): void
    {
        $this->select(
            "replace into store_job_progress (f_id, f_stage, f_done, f_total, f_sub_done, f_sub_total) values (?, ?, ?, ?, ?, ?)",
            "ssiiii",
            [$jobId, $stage, $done, $total, $subDone, $subTotal],
            true
        );
    }

    private function clearJobProgress(string $jobId): void
    {
        $this->select("delete from store_job_progress where f_id=?", "s", [$jobId], true);
    }

    /**
     * Change paid/debt split on a posted input document without reversing stock.
     */
    public function inputPaid($params)
    {
        $doc = $params->doc ?? $params;
        if (is_object($doc)) {
            $payload = [
                "doc_uuid" => (string)($doc->doc_uuid ?? $doc->f_id ?? ""),
                "doc_version" => (int)($doc->doc_version ?? $doc->f_version ?? 0),
                "doc_create_user" => (int)($doc->doc_create_user ?? $this->userid ?? 0),
                "cashbox_id" => (int)($doc->cashbox_id ?? 0),
                "payment_type_id" => (int)($doc->payment_type_id ?? 0),
                "currency_id" => (int)($doc->currency_id ?? 1),
                "paid_amount" => (float)($doc->paid_amount ?? 0),
            ];
        } else {
            $doc = (array)$doc;
            $payload = [
                "doc_uuid" => (string)($doc["doc_uuid"] ?? $doc["f_id"] ?? ""),
                "doc_version" => (int)($doc["doc_version"] ?? $doc["f_version"] ?? 0),
                "doc_create_user" => (int)($doc["doc_create_user"] ?? $this->userid ?? 0),
                "cashbox_id" => (int)($doc["cashbox_id"] ?? 0),
                "payment_type_id" => (int)($doc["payment_type_id"] ?? 0),
                "currency_id" => (int)($doc["currency_id"] ?? 1),
                "paid_amount" => (float)($doc["paid_amount"] ?? 0),
            ];
        }
        if ($payload["doc_uuid"] === "") {
            dieWithCode(Translator::t("Document id is required"));
        }
        if ($payload["paid_amount"] < 0) {
            dieWithCode(Translator::t("Paid amount is not valid"));
        }

        $json = json_encode($payload, JSON_UNESCAPED_UNICODE);
        $result = $this->runStoreOperation($this->documentStores($payload["doc_uuid"]), function () use ($json) {
            $res = $this->callStoreFunction("sf_store2_input_set_paid", $json);
            if (($res["status"] ?? 1) > 0) {
                $msg = (string)($res["msg"] ?? "error");
                if ($msg === "document_not_posted") {
                    dieWithCode(Translator::t("Document is not saved"));
                }
                dieWithCode($this->inputErrorMessage($res));
            }
            return $res;
        });
        $this->result["version"] = (int)($result["version"] ?? 0);
        $this->result["paid_amount"] = (float)($result["paid_amount"] ?? 0);
        $this->echoResult();
    }

    public function output($params)
    {
        if (is_object($params->doc ?? null)) {
            $params->doc->doc_status = $this->normalizeDocStatus($params->doc->doc_status ?? 2);
        }
        $json = json_encode($params->doc, JSON_UNESCAPED_UNICODE);
        $this->runStoreOperation([(int)($params->doc->doc_store_out ?? 0)], function () use ($json) {
            $res = $this->callStoreFunction("sf_store2_output", $json);
            if (($res["status"] ?? 1) > 0) {
                dieWithCode($this->store2ErrorMessage($res));
            }
            return $res;
        });
        $this->echoResult();
    }

    /**
     * Movement: single store_document (f_doc_type=3).
     * FIFO write-off from store_out + same items input to store_in at cost.
     */
    public function transfer($params)
    {
        $doc = $params->doc;
        $storeOut = (int)($doc->doc_store_out ?? 0);
        $storeIn = (int)($doc->doc_store_in ?? 0);
        if ($storeOut <= 0 || $storeIn <= 0) {
            dieWithCode(Translator::t("Both stores must be selected"));
        }
        if ($storeOut === $storeIn) {
            dieWithCode(Translator::t("Stores must be different"));
        }

        $docUuid = (string)($doc->doc_uuid ?? "");
        if ($docUuid === "") {
            $docUuid = uuid_v4();
        }

        $baseData = is_object($doc->doc_data ?? null)
            ? json_decode(json_encode($doc->doc_data), true)
            : (array)($doc->doc_data ?? []);
        if (!empty($baseData["pair_out"]) || !empty($baseData["pair_in"])) {
            dieWithCode(Translator::t("Invalid document data"));
        }
        $docData = array_merge($baseData, ["kind" => "move"]);

        $items = [];
        $rowIdx = 0;
        $clientItems = $doc->items ?? null;
        if (is_object($clientItems)) {
            $clientItems = (array)$clientItems;
        }
        if (is_array($clientItems)) {
            foreach ($clientItems as $it) {
                if (is_object($it)) {
                    $it = (array)$it;
                }
                $itemId = (int)($it["item_id"] ?? $it["f_item_id"] ?? 0);
                $qty = (float)($it["qty"] ?? $it["f_qty"] ?? 0);
                if ($itemId <= 0 || $qty < 0.0001) {
                    continue;
                }
                $items[] = [
                    "id" => (string)($it["id"] ?? uuid_v4()),
                    "item_id" => $itemId,
                    "qty" => $qty,
                    "price" => (float)($it["price"] ?? 0),
                    "expire_date" => $it["expire_date"] ?? null,
                    "comment" => (string)($it["comment"] ?? ""),
                    "row" => $rowIdx++,
                ];
            }
        }
        if (empty($items)) {
            dieWithCode(Translator::t("Empty document"));
        }

        $payload = [
            "doc_uuid" => $docUuid,
            "doc_user_id" => $doc->doc_user_id ?? "",
            "doc_date" => $doc->doc_date,
            "doc_status" => $this->normalizeDocStatus($doc->doc_status ?? 2),
            "doc_type" => 3,
            "doc_store_out" => $storeOut,
            "doc_store_in" => $storeIn,
            "doc_sum" => 0,
            "doc_create_user" => (int)($doc->doc_create_user ?? 0),
            "doc_version" => (int)($doc->doc_version ?? 0),
            "doc_data" => $docData,
            "items" => $items,
        ];

        $result = $this->runStoreOperation([$storeOut, $storeIn], function () use ($payload) {
            $res = $this->callStore2("sf_store2_move", $payload);
            if (($res["status"] ?? 1) > 0) {
                dieWithCode($this->store2ErrorMessage($res));
            }
            return $res;
        });

        $this->result["id"] = $docUuid;
        $this->result["cost"] = (float)($result["cost"] ?? 0);
        $this->result["version"] = (int)($result["version"] ?? 0);
        $this->echoResult();
    }

    /**
     * Complectation: single store_document (f_doc_type=4).
     * Materials write-off from store_out + finished goods input to store_in (stores may match).
     */
    public function complect($params)
    {
        $doc = $params->doc;
        $storeOut = (int)($doc->doc_store_out ?? 0);
        $storeIn = (int)($doc->doc_store_in ?? 0);
        $complectGoods = (int)($doc->complect_goods ?? 0);
        $complectQty = (float)($doc->complect_qty ?? 0);
        if ($storeOut <= 0 || $storeIn <= 0) {
            dieWithCode(Translator::t("Both stores must be selected"));
        }
        if ($complectGoods <= 0 || $complectQty < 0.0001) {
            dieWithCode(Translator::t("Complectation goods and qty required"));
        }

        $docUuid = (string)($doc->doc_uuid ?? "");
        if ($docUuid === "") {
            $docUuid = uuid_v4();
        }
        $complectRowId = (string)($doc->complect_row_id ?? "");
        if ($complectRowId === "") {
            $baseDataTmp = is_object($doc->doc_data ?? null)
                ? json_decode(json_encode($doc->doc_data), true)
                : (array)($doc->doc_data ?? []);
            $complectRowId = (string)($baseDataTmp["complect_row_id"] ?? "");
        }
        if ($complectRowId === "") {
            $complectRowId = uuid_v4();
        }

        $baseData = is_object($doc->doc_data ?? null)
            ? json_decode(json_encode($doc->doc_data), true)
            : (array)($doc->doc_data ?? []);
        if (!empty($baseData["pair_out"]) || !empty($baseData["pair_in"])) {
            dieWithCode(Translator::t("Invalid document data"));
        }
        $docData = array_merge($baseData, [
            "kind" => "complect",
            "complect_goods" => $complectGoods,
            "complect_qty" => $complectQty,
            "complect_row_id" => $complectRowId,
        ]);

        $items = [];
        $rowIdx = 0;
        $clientItems = $doc->items ?? null;
        if (is_object($clientItems)) {
            $clientItems = (array)$clientItems;
        }
        if (is_array($clientItems) && count($clientItems) > 0) {
            foreach ($clientItems as $it) {
                if (is_object($it)) {
                    $it = (array)$it;
                }
                $itemId = (int)($it["item_id"] ?? $it["f_goods"] ?? 0);
                $qty = (float)($it["qty"] ?? $it["f_qty"] ?? 0);
                if ($itemId <= 0 || $qty < 0.0001) {
                    continue;
                }
                $items[] = [
                    "id" => (string)($it["id"] ?? uuid_v4()),
                    "item_id" => $itemId,
                    "qty" => $qty,
                    "price" => 0,
                    "expire_date" => null,
                    "comment" => (string)($it["comment"] ?? ""),
                    "row" => $rowIdx++,
                ];
            }
        }
        if (empty($items)) {
            $recipe = $this->select(
                "select f_goods, f_qty from c_goods_complectation where f_base=? order by f_id",
                "i",
                [$complectGoods]
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($recipe as $r) {
                $items[] = [
                    "id" => uuid_v4(),
                    "item_id" => (int)$r["f_goods"],
                    "qty" => (float)$r["f_qty"] * $complectQty,
                    "price" => 0,
                    "expire_date" => null,
                    "comment" => "",
                    "row" => $rowIdx++,
                ];
            }
        }
        if (empty($items)) {
            dieWithCode(Translator::t("Empty document"));
        }

        $payload = [
            "doc_uuid" => $docUuid,
            "doc_user_id" => $doc->doc_user_id ?? "",
            "doc_date" => $doc->doc_date,
            "doc_status" => $this->normalizeDocStatus($doc->doc_status ?? 2),
            "doc_type" => 4,
            "doc_store_out" => $storeOut,
            "doc_store_in" => $storeIn,
            "doc_sum" => 0,
            "doc_create_user" => (int)($doc->doc_create_user ?? 0),
            "doc_version" => (int)($doc->doc_version ?? 0),
            "complect_goods" => $complectGoods,
            "complect_qty" => $complectQty,
            "complect_row_id" => $complectRowId,
            "doc_data" => $docData,
            "items" => $items,
        ];

        $result = $this->runStoreOperation([$storeOut, $storeIn], function () use ($payload) {
            $res = $this->callStore2("sf_store2_complect", $payload);
            if (($res["status"] ?? 1) > 0) {
                dieWithCode($this->store2ErrorMessage($res));
            }
            return $res;
        });

        $unitPrice = (float)($result["unit_price"] ?? 0);
        $cost = (float)($result["cost"] ?? 0);
        if ($unitPrice > 0) {
            $this->updateLastInputPrices([["item_id" => $complectGoods, "price" => $unitPrice]]);
            $worker = require __DIR__ . "/../../worker/ws-notify.php";
            $worker->updatePrices([["item_id" => $complectGoods, "price" => $unitPrice]]);
        }

        $this->result["id"] = $docUuid;
        $this->result["complect_goods"] = $complectGoods;
        $this->result["complect_qty"] = $complectQty;
        $this->result["complect_row_id"] = $result["complect_row_id"] ?? $complectRowId;
        $this->result["unit_price"] = $unitPrice;
        $this->result["cost"] = $cost;
        $this->result["doc_sum"] = $cost;
        $this->result["version"] = (int)($result["version"] ?? 0);
        $this->echoResult();
    }

    public function open($params)
    {
        $sql = <<<EOD
        select sd.f_id , sd.f_user_id, sd.f_doc_date, sd.f_status, sd.f_doc_type, 
        sd.f_store_in, st1.f_name as f_store_in_name, sd.f_store_out, st2.f_name as f_store_out_name,
        sd.f_sum, sd.f_partner, sd.f_version, sd.f_data
        from store_document sd
        left join c_storages st1 on st1.f_id=sd.f_store_in
        left join c_storages st2 on st2.f_id=sd.f_store_out
        where sd.f_id=?
        EOD;
        $doc = $this->select($sql, "s", [$params->id])->fetch_assoc();
        if (empty($doc)) {
            die(Translator::t("Document not found"));
        }
        $sql = <<<EOD
        select su.f_id, su.f_item_id, g.f_name f_item_name, su.f_qty, su.f_price, su.f_total,
        su.f_comment, if (length(g.f_adg)>0, g.f_adg, gr.f_adgcode) as f_adg,
        u.f_name as f_unit_name, st.f_expiry_date,
        su.f_pack_item_id, su.f_pack_qty,
        gp.f_name as f_pack_item_name, up.f_name as f_pack_unit_name,
        if (length(gp.f_adg)>0, gp.f_adg, grp.f_adgcode) as f_pack_adg
        from store_user su
        left join c_goods g on g.f_id=su.f_item_id
        left join c_groups gr on gr.f_id=g.f_group
        left join c_units u on u.f_id=g.f_unit
        left join store_stock st on st.f_id=su.f_id
        left join c_goods gp on gp.f_id=su.f_pack_item_id
        left join c_groups grp on grp.f_id=gp.f_group
        left join c_units up on up.f_id=gp.f_unit
        where su.f_doc=?
        order by su.f_row
        EOD;
        $goods = $this->select($sql, "s", [$params->id])->fetch_all(MYSQLI_ASSOC);
        $doc["items"] = $goods;

        $data = [];
        if (!empty($doc["f_data"])) {
            $data = is_string($doc["f_data"]) ? json_decode($doc["f_data"], true) : $doc["f_data"];
            if (!is_array($data)) {
                $data = [];
            }
        }
        $kind = $data["kind"] ?? "";
        $docType = (int)($doc["f_doc_type"] ?? 0);

        $doc["f_cashbox_id"] = (int)($data["cashbox_id"] ?? 0);
        $doc["f_payment_type_id"] = (int)($data["payment_type_id"] ?? 0);
        $doc["f_currency_id"] = (int)($data["currency_id"] ?? 0);
        $doc["f_cashbox_name"] = (string)($data["cashbox_name"] ?? "");
        $doc["f_payment_type_name"] = (string)($data["payment_type_name"] ?? "");
        $doc["f_currency_name"] = (string)($data["currency_name"] ?? "");
        if (array_key_exists("paid_amount", $data)) {
            $doc["paid_amount"] = (float)$data["paid_amount"];
        } else {
            $paidRow = $this->select(
                "select coalesce(sum(op.f_credit),0) as paid, max(op.f_cashbox_id) as cashbox_id,
                        max(cb.f_id) as payment_type_id, max(op.f_currency_id) as currency_id
                 from cash_operations op
                 left join cash_box cb on cb.f_id = op.f_cashbox_id
                 where op.f_order_id=?",
                "s",
                [$params->id]
            )->fetch_assoc();
            $doc["paid_amount"] = (float)($paidRow["paid"] ?? 0);
            if ($doc["f_cashbox_id"] <= 0 && (int)($paidRow["cashbox_id"] ?? 0) > 0) {
                $doc["f_cashbox_id"] = (int)$paidRow["cashbox_id"];
                $doc["f_payment_type_id"] = (int)($paidRow["payment_type_id"] ?? 0);
                $doc["f_currency_id"] = (int)($paidRow["currency_id"] ?? 1);
            }
        }
        if (!empty($doc["f_cashbox_id"]) && $doc["f_cashbox_name"] === "") {
            $cb = $this->select("select f_name from cash_box where f_id=?", "i", [$doc["f_cashbox_id"]])->fetch_assoc();
            $doc["f_cashbox_name"] = (string)($cb["f_name"] ?? "");
        }

        if ($docType === 3) {
            $doc["kind"] = "move";
        } elseif ($docType === 4) {
            $doc["kind"] = "complect";
            $doc["complect_goods"] = (int)($data["complect_goods"] ?? 0);
            $doc["complect_qty"] = (float)($data["complect_qty"] ?? 0);
            $doc["complect_row_id"] = (string)($data["complect_row_id"] ?? "");
            if (!empty($doc["complect_goods"])) {
                $cg = $this->select(
                    "select g.f_id, g.f_name, g.f_scancode, u.f_name as f_unit_name
                     from c_goods g left join c_units u on u.f_id=g.f_unit where g.f_id=?",
                    "i",
                    [$doc["complect_goods"]]
                )->fetch_assoc();
                $doc["complect_goods_name"] = $cg["f_name"] ?? "";
                $doc["complect_scancode"] = $cg["f_scancode"] ?? "";
                $doc["complect_unit_name"] = $cg["f_unit_name"] ?? "";
            }
        }

        $this->result["doc"] = $doc;
        $this->echoResult();
    }

    public function relatedOutputs($params)
    {
        $id = $params->id ?? '';
        if ($id === '') {
            dieWithCode(Translator::t("Document id is required"));
        }

        $locale = Translator::$locale;
        $sql = <<<EOD
        SELECT DISTINCT sd.f_id,
               sd.f_doc_type,
               ld_type.f_value AS f_type_name,
               ld_status.f_value AS f_status_name,
               date_fmt(sd.f_doc_date) AS f_doc_date,
               sd.f_user_id,
               COALESCE(NULLIF(TRIM(sd.f_user_id), ''), LEFT(sd.f_id, 8)) AS f_doc_number,
               COALESCE(so.f_name, '') AS f_store_out_name,
               COALESCE(si.f_name, '') AS f_store_in_name,
               sd.f_sum
        FROM store_stock ss
        INNER JOIN store_moves sm ON sm.f_batch_id = ss.f_id AND sm.f_doc <> ss.f_doc
        INNER JOIN store_document sd ON sd.f_id = sm.f_doc
        LEFT JOIN c_storages so ON so.f_id = sd.f_store_out
        LEFT JOIN c_storages si ON si.f_id = sd.f_store_in
        LEFT JOIN l_dictionary ld_status ON ld_status.f_dict_id = sd.f_status
            AND ld_status.f_dict = 'store_statuses' AND ld_status.f_lang = ?
        LEFT JOIN l_dictionary ld_type ON ld_type.f_dict_id = sd.f_doc_type
            AND ld_type.f_dict = 'store_types' AND ld_type.f_lang = ?
        WHERE ss.f_doc = ?
          AND sm.f_qty_out > 0
        ORDER BY sd.f_doc_date DESC, sd.f_user_id
        EOD;

        $rows = $this->select($sql, "sss", [$locale, $locale, $id])->fetch_all(MYSQLI_ASSOC);
        $this->result["rows"] = $rows;
        $this->echoResult();
    }

    public function FindByInvoiceNumber($params)
    {
        $series = trim((string)($params->f_series ?? ""));
        $number = trim((string)($params->f_number ?? ""));
        $userId = trim((string)($params->f_user_id ?? ""));
        if ($userId === "" && ($series !== "" || $number !== "")) {
            $userId = $series . $number;
        }
        if ($userId === "") {
            dieWithCode("f_user_id or f_series/f_number is required");
        }

        $docTypeInput = 1;
        $sql = <<<SQL
            SELECT
                sd.f_id,
                sd.f_user_id,
                date_fmt(sd.f_doc_date) AS f_doc_date,
                sd.f_status,
                COALESCE(ld.f_value, CAST(sd.f_status AS CHAR)) AS f_status_name
            FROM store_document sd
            LEFT JOIN l_dictionary ld
                ON ld.f_dict = 'store_statuses'
               AND ld.f_dict_id = sd.f_status
               AND ld.f_lang = ?
            WHERE sd.f_doc_type = {$docTypeInput}
              AND sd.f_user_id = ?
            ORDER BY sd.f_doc_date DESC
        SQL;
        $rows = $this->select($sql, "ss", [Translator::$locale, $userId])->fetch_all(MYSQLI_ASSOC);
        $this->result["exists"] = !empty($rows);
        $this->result["docs"] = $rows;
        $this->echoResult();
    }

    /**
     * Re-save an existing store document with a new status (1 = posted, 2 = draft).
     */
    public function setStatus($params)
    {
        $id = trim((string)($params->id ?? ""));
        if ($id === "") {
            dieWithCode(Translator::t("Document id is required"));
        }
        $status = $this->normalizeDocStatus($params->status ?? 0);
        if ($status !== 1 && $status !== 2) {
            dieWithCode(Translator::t("Invalid document status"));
        }

        try {
            $res = $this->applyDocStatus($id, $status);
            if ($status === 1 && !empty($res["price_items"])) {
                $this->flushLastInputPrices($res["price_items"]);
            }
        } catch (StoreInputError $e) {
            dieWithCode($e->getMessage());
        }

        $this->result["id"] = $res["id"];
        $this->result["status"] = $res["status"];
        $this->result["status_name"] = $res["status_name"];
        $this->result["version"] = $res["version"];
        $this->echoResult();
    }

    /**
     * Bulk draft/post: answers with job_id, processes all ids on the server.
     * Poll common/jobs/status — progress.stage = "docs", progress.done/total.
     */
    public function setStatusBatch($params)
    {
        $status = $this->normalizeDocStatus($params->status ?? 0);
        if ($status !== 1 && $status !== 2) {
            dieWithCode(Translator::t("Invalid document status"));
        }

        $rawIds = $params->ids ?? null;
        if (!is_array($rawIds) || count($rawIds) === 0) {
            dieWithCode(Translator::t("Document id is required"));
        }
        $ids = [];
        foreach ($rawIds as $raw) {
            $id = trim((string)$raw);
            if ($id !== "" && !in_array($id, $ids, true)) {
                $ids[] = $id;
            }
        }
        if (count($ids) === 0) {
            dieWithCode(Translator::t("Document id is required"));
        }

        $jobId = async_job_create($this, "store_set_status_batch", $this->currentUserId(), [
            "status" => $status,
            "ids" => $ids,
        ]);
        async_job_respond_and_continue(["job_id" => $jobId]);
        async_job_run($this, $jobId, function () use ($ids, $status, $jobId) {
            $total = count($ids);
            $ok = 0;
            $errors = [];
            $priceByItem = [];
            $this->writeJobProgress($jobId, "docs", 0, $total, 0, 0);
            foreach ($ids as $i => $id) {
                if (async_job_is_cancel_requested($this, $jobId)) {
                    $this->flushBatchLastInputPrices($priceByItem, $jobId);
                    $this->clearJobProgress($jobId);
                    return [
                        "ok" => $ok,
                        "total" => $total,
                        "processed" => $i,
                        "errors" => $errors,
                        "cancelled" => true,
                    ];
                }
                try {
                    $res = $this->applyDocStatus($id, $status);
                    $ok++;
                    if ($status === 1 && !empty($res["price_items"])) {
                        foreach ($res["price_items"] as $it) {
                            $itemId = (int)($it["item_id"] ?? 0);
                            $price = (float)($it["price"] ?? 0);
                            if ($itemId > 0 && $price > 0) {
                                $priceByItem[$itemId] = $price;
                            }
                        }
                    }
                } catch (StoreInputError $e) {
                    $errors[] = ["id" => $id, "error" => $e->getMessage()];
                } catch (Throwable $e) {
                    $errors[] = ["id" => $id, "error" => $e->getMessage()];
                }
                $this->writeJobProgress($jobId, "docs", $i + 1, $total, 0, 0);
            }
            $this->flushBatchLastInputPrices($priceByItem, $jobId);
            $this->clearJobProgress($jobId);
            return [
                "ok" => $ok,
                "total" => $total,
                "processed" => $total,
                "errors" => $errors,
            ];
        });
    }

    /**
     * Apply draft/posted status to one document. Throws StoreInputError on failure.
     * @return array{id:string,status:int,status_name:string,version:int,price_items?:list<array{item_id:int,price:float}>}
     */
    private function applyDocStatus(string $id, int $status): array
    {
        if ($status === 2) {
            return $this->makeDocDraft($id);
        }
        return $this->makeDocPosted($id);
    }

    /**
     * Fast posted → draft via sf_store2_make_draft (no item reload / store_user rewrite).
     * @return array{id:string,status:int,status_name:string,version:int}
     */
    private function makeDocDraft(string $id): array
    {
        $header = $this->select(
            "select f_id, f_status, f_doc_type, f_store_in, f_store_out, f_version
             from store_document where f_id=?",
            "s",
            [$id]
        )->fetch_assoc();
        if (empty($header)) {
            throw new StoreInputError(Translator::t("Document not found"));
        }

        $current = $this->normalizeDocStatus($header["f_status"] ?? 2);
        $version = (int)($header["f_version"] ?? 0);
        if ($current === 2) {
            return [
                "id" => $id,
                "status" => 2,
                "status_name" => $this->statusName(2),
                "version" => $version,
            ];
        }

        $stores = [(int)($header["f_store_in"] ?? 0), (int)($header["f_store_out"] ?? 0)];
        $res = $this->runStoreOperation($stores, function () use ($id) {
            $r = $this->callStoreFunction("sf_store2_make_draft", $id);
            if (($r["status"] ?? 1) > 0) {
                throw new StoreInputError($this->store2ErrorMessage($r));
            }
            return $r;
        });

        return [
            "id" => $id,
            "status" => 2,
            "status_name" => $this->statusName(2),
            "version" => (int)($res["version"] ?? ($version + 1)),
        ];
    }

    /**
     * Fast draft → posted via sf_store2_post_draft. Caller updates lastinputprice (batch: once at end).
     * @return array{id:string,status:int,status_name:string,version:int,price_items?:list<array{item_id:int,price:float}>}
     */
    private function makeDocPosted(string $id): array
    {
        $header = $this->select(
            "select f_id, f_status, f_doc_type, f_store_in, f_store_out, f_version
             from store_document where f_id=?",
            "s",
            [$id]
        )->fetch_assoc();
        if (empty($header)) {
            throw new StoreInputError(Translator::t("Document not found"));
        }

        $current = $this->normalizeDocStatus($header["f_status"] ?? 2);
        $version = (int)($header["f_version"] ?? 0);
        $docType = (int)($header["f_doc_type"] ?? 0);
        if ($current === 1) {
            return [
                "id" => $id,
                "status" => 1,
                "status_name" => $this->statusName(1),
                "version" => $version,
            ];
        }

        $stores = [(int)($header["f_store_in"] ?? 0), (int)($header["f_store_out"] ?? 0)];
        $res = $this->runStoreOperation($stores, function () use ($id) {
            $r = $this->callStoreFunction("sf_store2_post_draft", $id);
            if (($r["status"] ?? 1) > 0) {
                throw new StoreInputError($this->postDraftErrorMessage($r));
            }
            return $r;
        });

        $out = [
            "id" => $id,
            "status" => 1,
            "status_name" => $this->statusName(1),
            "version" => (int)($res["version"] ?? ($version + 1)),
        ];
        if ($docType === 1) {
            $rows = $this->select(
                "select f_item_id as item_id, f_price as price
                 from store_user
                 where f_doc=? and f_item_id>0 and f_price>0",
                "s",
                [$id]
            )->fetch_all(MYSQLI_ASSOC);
            $out["price_items"] = array_map(static function ($row) {
                return [
                    "item_id" => (int)$row["item_id"],
                    "price" => (float)$row["price"],
                ];
            }, $rows ?: []);
        }
        return $out;
    }

    /** @param array<int,float> $priceByItem */
    private function flushBatchLastInputPrices(array $priceByItem, ?string $jobId = null): void
    {
        if ($priceByItem === []) {
            return;
        }
        $items = [];
        foreach ($priceByItem as $itemId => $price) {
            $items[] = ["item_id" => (int)$itemId, "price" => (float)$price];
        }
        $this->flushLastInputPrices($items, $jobId);
    }

    /** @param list<array{item_id:int,price:float}> $items */
    private function flushLastInputPrices(array $items, ?string $jobId = null): void
    {
        if ($items === []) {
            return;
        }
        if ($jobId !== null) {
            $this->writeJobProgress($jobId, "price", 0, count($items), 0, 0);
        }
        $this->updateLastInputPrices($items, $jobId);
        $worker = require __DIR__ . "/../../worker/ws-notify.php";
        $worker->updatePrices($items);
    }

    public function remove($params)
    {
        $doc = $this->select(
            "select f_id, f_doc_type, f_store_in, f_store_out from store_document where f_id=?",
            "s",
            [$params->id]
        )->fetch_assoc();
        if (empty($doc)) {
            dieWithCode(Translator::t("Document not found"));
        }

        $docType = (int)($doc["f_doc_type"] ?? 0);
        switch ($docType) {
            case 1:
                $fn = "sf_store2_input_delete";
                break;
            case 2:
                $fn = "sf_store2_output_delete";
                break;
            case 3:
                $fn = "sf_store2_move_delete";
                break;
            case 4:
                $fn = "sf_store2_complect_delete";
                break;
            default:
                dieWithCode(Translator::t("Unknown document type") . " (" . $docType . ")");
        }

        $stores = [(int)($doc["f_store_in"] ?? 0), (int)($doc["f_store_out"] ?? 0)];
        $docId = (string)$params->id;
        $this->runStoreOperation($stores, function () use ($fn, $docId) {
            $res = $this->callStoreFunction($fn, $docId);
            if (($res["status"] ?? 1) > 0) {
                dieWithCode($this->store2ErrorMessage($res));
            }
            return $res;
        });
        $this->echoResult();
    }

    private function statusName(int $status): string
    {
        if ($status === 1) {
            return Translator::t("Posted");
        }
        if ($status === 2) {
            return Translator::t("Draft");
        }
        $row = $this->select(
            "SELECT f_value FROM l_dictionary WHERE f_dict='store_statuses' AND f_dict_id=? AND f_lang=? LIMIT 1",
            "is",
            [$status, Translator::$locale]
        )->fetch_assoc();
        return (string)($row["f_value"] ?? (string)$status);
    }

    /** Build client-shaped save payload from a persisted store_document. */
    private function loadDocAsSaveObject(string $id): object
    {
        $sql = <<<EOD
        SELECT sd.f_id, sd.f_user_id, sd.f_doc_date, sd.f_status, sd.f_doc_type,
               sd.f_store_in, sd.f_store_out, sd.f_sum, sd.f_partner, sd.f_version, sd.f_data
        FROM store_document sd
        WHERE sd.f_id=?
        EOD;
        $header = $this->select($sql, "s", [$id])->fetch_assoc();
        if (empty($header)) {
            throw new StoreInputError(Translator::t("Document not found"));
        }

        $sqlItems = <<<EOD
        SELECT su.f_id, su.f_item_id, su.f_qty, su.f_price, su.f_comment, su.f_row,
               su.f_pack_item_id, su.f_pack_qty, st.f_expiry_date
        FROM store_user su
        LEFT JOIN store_stock st ON st.f_id = su.f_id
        WHERE su.f_doc=?
        ORDER BY su.f_row, su.f_id
        EOD;
        $goods = $this->select($sqlItems, "s", [$id])->fetch_all(MYSQLI_ASSOC);

        $data = [];
        if (!empty($header["f_data"])) {
            $data = is_string($header["f_data"]) ? json_decode($header["f_data"], true) : $header["f_data"];
            if (!is_array($data)) {
                $data = [];
            }
        }

        $items = [];
        $rowIdx = 0;
        foreach ($goods as $g) {
            $itemId = (int)($g["f_item_id"] ?? 0);
            $qty = (float)($g["f_qty"] ?? 0);
            if ($itemId <= 0 || $qty < 0.0001) {
                continue;
            }
            $row = [
                "id" => (string)($g["f_id"] ?? uuid_v4()),
                "item_id" => $itemId,
                "qty" => $qty,
                "price" => (float)($g["f_price"] ?? 0),
                "expire_date" => $g["f_expiry_date"] ?? null,
                "comment" => (string)($g["f_comment"] ?? ""),
                "row" => isset($g["f_row"]) ? (int)$g["f_row"] : $rowIdx,
            ];
            $packItemId = (int)($g["f_pack_item_id"] ?? 0);
            if ($packItemId > 0) {
                $row["pack_item_id"] = $packItemId;
                $row["pack_qty"] = (float)($g["f_pack_qty"] ?? 0);
            }
            $items[] = $row;
            $rowIdx++;
        }

        $cashboxId = (int)($data["cashbox_id"] ?? 0);
        $paymentTypeId = (int)($data["payment_type_id"] ?? 0);
        $currencyId = (int)($data["currency_id"] ?? 0);
        $paidAmount = array_key_exists("paid_amount", $data) ? (float)$data["paid_amount"] : null;
        if ($paidAmount === null) {
            $paidRow = $this->select(
                "SELECT COALESCE(SUM(op.f_credit),0) AS paid, MAX(op.f_cashbox_id) AS cashbox_id,
                        MAX(cb.f_id) AS payment_type_id, MAX(op.f_currency_id) AS currency_id
                 FROM cash_operations op
                 LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
                 WHERE op.f_order_id=?",
                "s",
                [$id]
            )->fetch_assoc();
            $paidAmount = (float)($paidRow["paid"] ?? 0);
            if ($cashboxId <= 0 && (int)($paidRow["cashbox_id"] ?? 0) > 0) {
                $cashboxId = (int)$paidRow["cashbox_id"];
                $paymentTypeId = (int)($paidRow["payment_type_id"] ?? 0);
                $currencyId = (int)($paidRow["currency_id"] ?? 1);
            }
        }

        $doc = (object)[
            "doc_uuid" => (string)$header["f_id"],
            "doc_user_id" => (string)($header["f_user_id"] ?? ""),
            "doc_date" => $header["f_doc_date"],
            "doc_status" => $this->normalizeDocStatus($header["f_status"] ?? 2),
            "doc_type" => (int)($header["f_doc_type"] ?? 0),
            "doc_store_in" => (int)($header["f_store_in"] ?? 0) ?: null,
            "doc_store_out" => (int)($header["f_store_out"] ?? 0) ?: null,
            "doc_sum" => (float)($header["f_sum"] ?? 0),
            "doc_partner" => (int)($header["f_partner"] ?? 0) ?: null,
            "doc_create_user" => (int)($data["create_user_id"] ?? 0),
            "doc_version" => (int)($header["f_version"] ?? 0),
            "doc_data" => $data,
            "cashbox_id" => $cashboxId,
            "payment_type_id" => $paymentTypeId,
            "currency_id" => $currencyId,
            "paid_amount" => $paidAmount,
            "complect_goods" => (int)($data["complect_goods"] ?? 0),
            "complect_qty" => (float)($data["complect_qty"] ?? 0),
            "complect_row_id" => (string)($data["complect_row_id"] ?? ""),
            "items" => $items,
        ];
        return $doc;
    }

    /** Storages a saved document touches — used to pick the right serialization locks. */
    private function documentStores(string $docId): array
    {
        $row = $this->select(
            "select f_store_in, f_store_out from store_document where f_id=?",
            "s",
            [$docId]
        )->fetch_assoc();
        if (empty($row)) {
            return [];
        }
        return [(int)($row["f_store_in"] ?? 0), (int)($row["f_store_out"] ?? 0)];
    }

    private function callStore2(string $fn, array $doc): array
    {
        return $this->callStoreFunction($fn, json_encode($doc, JSON_UNESCAPED_UNICODE));
    }

    private function store2ErrorMessage(array $result): string
    {
        $msg = (string)($result["msg"] ?? "");
        if ($msg === "insufficient_stock") {
            $itemId = (int)($result["item_id"] ?? 0);
            $shortage = (float)($result["shortage"] ?? 0);
            $name = "";
            if ($itemId > 0) {
                $row = $this->select("select f_name from c_goods where f_id=?", "i", [$itemId])->fetch_assoc();
                $name = (string)($row["f_name"] ?? "");
            }
            $label = $name !== "" ? $name : ("#" . $itemId);
            return Translator::t("Insufficient stock") . ": " . $label
                . ($shortage > 0 ? (" (" . rtrim(rtrim(number_format($shortage, 4, ".", ""), "0"), ".") . ")") : "");
        }
        if ($msg === "version_error") {
            return Translator::t("Document was modified by another user");
        }
        if ($msg === "already_sold_cannot_edit") {
            return Translator::t("Cannot edit: goods already sold");
        }
        if ($msg === "already_sold_cannot_delete") {
            return Translator::t("Cannot delete: goods already sold");
        }
        if ($msg === "unknown_doc_type") {
            return Translator::t("Unknown document type") . " (" . (int)($result["doc_type"] ?? 0) . ")";
        }
        if ($msg === "stores_must_differ") {
            return Translator::t("Stores must be different");
        }
        if ($msg === "stores_required") {
            return Translator::t("Both stores must be selected");
        }
        return $msg !== "" ? $msg : ("Exit with " . ($result["status"] ?? "?"));
    }
}
