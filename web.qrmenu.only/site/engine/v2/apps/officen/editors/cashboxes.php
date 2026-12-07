<?php
# © 2026 , Kudryashov Vasili

class CashBoxes
{
    private Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $sql = <<<SQL
        SELECT c.f_id,
               COALESCE(c.f_name, '') AS f_name,
               COALESCE(cur.f_name, cur.f_short, '') AS f_currency_name,
               COALESCE(c.f_is_cash, 0) AS f_is_cash,
               COALESCE(c.f_waiter, 1) AS f_waiter,
               COALESCE(c.f_fiscal_tender, 0) AS f_fiscal_tender,
               COALESCE(c.f_queue, 0) AS f_queue
        FROM cash_box c
        LEFT JOIN e_currency cur ON cur.f_id = COALESCE(c.f_currency_id, 1)
        ORDER BY c.f_id
        SQL;

        require_once __DIR__ . '/../../worker/cash-ops-helper.php';
        $raw = $this->db->select($sql)->fetch_all(MYSQLI_ASSOC);
        $rows = [];
        $waiterById = [];
        $isCashById = [];
        $fiscalById = [];
        $queueById = [];
        foreach ($raw as $r) {
            $id = (int)$r['f_id'];
            $isCash = (int)$r['f_is_cash'] !== 0 || $id === PAYMENT_TYPE_CASH;
            $waiterById[(string)$id] = (int)$r['f_waiter'] !== 0 ? 1 : 0;
            $isCashById[(string)$id] = $isCash ? 1 : 0;
            $fiscalById[(string)$id] = (int)($r['f_fiscal_tender'] ?? 0);
            $queueById[(string)$id] = max(0, (int)($r['f_queue'] ?? 0));
            $rows[] = [
                $id,
                payment_type_name($this->db, $id),
                (string)$r['f_currency_name'],
                $isCash ? Translator::t('Cash') : Translator::t('Cashless'),
            ];
        }

