<?php
# © 2026 , Kudryashov Vasili
# Status of background jobs started by long endpoints (see worker/async-job.php).

require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../../worker/async-job.php";

class Jobs extends Auth
{
    public function status($params)
    {
        $id = (string)($params->id ?? "");
        if ($id === "") {
            dieWithCode(Translator::t("Job id is required"));
        }
        $row = $this->select(
            "select f_status, f_result, f_error, f_cancel from async_job where f_id=? and f_user=?",
            "si",
            [$id, $this->currentUserId()]
        )->fetch_assoc();
        if (!$row) {
            dieWithCode(Translator::t("Job not found"), 404);
        }
        $status = (int)$row["f_status"];
        $this->result["job_status"] = $status;
        $this->result["done"] = $status >= ASYNC_JOB_DONE;
        $this->result["cancelled"] = $status === ASYNC_JOB_CANCELLED;
        $this->result["cancel_requested"] = (int)($row["f_cancel"] ?? 0) === 1;
        if ($status === ASYNC_JOB_DONE || $status === ASYNC_JOB_CANCELLED) {
            $this->result["result"] = json_decode($row["f_result"] ?? "{}", true) ?: new stdClass();
        } elseif ($status === ASYNC_JOB_ERROR) {
            $this->result["error"] = (string)($row["f_error"] ?? "");
        } else {
            $prog = $this->select(
                "select f_stage, f_done, f_total, f_sub_done, f_sub_total from store_job_progress where f_id=?",
                "s",
                [$id]
            )->fetch_assoc();
            if ($prog) {
                $this->result["progress"] = [
                    "stage" => (string)$prog["f_stage"],
                    "done" => (int)$prog["f_done"],
                    "total" => (int)$prog["f_total"],
                    "sub_done" => (int)$prog["f_sub_done"],
                    "sub_total" => (int)$prog["f_sub_total"],
                ];
            }
        }
        $this->echoResult();
    }

    /** Soft-cancel: sets f_cancel=1; the worker stops between units and finishes as CANCELLED. */
    public function cancel($params)
    {
        $id = (string)($params->id ?? "");
        if ($id === "") {
            dieWithCode(Translator::t("Job id is required"));
        }
        if (!async_job_request_cancel($this, $id, $this->currentUserId())) {
            dieWithCode(Translator::t("Job not found"), 404);
        }
        $this->result["ok"] = true;
        $this->echoResult();
    }
}
