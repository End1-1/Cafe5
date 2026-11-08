<?php
# Guest calls the waiter from the booklet. Separate from the order.
# POST /engine/v2/ararix/table/call-waiter

require_once __DIR__ . "/../../worker/db.php";
require_once __DIR__ . "/guestkey.php";
require_once __DIR__ . "/guest-session.php";

class Table extends Db
{
    public function auth()
    {
        guest_require_table_key($this);
        return true;
    }

    public function CallWaiter($params)
    {
        $type = strtolower(trim((string)($params->type ?? "waiter")));
        if ($type === "") {
            $type = "waiter";
        }
        if (!in_array($type, ["waiter", "bill", "assistance"], true)) {
            guest_fail(400, "VALIDATION_FAILED", "type must be waiter, bill, or assistance");
        }

        $keyRow = guest_require_table_key($this);
        $table = $keyRow["table"];
        $tableId = (int)$table["f_id"];
        $headerId = guest_open_header_id($this, $tableId);
        if ($type === "bill") {
            if ($headerId === null) {
                guest_fail(409, "NO_ORDERS", "There is no open order on this table");
            }
            $payload = guest_session_payload($this, $headerId, Translator::$locale ?? "hy");
            if (!$payload || !guest_session_has_items($payload)) {
                guest_fail(409, "NO_ORDERS", "There is no open order on this table");
            }
        }

        $signal = guest_signal_open($this, $tableId, (string)($headerId ?? ""), $type);
        $this->result["call"] = [
            "f_id" => $signal["f_id"],
            "type" => $type,
            "state" => "open",
            "created_at" => $signal["created_at"],
            "already_open" => !empty($signal["already_open"]),
        ];
        $this->result["table"] = [
            "f_id" => $tableId,
            "f_name" => (string)($table["f_name"] ?? ""),
        ];
        $this->result["hall"] = [
            "f_id" => (int)($table["f_hall"] ?? 0),
            "f_name" => (string)($table["f_hall_name"] ?? ""),
        ];
        $this->result["session_id"] = $headerId;
        $this->echoResult();
    }
}
