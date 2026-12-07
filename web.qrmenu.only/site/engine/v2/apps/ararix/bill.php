<?php
# Guest asks for the table bill. Does not print paper and does not take payment.
# POST /engine/v2/ararix/bill/request

require_once __DIR__ . "/../../worker/db.php";
require_once __DIR__ . "/guestkey.php";
require_once __DIR__ . "/guest-session.php";

class Bill extends Db
{
    public function auth()
    {
        guest_require_table_key($this);
        return true;
    }

    public function Request($params)
    {
        $mode = strtolower(trim((string)($params->mode ?? "one")));
        if ($mode === "") {
            $mode = "one";
        }
        $bySeat = $mode === "by_seat" || $mode === "seat" || $mode === "per_seat";
        if (!$bySeat && $mode !== "one") {
            guest_fail(400, "VALIDATION_FAILED", "mode must be one or by_seat");
        }

        $keyRow = guest_require_table_key($this);
        $table = $keyRow["table"];
        $tableId = (int)$table["f_id"];
        $headerId = guest_open_header_id($this, $tableId);
        if ($headerId === null) {
            guest_fail(409, "NO_ORDERS", "There is no open order on this table");
        }
        $payload = guest_session_payload($this, $headerId, Translator::$locale ?? "hy");
        if (!$payload || (int)$payload["state"] !== 1 || !guest_session_has_items($payload)) {
            guest_fail(409, "NO_ORDERS", "There is no open order on this table");
        }

        $guestNo = null;
        $alreadyClosed = false;
        if ($bySeat) {
            if (empty($payload["guests_split"])) {
                guest_fail(422, "SEAT_UNSUPPORTED", "Order lines have no seat. The bill is one for the table.", [
                    "seat_supported" => false,
                ]);
            }
            $guestNo = guest_request_seat($params);
            if ($guestNo === null) {
                guest_fail(422, "GUEST_REQUIRED", "guest is required to close one guest bill");
            }
            $bucket = null;
            foreach ($payload["guests"] as $guest) {
                if ((int)($guest["no"] ?? 0) === $guestNo) {
                    $bucket = $guest;
                    break;
                }
            }
            $hasItems = is_array($bucket) && !empty($bucket["items"]);
            $alreadyClosed = is_array($bucket) && !empty($bucket["bill_closed"]);
            if (!$hasItems && !$alreadyClosed) {
                guest_fail(409, "NO_ORDERS", "This guest has no dishes", [
                    "guest" => $guestNo,
                ]);
            }
            if (!$alreadyClosed) {
                guest_store_seats($this, $headerId, true, $guestNo);
                $payload = guest_session_payload($this, $headerId, Translator::$locale ?? "hy");
                if (!$payload) {
                    guest_fail(409, "NO_ORDERS", "There is no open order on this table");
                }
            }
        }

        $signal = guest_signal_open($this, $tableId, $headerId, "bill");
        unset($payload["date_open"], $payload["time_open"], $payload["date_close"], $payload["time_close"]);

        $this->result["payment_status"] = guest_payment_status($payload);
        $this->result["already_requested"] = !empty($signal["already_open"]);
        $this->result["mode"] = $bySeat ? "by_seat" : "one";
        $this->result["seat_supported"] = !empty($payload["guests_split"]);
        if ($bySeat) {
            $this->result["guest"] = $guestNo;
            $this->result["bill_closed"] = true;
            $this->result["already_closed"] = $alreadyClosed;
        }
        $this->result["table"] = $payload["table"];
        $this->result["hall"] = $payload["hall"];
        $this->result["call"] = [
            "f_id" => $signal["f_id"],
            "type" => "bill",
            "state" => "open",
            "created_at" => $signal["created_at"],
        ];
        $this->result["session"] = $payload;
        $this->echoResult();
    }
}