        return [
            'rows' => $rows,
            'waiter_by_id' => $waiterById,
            'is_cash_by_id' => $isCashById,
            'fiscal_tender_by_id' => $fiscalById,
            'queue_by_id' => (object)$queueById,
            'toolbar' => ['new' => true, 'delete' => true, 'reload' => true],
            'headers' => [
                Translator::t('Code'),
                Translator::t('Name'),
                Translator::t('Currency'),
                Translator::t('Cash or cashless'),
            ],
        ];
    }

    public function GetItem($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            return [
                'title' => Translator::t('Cashbox'),
                'row' => $this->emptyRow(),
            ];
        }

        $row = $this->rowById($id);
        if ($row === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }

        return [
            'title' => Translator::t('Cashbox'),
            'row' => $row,
        ];
    }

    public function save($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        $name = trim((string)($params->f_name ?? ''));
        if ($name === '') {
            dieWithCode(Translator::t('Name is required'));
        }
        if (mb_strlen($name) > 255) {
            dieWithCode(Translator::t('Name is too long'));
        }

        $currencyId = (int)($params->f_currency_id ?? 0);
        if ($currencyId <= 0) {
            dieWithCode(Translator::t('Currency is required'));
        }
        $currency = $this->db->select(
            'SELECT f_id FROM e_currency WHERE f_id = ?',
            'i',
            [$currencyId]
        )->fetch_assoc();
        if (!$currency) {
            dieWithCode(Translator::t('Currency not found'));
        }

        require_once __DIR__ . '/../../worker/dict-payment.php';
        $flags = $this->flagsFromParams($params, $id);
        if ($id <= 0) {
            $id = (int)$this->db->insert('cash_box', [
                'f_name' => $name,
                'f_currency_id' => $currencyId,
                'f_waiter' => $flags['f_waiter'],
                'f_require_partner' => $flags['f_require_partner'],
                'f_show_in_cashbox' => $flags['f_show_in_cashbox'],
                'f_is_cash' => $flags['f_is_cash'],
                'f_fiscal_tender' => $flags['f_fiscal_tender'],
                'f_queue' => $flags['f_queue'],
            ]);
        } else {
            if ($this->rowById($id) === null) {
                dieWithCode(Translator::t('Record not found'), 404);
            }
            $this->assertCashFlagChange($id, $flags['f_is_cash']);
            $this->db->update('cash_box', [
                'f_name' => $name,
                'f_currency_id' => $currencyId,
                'f_waiter' => $flags['f_waiter'],
                'f_require_partner' => $flags['f_require_partner'],
                'f_show_in_cashbox' => $flags['f_show_in_cashbox'],
                'f_is_cash' => $flags['f_is_cash'],
                'f_fiscal_tender' => $flags['f_fiscal_tender'],
                'f_queue' => $flags['f_queue'],
            ], $id);
        }

        return [
            'f_id' => $id,
            'row' => $this->rowById($id),
        ];
    }

    public function delete($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        if ($id <= 0) {
            dieWithCode(Translator::t('Id is required'));
        }

        if ($this->rowById($id) === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }
        $payment = require __DIR__ . '/../../worker/dict-payment.php';
        if (in_array($id, array_map('intval', $payment['editable']), true)) {
            dieWithCode(Translator::t('Payment method cannot be deleted'));
        }
        $used = $this->db->select(
            'SELECT f_id FROM cash_operations WHERE f_cashbox_id = ? LIMIT 1',
            'i',
            [$id]
        )->fetch_assoc();
        if ($used) {
            dieWithCode(Translator::t('Payment method already has operations'));
        }
        $session = $this->db->select(
            'SELECT f_id FROM cash_session WHERE f_cashbox_id = ? LIMIT 1',
            'i',
            [$id]
        )->fetch_assoc();
        if ($session) {
            dieWithCode(Translator::t('Payment method already has operations'));
        }
        $this->db->delete('cash_box', $id);

        return [
            'message' => Translator::t('Deleted'),
        ];
    }

    private function emptyRow(): array
    {
        require_once __DIR__ . '/../../worker/dict-payment.php';
        $currency = $this->db->select(
            'SELECT f_id, COALESCE(f_name, f_short, \'\') AS f_name FROM e_currency ORDER BY f_id LIMIT 1'
        )->fetch_assoc();

        return [
            'f_id' => 0,
            'f_name' => '',
            'f_currency_id' => (int)($currency['f_id'] ?? 1),
            'f_currency_name' => (string)($currency['f_name'] ?? ''),
            'f_payment_type_id' => PAYMENT_TYPE_CASH,
            'f_payment_types' => $this->paymentTypeOptions(),
            'f_waiter' => 1,
            'f_is_cash' => 1,
            'f_require_partner' => 0,
            'f_show_in_cashbox' => 1,
            'f_can_show_in_cashbox' => 1,
            'f_fiscal_tender' => 1,
            'f_queue' => 0,
        ];
    }

    /** @return array{f_waiter:int,f_is_cash:int,f_require_partner:int,f_show_in_cashbox:int} */
    private function flagsFromParams($params, int $id): array
    {
        require_once __DIR__ . '/../../worker/cash-ops-helper.php';
        $isCash = !empty($params->f_is_cash) ? 1 : 0;
        $showInCashbox = !empty($params->f_show_in_cashbox) ? 1 : 0;
        if ($id === PAYMENT_TYPE_CASH) {
            $isCash = 1;
            $showInCashbox = 1;
        } elseif ($showInCashbox && !cash_ops_balance_type($id) && $id > 0 && $id <= PAYMENT_TYPE_BANK3) {
            $showInCashbox = 0;
        }
        $fiscal = (int)($params->f_fiscal_tender ?? 0);
        if (!in_array($fiscal, [0, PAYMENT_TYPE_CASH, PAYMENT_TYPE_CARD, PAYMENT_TYPE_IDRAM, PAYMENT_TELCELL, PAYMENT_PREPAID], true)) {
            $fiscal = 0;
        }
        if ($isCash) {
            $fiscal = PAYMENT_TYPE_CASH;
        }
        return [
            'f_waiter' => !isset($params->f_waiter) || !empty($params->f_waiter) ? 1 : 0,
            'f_is_cash' => $isCash,
            'f_require_partner' => !empty($params->f_require_partner) ? 1 : 0,
            'f_show_in_cashbox' => $showInCashbox,
            'f_fiscal_tender' => $fiscal,
            'f_queue' => max(0, (int)($params->f_queue ?? 0)),
        ];
    }

    private function assertCashFlagChange(int $id, int $isCash): void
    {
        $current = (int)($this->rowById($id)['f_is_cash'] ?? 0);
        if ($current === $isCash) {
            return;
        }
        $used = $this->db->select(
            'SELECT f_id FROM cash_operations WHERE f_cashbox_id = ? LIMIT 1',
            'i',
            [$id]
        )->fetch_assoc();
        if ($used) {
            dieWithCode(Translator::t('Payment method already has operations'));
        }
    }

    private function rowById(int $id): ?array
    {
        require_once __DIR__ . '/../../worker/dict-payment.php';
        $row = $this->db->select(
            'SELECT c.f_id, c.f_name, COALESCE(c.f_currency_id, 1) AS f_currency_id,
                    c.f_id AS f_payment_type_id,
                    COALESCE(c.f_waiter, 1) AS f_waiter,
                    COALESCE(c.f_is_cash, 0) AS f_is_cash,
                    COALESCE(c.f_require_partner, 0) AS f_require_partner,
                    COALESCE(c.f_show_in_cashbox, 0) AS f_show_in_cashbox,
                    COALESCE(c.f_fiscal_tender, 0) AS f_fiscal_tender,
                    COALESCE(c.f_queue, 0) AS f_queue,
                    COALESCE(cur.f_name, cur.f_short, \'\') AS f_currency_name
             FROM cash_box c
             LEFT JOIN e_currency cur ON cur.f_id = COALESCE(c.f_currency_id, 1)
             WHERE c.f_id = ?',
            'i',
            [$id]
        )->fetch_assoc();

        if ($row === null) {
            return null;
        }

        $row['f_id'] = (int)$row['f_id'];
        $row['f_name'] = (string)($row['f_name'] ?? '');
        $row['f_currency_id'] = (int)$row['f_currency_id'];
        $row['f_currency_name'] = (string)($row['f_currency_name'] ?? '');
        $row['f_payment_type_id'] = (int)($row['f_payment_type_id'] ?? PAYMENT_TYPE_CASH);
        $row['f_payment_types'] = $this->paymentTypeOptions();
        $row['f_waiter'] = (int)($row['f_waiter'] ?? 1) !== 0 ? 1 : 0;
        $row['f_is_cash'] = (int)($row['f_is_cash'] ?? 0) !== 0 || (int)$row['f_id'] === PAYMENT_TYPE_CASH ? 1 : 0;
        $row['f_require_partner'] = (int)($row['f_require_partner'] ?? 0) !== 0 ? 1 : 0;
        $row['f_show_in_cashbox'] = (int)($row['f_show_in_cashbox'] ?? 0) !== 0 || (int)$row['f_id'] === PAYMENT_TYPE_CASH ? 1 : 0;
        $fiscal = (int)($row['f_fiscal_tender'] ?? 0);
        if ((int)$row['f_is_cash'] === 1) {
            $fiscal = PAYMENT_TYPE_CASH;
        }
        $row['f_fiscal_tender'] = $fiscal;
        $row['f_queue'] = max(0, (int)($row['f_queue'] ?? 0));
        require_once __DIR__ . '/../../worker/cash-ops-helper.php';
        $row['f_can_show_in_cashbox'] = (int)$row['f_id'] === PAYMENT_TYPE_CASH || cash_ops_balance_type((int)$row['f_id']) || (int)$row['f_id'] > PAYMENT_TYPE_BANK3 ? 1 : 0;

        return $row;
    }

    /** @return list<array{f_id:int,f_name:string}> */
    private function paymentTypeOptions(): array
    {
        require_once __DIR__ . '/../../worker/cash-ops-helper.php';
        $payment = require __DIR__ . '/../../worker/dict-payment.php';
        $out = [];
        foreach ($payment['editable'] as $pt) {
            $pt = (int)$pt;
            $out[] = [
                'f_id' => $pt,
                'f_name' => payment_type_name($this->db, $pt),
                'f_is_cash' => payment_type_is_cash($this->db, $pt) ? 1 : 0,
            ];
        }
        return $out;
    }
}
