<?php
# Current sitting of the booklet table.
# POST /engine/v2/ararix/session/current
# POST /engine/v2/ararix/session/status
# GET  /engine/v2/ararix/session/current?key=<token>

require_once __DIR__ . "/../../worker/db.php";
require_once __DIR__ . "/guestkey.php";
require_once __DIR__ . "/guest-session.php";

class Session extends Db
{
    public function auth()
    {
        guest_require_table_key($this);
        return true;
    }

    public function Current($params)
    {
        unset($params);
        $keyRow = guest_require_table_key($this);
        $tableId = (int)$keyRow["table"]["f_id"];
        $headerId = guest_open_header_id($this, $tableId);
        $this->result["polling_hint_sec"] = 4;
        $this->result["webhook"] = false;
        if ($headerId === null) {
            $this->result["session"] = null;
            $this->echoResult();
            return;
        }
        $payload = guest_session_payload($this, $headerId, Translator::$locale ?? "hy");
        if ($payload && (int)$payload["state"] === 1) {
            unset($payload["date_open"], $payload["time_open"], $payload["date_close"], $payload["time_close"]);
            $this->result["session"] = $payload;
        } else {
            $this->result["session"] = null;
        }
        $this->echoResult();
    }

    public function Status($params)
    {
        $this->Current($params);
    }
}
