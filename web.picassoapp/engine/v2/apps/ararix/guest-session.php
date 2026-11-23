<?php
# Open table order as one guest sitting.
# Each booklet submission is a round (guest_order_round) inside that o_header.

require_once __DIR__ . "/guest-error.php";
require_once __DIR__ . "/../../worker/uuid.php";

function guest_table_exists($db, string $table): bool
{
    static $cache = [];
    if (array_key_exists($table, $cache)) {
        return $cache[$table];
    }
    $row = $db->select(
        "SELECT COUNT(*) AS c
         FROM information_schema.TABLES
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?",
        "s",
        [$table]
    )->fetch_assoc();
    $cache[$table] = ((int)($row["c"] ?? 0)) > 0;
    return $cache[$table];
}

function guest_decode_line($raw): array
{
    if (is_array($raw)) {
        return $raw;
    }
    if (!is_string($raw) || trim($raw) === "") {
        return [];
    }
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

/** Seat number on a line. 1..30, or 0 when the line has no guest. */
function guest_seat_max(): int
{
    return 30;
}

function guest_line_guest_no(array $lineData): int
{
    $n = (int)($lineData["f_guest_no"] ?? 0);
    return $n > 0 ? $n : 0;
}

/**
 * Optional seat from the booklet request.
 * Absent / null / "" means the caller did not choose a guest.
 * f_guests_count on the header is the statistical headcount and is not this number.
 */
function guest_request_seat($params): ?int
{
    if (!is_object($params)) {
        return null;
    }
    $has = false;
    $raw = null;
    if (property_exists($params, "guest")) {
        $has = true;
        $raw = $params->guest;
    } elseif (property_exists($params, "f_guest_no")) {
        $has = true;
        $raw = $params->f_guest_no;
    }
    if (!$has || $raw === null || $raw === "") {
        return null;
    }
    $max = guest_seat_max();
    if (is_string($raw)) {
        $raw = trim($raw);
        if (!preg_match('/^[0-9]+$/', $raw)) {
            guest_fail(422, "VALIDATION_FAILED", "guest must be an integer from 1 to " . $max);
        }
        $raw = (int)$raw;
    } elseif (is_float($raw)) {
        if (abs($raw - floor($raw)) > 0.00001) {
            guest_fail(422, "VALIDATION_FAILED", "guest must be an integer from 1 to " . $max);
        }
        $raw = (int)$raw;
    }
    if (!is_int($raw) || $raw < 1 || $raw > $max) {
        guest_fail(422, "VALIDATION_FAILED", "guest must be an integer from 1 to " . $max);
    }
    return $raw;
}

function guest_header_data($db, string $headerId): array
{
    $row = $db->select(
        "SELECT f_data FROM o_header WHERE f_id = ? LIMIT 1",
        "s",
        [$headerId]
    )->fetch_assoc();
    if (!$row) {
        return [];
    }
    return guest_decode_line($row["f_data"] ?? null);
}

/** null = this order has not chosen a mode yet. */
function guest_seats_split_flag(array $data): ?bool
{
    $seats = $data["f_guest_seats"] ?? null;
    if (!is_array($seats) || !array_key_exists("split", $seats)) {
        return null;
    }
    return (int)$seats["split"] === 1;
}

/** @return array<int,int> */
function guest_seats_closed(array $data): array
{
    $seats = $data["f_guest_seats"] ?? null;
    if (!is_array($seats)) {
        return [];
    }
    $closed = [];
    foreach ($seats["closed"] ?? [] as $n) {
        $n = (int)$n;
        if ($n > 0) {
            $closed[$n] = $n;
        }
    }
    $list = array_values($closed);
    sort($list);
    return $list;
}

/** @return array{numbered:bool,plain:bool} */
function guest_seat_lines_summary($db, string $headerId): array
{
    $rows = $db->select(
        "SELECT f_data
         FROM o_goods
         WHERE f_header = ?
           AND f_state = 1
           AND (f_parent IS NULL OR f_parent = '')",
        "s",
        [$headerId]
    )->fetch_all(MYSQLI_ASSOC);
    $numbered = false;
    $plain = false;
    foreach ($rows as $row) {
        if (guest_line_guest_no(guest_decode_line($row["f_data"] ?? null)) > 0) {
            $numbered = true;
        } else {
            $plain = true;
        }
    }
    return ["numbered" => $numbered, "plain" => $plain];
}

/**
 * Split mode is fixed by the first lines.
 * An order that already has lines without a seat cannot be split from the booklet.
 * A guest who closed their own bill cannot add more dishes.
 *
 * @return bool whether the order is (or will be) split by guests
 */
function guest_assert_seat($db, ?string $headerId, ?int $guestNo, bool $requireWhenSplit): bool
{
    if ($headerId === null || $headerId === "") {
        return $guestNo !== null;
    }
    $data = guest_header_data($db, $headerId);
    $summary = guest_seat_lines_summary($db, $headerId);
    $split = guest_seats_split_flag($data);
    if ($split === null) {
        if ($summary["numbered"]) {
            $split = true;
        } elseif ($summary["plain"]) {
            $split = false;
        } else {
            $split = $guestNo !== null;
        }
    }
    if ($split) {
        if ($guestNo === null) {
            if ($requireWhenSplit) {
                guest_fail(422, "GUEST_REQUIRED", "guest is required because this order is split by guests");
            }
            return true;
        }
        if (in_array($guestNo, guest_seats_closed($data), true)) {
            guest_fail(409, "GUEST_BILL_CLOSED", "This guest already closed the bill", [
                "guest" => $guestNo,
            ]);
        }
        return true;
    }
    if ($guestNo !== null) {
        guest_fail(409, "GUEST_SPLIT_LOCKED", "This order is not split by guests. Only the waiter can split it.", [
            "guest" => $guestNo,
        ]);
    }
    return false;
}

/**
 * Waiter may enable split on a locked (plain) order and keep older lines as guest 0.
 * Closed seats still reject new dishes.
 *
 * @return bool whether the order is (or will be) split by guests
 */
function guest_assert_seat_staff($db, ?string $headerId, ?int $guestNo): bool
{
    if ($headerId === null || $headerId === "") {
        return $guestNo !== null;
    }
    $data = guest_header_data($db, $headerId);
    $summary = guest_seat_lines_summary($db, $headerId);
    $split = guest_seats_split_flag($data);
    if ($split === null) {
        if ($summary["numbered"]) {
            $split = true;
        } elseif ($summary["plain"] && $guestNo === null) {
            $split = false;
        } else {
            $split = $guestNo !== null;
        }
    }
    if ($split) {
        if ($guestNo !== null && in_array($guestNo, guest_seats_closed($data), true)) {
            dieWithCode(Translator::t("This guest already closed the bill"));
        }
        // Split order: waiter may still add without a seat (shared bucket guest 0).
        return true;
    }
    // Not split yet: waiter passing a seat enables split (existing plain lines stay guest 0).
    return $guestNo !== null;
}

/** Remember split mode and, when $closeGuest is set, that this seat finished ordering. */
function guest_store_seats($db, string $headerId, bool $split, ?int $closeGuest = null): void
{
    $data = guest_header_data($db, $headerId);
    $seats = $data["f_guest_seats"] ?? null;
    if (!is_array($seats)) {
        $seats = [];
    }
    $seats["split"] = $split ? 1 : 0;
    $closed = [];
    foreach ($seats["closed"] ?? [] as $n) {
        $n = (int)$n;
        if ($n > 0) {
            $closed[$n] = $n;
        }
    }
    if ($closeGuest !== null && $closeGuest > 0) {
        $closed[$closeGuest] = $closeGuest;
    }
    $list = array_values($closed);
    sort($list);
    $seats["closed"] = $list;
    $data["f_guest_seats"] = $seats;
    $db->update("o_header", [
        "f_data" => json_encode($data, JSON_UNESCAPED_UNICODE),
    ], $headerId);
}

function guest_order_state_code(int $state): string
{
    switch ($state) {
        case 1:
            return "in_progress";
        case 2:
            return "closed";
        case 3:
            return "cancelled";
        case 5:
            return "preorder";
        default:
            return "unknown";
    }
}

function guest_order_state_name(int $state): string
{
    switch ($state) {
        case 1:
            return Translator::t("In progress");
        case 2:
            return Translator::t("Closed");
        case 3:
            return Translator::t("Cancelled");
        case 5:
            return Translator::t("Preorder");
        default:
            return Translator::t("Unknown");
    }
}

function guest_kitchen_code(int $status): string
{
    switch ($status) {
        case 1:
            return "accepted";
        case 2:
            return "cooking";
        case 3:
            return "ready";
        case 4:
            return "served";
        default:
            return "pending";
    }
}

function guest_kitchen_name(int $status): string
{
    switch ($status) {
        case 1:
            return Translator::t("Accepted");
        case 2:
            return Translator::t("Cooking");
        case 3:
            return Translator::t("Ready");
        case 4:
            return Translator::t("Served");
        default:
            return Translator::t("Pending");
    }
}

/** Earliest kitchen status among the lines. Empty list is pending. */
function guest_kitchen_aggregate(array $statuses): int
{
    if ($statuses === []) {
        return 0;
    }
    $min = null;
    foreach ($statuses as $status) {
        $status = (int)$status;
        $min = $min === null ? $status : min($min, $status);
    }
    return (int)$min;
}

function guest_open_header_id($db, int $tableId): ?string
{
    $row = $db->select(
        "SELECT f_id
         FROM o_header
         WHERE f_table = ? AND f_state = 1
         ORDER BY f_datecash ASC,
                  JSON_UNQUOTE(JSON_EXTRACT(f_data, '$.f_time_open')) ASC
         LIMIT 1",
        "i",
        [$tableId]
    )->fetch_assoc();
    $id = trim((string)($row["f_id"] ?? ""));
    return $id === "" ? null : $id;
}

function guest_round_by_token($db, string $token): ?array
{
    if (!guest_table_exists($db, "guest_order_round")) {
        return null;
    }
    $row = $db->select(
        "SELECT f_id, f_header, f_table_id, f_seq, f_public_token, f_appended, f_created
         FROM guest_order_round
         WHERE f_public_token = ?
         LIMIT 1",
        "s",
        [$token]
    )->fetch_assoc();
    return $row ?: null;
}

/**
 * Sitting = open (or any) o_header, rounds = booklet submissions, staff = lines without a round.
 *
 * @return array<string,mixed>|null
 */
function guest_session_payload($db, string $headerId, ?string $locale = null): ?array
{
    $header = $db->select(
        "SELECT oh.f_id, oh.f_state, oh.f_prefix, oh.f_table, oh.f_hall, oh.f_amounttotal, oh.f_data,
                oh.f_datecash, oh.f_timeclose,
                h.f_name AS f_hall_name, t.f_name AS f_table_name
         FROM o_header oh
         LEFT JOIN h_tables t ON t.f_id = oh.f_table
         LEFT JOIN h_halls h ON h.f_id = t.f_hall
         WHERE oh.f_id = ?
         LIMIT 1",
        "s",
        [$headerId]
    )->fetch_assoc();
    if (!$header) {
        return null;
    }

    $data = guest_decode_line($header["f_data"] ?? null);
    $locale = strtolower(trim((string)$locale));
    if (!in_array($locale, ["hy", "ru"], true)) {
        $locale = "hy";
    }

    $rows = $db->select(
        "SELECT og.f_goods, og.f_qty, og.f_price, og.f_total, og.f_data,
                COALESCE(NULLIF(TRIM(gdtr.f_name), ''), g.f_name) AS f_name,
                COALESCE(ogp.f_status, 0) AS f_process_status
         FROM o_goods og
         LEFT JOIN c_goods g ON g.f_id = og.f_goods
         LEFT JOIN c_goods_tr gdtr ON gdtr.f_goods_id = g.f_id AND gdtr.f_lang = ?
         LEFT JOIN o_goods_process ogp ON ogp.f_id = og.f_id
         WHERE og.f_header = ?
           AND og.f_state = 1
           AND (og.f_parent IS NULL OR og.f_parent = '')
         ORDER BY og.f_row",
        "ss",
        [$locale, $headerId]
    )->fetch_all(MYSQLI_ASSOC);

    $rounds = [];
    if (guest_table_exists($db, "guest_order_round")) {
        $roundRows = $db->select(
            "SELECT f_id, f_seq, f_public_token, f_appended, f_created
             FROM guest_order_round
             WHERE f_header = ?
             ORDER BY f_seq",
            "s",
            [$headerId]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($roundRows as $round) {
            $rounds[(string)$round["f_id"]] = $round;
        }
    }

    $grouped = [];
    $staff = [];
    foreach ($rows as $row) {
        $lineData = guest_decode_line($row["f_data"] ?? null);
        $roundId = trim((string)($lineData["f_guest_round_id"] ?? ""));
        $item = guest_public_item($row, $lineData);
        if ($roundId !== "" && isset($rounds[$roundId])) {
            $grouped[$roundId][] = $item;
        } else {
            $staff[] = $item;
        }
    }

    $dateOpen = trim((string)($data["f_date_open"] ?? ""));
    $timeOpen = trim((string)($data["f_time_open"] ?? ""));
    $openedAt = trim($dateOpen . ($timeOpen !== "" ? " " . $timeOpen : ""));
    $orders = [];
    if ($staff !== []) {
        $orders[] = guest_public_order_group(0, "staff", null, null, false, $openedAt, $staff);
    }
    foreach ($rounds as $roundId => $round) {
        $orders[] = guest_public_order_group(
            (int)$round["f_seq"],
            "guest",
            $roundId,
            (string)$round["f_public_token"],
            (int)($round["f_appended"] ?? 0) === 1,
            (string)($round["f_created"] ?? ""),
            $grouped[$roundId] ?? []
        );
    }

    $total = round((float)($header["f_amounttotal"] ?? 0), 2);
    $paid = round((float)($data["f_amount_paid"] ?? 0), 2);
    $state = (int)($header["f_state"] ?? 0);
    $guestRounds = 0;
    foreach ($orders as $order) {
        if (($order["source"] ?? "") === "guest") {
            $guestRounds++;
        }
    }
    $seatView = guest_public_seats($data, $orders);

    return [
        "f_id" => (string)$header["f_id"],
        "number" => (string)($header["f_prefix"] ?? ""),
        "state" => $state,
        "state_code" => guest_order_state_code($state),
        "state_name" => guest_order_state_name($state),
        "opened_at" => $openedAt,
        "date_open" => $dateOpen,
        "time_open" => $timeOpen,
        "date_close" => (string)($data["f_date_close"] ?? ""),
        "time_close" => (string)($data["f_time_close"] ?? ""),
        "table" => [
            "f_id" => (int)($header["f_table"] ?? 0),
            "f_name" => (string)($header["f_table_name"] ?? ""),
        ],
        "hall" => [
            "f_id" => (int)($header["f_hall"] ?? 0),
            "f_name" => (string)($header["f_hall_name"] ?? ""),
        ],
        "amount_total" => $total,
        "amount_subtotal" => round((float)($data["f_sub_total"] ?? 0), 2),
        "amount_service" => round((float)($data["f_service_amount"] ?? 0), 2),
        "amount_discount" => round((float)($data["f_discount_amount"] ?? 0), 2),
        "amount_paid" => $paid,
        "amount_due" => round(max(0, $total - $paid), 2),
        "precheck" => (int)($data["f_precheck"] ?? 0) > 0,
        "orders_count" => $guestRounds,
        "orders" => $orders,
        "guests_split" => $seatView["split"],
        "guests" => $seatView["guests"],
    ];
}

function guest_payment_status(array $payload): string
{
    $due = (float)($payload["amount_due"] ?? 0);
    $paid = (float)($payload["amount_paid"] ?? 0);
    $total = (float)($payload["amount_total"] ?? 0);
    if ($due <= 0.009 && ($total > 0.009 || $paid > 0.009)) {
        return "paid";
    }
    if ($paid > 0.009) {
        return "partial";
    }
    return "unpaid";
}

function guest_session_has_items(array $payload): bool
{
    foreach ($payload["orders"] ?? [] as $order) {
        if (!empty($order["items"])) {
            return true;
        }
    }
    return (float)($payload["amount_total"] ?? 0) > 0.009;
}

/** waiter | bill | assistance. One open row per table and kind. */
function guest_signal_open($db, int $tableId, string $headerId, string $kind): array
{
    if (!guest_table_exists($db, "guest_table_signal")) {
        guest_fail(500, "VALIDATION_FAILED", "Database update is required");
    }
    $name = "guest_table_" . $tableId;
    $lock = $db->select("SELECT GET_LOCK(?, 15) AS lck", "s", [$name])->fetch_assoc();
    if ((int)($lock["lck"] ?? 0) !== 1) {
        guest_fail(409, "TABLE_BUSY", "Table is busy, try again");
    }
    try {
        $row = $db->select(
            "SELECT f_id, f_created
             FROM guest_table_signal
             WHERE f_table_id = ? AND f_kind = ? AND f_state = 1
             ORDER BY f_created DESC
             LIMIT 1",
            "is",
            [$tableId, $kind]
        )->fetch_assoc();
        if ($row) {
            return [
                "f_id" => (string)$row["f_id"],
                "created_at" => (string)$row["f_created"],
                "already_open" => true,
            ];
        }
        $id = uuid_v4();
        $db->insert("guest_table_signal", [
            "f_id" => $id,
            "f_table_id" => $tableId,
            "f_header" => $headerId,
            "f_kind" => $kind,
            "f_state" => 1,
        ]);
        $created = $db->select(
            "SELECT f_created FROM guest_table_signal WHERE f_id = ? LIMIT 1",
            "s",
            [$id]
        )->fetch_assoc();
        return [
            "f_id" => $id,
            "created_at" => (string)($created["f_created"] ?? ""),
            "already_open" => false,
        ];
    } finally {
        $db->select("SELECT RELEASE_LOCK(?) AS lck", "s", [$name]);
    }
}

function guest_signal_close($db, int $tableId, array $kinds): void
{
    if ($tableId <= 0 || $kinds === [] || !guest_table_exists($db, "guest_table_signal")) {
        return;
    }
    $marks = implode(",", array_fill(0, count($kinds), "?"));
    $db->select(
        "UPDATE guest_table_signal
         SET f_state = 2, f_closed = NOW()
         WHERE f_table_id = ? AND f_state = 1 AND f_kind IN ($marks)",
        "i" . str_repeat("s", count($kinds)),
        array_merge([$tableId], array_values($kinds)),
        true
    );
}

function guest_signal_label(string $kind): string
{
    switch ($kind) {
        case "bill":
            return "Հաշիվ";
        case "assistance":
            return "Օգնություն";
        default:
            return "Մատուցող";
    }
}

/** @return array<int,array{comment:string,signal:int,kinds:array<int,string>}> */
function guest_open_signal_map($db): array
{
    if (!guest_table_exists($db, "guest_table_signal")) {
        return [];
    }
    $rows = $db->select(
        "SELECT f_table_id, f_kind
         FROM guest_table_signal
         WHERE f_state = 1
         ORDER BY f_created"
    )->fetch_all(MYSQLI_ASSOC);
    $kindsByTable = [];
    foreach ($rows as $row) {
        $tableId = (int)($row["f_table_id"] ?? 0);
        $kind = (string)($row["f_kind"] ?? "");
        if ($tableId <= 0 || $kind === "") {
            continue;
        }
        $kindsByTable[$tableId][$kind] = $kind;
    }
    $order = ["bill", "waiter", "assistance"];
    $map = [];
    foreach ($kindsByTable as $tableId => $kinds) {
        $labels = [];
        $list = [];
        foreach ($order as $kind) {
            if (!isset($kinds[$kind])) {
                continue;
            }
            $list[] = $kind;
            $labels[] = guest_signal_label($kind);
        }
        $map[$tableId] = [
            "comment" => implode(" · ", $labels),
            "signal" => $list === [] ? 0 : 1,
            "kinds" => $list,
        ];
    }
    return $map;
}

function guest_public_item(array $row, array $lineData): array
{
    $packageName = trim((string)($lineData["f_package_name"] ?? ""));
    $goodsName = (string)($row["f_name"] ?? "");
    $packageId = (int)($lineData["f_package_id"] ?? 0);
    $status = (int)($row["f_process_status"] ?? 0);
    $modifiers = $lineData["f_modificators"] ?? [];
    if (!is_array($modifiers)) {
        $modifiers = [];
    }
    return [
        "f_dish" => $packageId > 0 ? $packageId : (int)($row["f_goods"] ?? 0),
        "f_goods" => (int)($row["f_goods"] ?? 0),
        "name" => $packageName !== "" ? $packageName : $goodsName,
        "f_name" => $goodsName,
        "qty" => (float)($row["f_qty"] ?? 0),
        "price" => (float)($row["f_price"] ?? 0),
        "total" => (float)($row["f_total"] ?? 0),
        "comment" => (string)($lineData["f_comment"] ?? ""),
        "f_modificators" => $modifiers,
        "f_package_id" => $packageId,
        "f_package_name" => $packageName,
        "kitchen_status" => $status,
        "kitchen_status_code" => guest_kitchen_code($status),
        "kitchen_status_name" => guest_kitchen_name($status),
        "guest" => guest_line_guest_no($lineData),
    ];
}

/**
 * guests_split follows f_guest_seats, then the lines.
 * f_guests_count is not used: it is only the statistical headcount.
 *
 * @return array{split:bool,guests:array<int,array<string,mixed>>}
 */
function guest_public_seats(array $headerData, array $orders): array
{
    $buckets = [];
    $numbered = false;
    foreach ($orders as $order) {
        foreach ($order["items"] ?? [] as $item) {
            $no = (int)($item["guest"] ?? 0);
            if ($no > 0) {
                $numbered = true;
            }
            if (!isset($buckets[$no])) {
                $buckets[$no] = ["amount" => 0.0, "items" => []];
            }
            $buckets[$no]["amount"] += (float)($item["total"] ?? 0);
            $buckets[$no]["items"][] = $item;
        }
    }
    $split = guest_seats_split_flag($headerData);
    if ($split === null) {
        $split = $numbered;
    }
    if (!$split) {
        return ["split" => false, "guests" => []];
    }
    $closed = guest_seats_closed($headerData);
    foreach ($closed as $no) {
        if (!isset($buckets[$no])) {
            $buckets[$no] = ["amount" => 0.0, "items" => []];
        }
    }
    ksort($buckets);
    $guests = [];
    foreach ($buckets as $no => $bucket) {
        $no = (int)$no;
        if ($no === 0 && $bucket["items"] === []) {
            continue;
        }
        $guests[] = [
            "no" => $no,
            "amount_total" => round((float)$bucket["amount"], 2),
            "bill_closed" => $no > 0 && in_array($no, $closed, true),
            "items" => $bucket["items"],
        ];
    }
    return ["split" => true, "guests" => $guests];
}

function guest_public_order_group(
    int $seq,
    string $source,
    ?string $roundId,
    ?string $token,
    bool $appended,
    string $createdAt,
    array $items
): array {
    $statuses = [];
    $amount = 0.0;
    foreach ($items as $item) {
        $statuses[] = (int)$item["kitchen_status"];
        $amount += (float)$item["total"];
    }
    $kitchen = guest_kitchen_aggregate($statuses);
    return [
        "seq" => $seq,
        "source" => $source,
        "f_round_id" => $roundId,
        "f_public_token" => $token,
        "appended" => $appended,
        "created_at" => $createdAt,
        "amount_total" => round($amount, 2),
        "kitchen_status" => $kitchen,
        "kitchen_status_code" => guest_kitchen_code($kitchen),
        "kitchen_status_name" => guest_kitchen_name($kitchen),
        "items" => $items,
    ];
}

/** Short bill block returned next to a create/replay. */
function guest_session_brief(array $payload): array
{
    return [
        "f_id" => $payload["f_id"],
        "number" => $payload["number"],
        "state" => $payload["state"],
        "state_code" => $payload["state_code"],
        "table" => $payload["table"],
        "hall" => $payload["hall"],
        "amount_total" => $payload["amount_total"],
        "amount_paid" => $payload["amount_paid"],
        "amount_due" => $payload["amount_due"],
        "orders_count" => (int)($payload["orders_count"] ?? 0),
        "guests_split" => !empty($payload["guests_split"]),
        "guests" => guest_session_guests_brief($payload),
    ];
}

/** Seat totals without repeating every line. */
function guest_session_guests_brief(array $payload): array
{
    $out = [];
    foreach ($payload["guests"] ?? [] as $guest) {
        if (!is_array($guest)) {
            continue;
        }
        $out[] = [
            "no" => (int)($guest["no"] ?? 0),
            "amount_total" => (float)($guest["amount_total"] ?? 0),
            "bill_closed" => !empty($guest["bill_closed"]),
        ];
    }
    return $out;
}

/** by-token body for one booklet round. */
function guest_round_status_order($db, array $round, ?string $locale): ?array
{
    $payload = guest_session_payload($db, (string)$round["f_header"], $locale);
    if (!$payload) {
        return null;
    }
    $found = null;
    foreach ($payload["orders"] as $order) {
        if (($order["f_round_id"] ?? "") === (string)$round["f_id"]) {
            $found = $order;
            break;
        }
    }
    if (!$found) {
        return null;
    }
    $items = [];
    foreach ($found["items"] as $item) {
        $items[] = [
            "f_dish" => (int)$item["f_dish"],
            "name" => (string)$item["name"],
            "qty" => (float)$item["qty"],
            "price" => (float)$item["price"],
            "total" => (float)$item["total"],
            "kitchen_status" => (int)$item["kitchen_status"],
            "kitchen_status_code" => (string)$item["kitchen_status_code"],
            "kitchen_status_name" => (string)$item["kitchen_status_name"],
            "guest" => (int)($item["guest"] ?? 0),
        ];
    }
    return [
        "token" => (string)$found["f_public_token"],
        "seq" => (int)$found["seq"],
        "f_round_id" => (string)$found["f_round_id"],
        "session_id" => (string)$payload["f_id"],
        "number" => (string)$payload["number"],
        "state" => (int)$payload["state"],
        "state_code" => (string)$payload["state_code"],
        "state_name" => (string)$payload["state_name"],
        "amount_total" => (float)$found["amount_total"],
        "session_amount_total" => (float)$payload["amount_total"],
        "session_amount_paid" => (float)$payload["amount_paid"],
        "session_amount_due" => (float)$payload["amount_due"],
        "hall_name" => (string)$payload["hall"]["f_name"],
        "table_name" => (string)$payload["table"]["f_name"],
        "date_open" => (string)$payload["date_open"],
        "time_open" => (string)$payload["time_open"],
        "date_close" => (string)$payload["date_close"],
        "time_close" => (string)$payload["time_close"],
        "kitchen_status" => (int)$found["kitchen_status"],
        "kitchen_status_code" => (string)$found["kitchen_status_code"],
        "kitchen_status_name" => (string)$found["kitchen_status_name"],
        "items" => $items,
    ];
}
