<?php
# © 2026 , Kudryashov Vasili

require_once __DIR__ . '/../../worker/cash-ops-helper.php';

/**
 * Payment methods live in cash_box. The code (f_id) is fixed; f_name is the custom display name.
 * Empty f_name falls back to the translated default name.
 * f_waiter: when 1, the type is shown/usable in Waiter; when 0 — hidden and blocked on the server.
 * f_require_partner: for transfers (Bank / Bank 2 / Bank 3), when 1 a partner must be selected. Default 1.
 * f_show_in_cashbox: show this type's balance next to cash in the cashbox (money types only). Default 0.
 * f_is_cash: 1 moves the drawer and is the only method used by shift close and cash collection. Default 0, type 1 is cash.
 */
class PaymentTypes
{
    private Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $payment = require __DIR__ . '/../../worker/dict-payment.php';
        $meta = $this->metaById();

        $rows = [];
        $waiterById = [];
        $partnerById = [];
        $cashboxById = [];
        foreach ($payment['editable'] as $pt) {
            $pt = (int)$pt;
            $default = Translator::t($payment['names'][$pt] ?? (string)$pt);
            $name = $meta[$pt]['f_name'] ?? '';
            $waiter = (int)($meta[$pt]['f_waiter'] ?? 1) !== 0 ? 1 : 0;
            $requirePartner = (int)($meta[$pt]['f_require_partner'] ?? 1) !== 0 ? 1 : 0;
            $showInCashbox = (int)($meta[$pt]['f_show_in_cashbox'] ?? 0) !== 0 ? 1 : 0;
            $isCash = (int)($meta[$pt]['f_is_cash'] ?? ($pt === PAYMENT_TYPE_CASH ? 1 : 0)) !== 0 ? 1 : 0;
            $waiterById[(string)$pt] = $waiter;
            $partnerById[(string)$pt] = $requirePartner;
            $cashboxById[(string)$pt] = $showInCashbox;
            $transfer = in_array($pt, [PAYMENT_TYPE_BANK, PAYMENT_TYPE_BANK2, PAYMENT_TYPE_BANK3], true);
            $balanceType = cash_ops_balance_type($pt);
            $rows[] = [
                $pt,
                $default,
                $name,
                $name !== '' ? $name : $default,
                $waiter ? Translator::t('Yes') : Translator::t('No'),
                $transfer ? ($requirePartner ? Translator::t('Yes') : Translator::t('No')) : '',
                $pt === PAYMENT_TYPE_CASH
                    ? Translator::t('Yes')
                    : ($balanceType ? ($showInCashbox ? Translator::t('Yes') : Translator::t('No')) : ''),
                $isCash ? Translator::t('Cash') : Translator::t('Cashless'),
            ];
        }

        return [
            'rows' => $rows,
            'waiter_by_id' => $waiterById,
            'partner_required_by_id' => $partnerById,
            'show_in_cashbox_by_id' => $cashboxById,
            'toolbar' => ['new' => false, 'delete' => false, 'reload' => true],
            'headers' => [
                Translator::t('Code'),
                Translator::t('Payment type'),
                Translator::t('Custom name'),
                Translator::t('Display name'),
                Translator::t('In Waiter'),
                Translator::t('Require partner'),
                Translator::t('Show in cashbox'),
                Translator::t('Cash or cashless'),
            ],
        ];
    }

    public function GetItem($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        $row = $this->rowById($id);
        if ($row === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }

        return [
            'title' => Translator::t('Payment type'),
            'row' => $row,
        ];
    }

    public function save($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        if ($this->rowById($id) === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }

        $name = trim((string)($params->f_name ?? ''));
        if (mb_strlen($name) > 64) {
            dieWithCode(Translator::t('Name is too long'));
        }

        $waiter = !empty($params->f_waiter) ? 1 : 0;
        $requirePartner = !isset($params->f_require_partner) || !empty($params->f_require_partner) ? 1 : 0;
        if ($id === PAYMENT_TYPE_CASH) {
            $showInCashbox = 1;
        } else {
            $showInCashbox = cash_ops_balance_type($id) && !empty($params->f_show_in_cashbox) ? 1 : 0;
        }
        $isCash = !empty($params->f_is_cash) ? 1 : 0;
        if ($id === PAYMENT_TYPE_CASH) {
            $isCash = 1;
        }
        $this->assertCashFlagChange($id, $isCash);
        $this->saveRow($id, $name === '' ? null : $name, $waiter, $requirePartner, $showInCashbox, $isCash);

        return [
            'f_id' => $id,
            'row' => $this->rowById($id),
        ];
    }

    /**
     * @return array<int, array{f_name: string, f_waiter: int, f_require_partner: int, f_show_in_cashbox: int, f_is_cash: int}>
     */
    private function metaById(): array
    {
        $this->ensureColumns();
        $rows = $this->db->select(
            "SELECT f_id, COALESCE(f_name, '') AS f_name, COALESCE(f_waiter, 1) AS f_waiter,
                    COALESCE(f_require_partner, 1) AS f_require_partner,
                    COALESCE(f_show_in_cashbox, 0) AS f_show_in_cashbox,
                    COALESCE(f_is_cash, 0) AS f_is_cash
             FROM cash_box"
        )->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $r) {
            $id = (int)$r['f_id'];
            $out[$id] = [
                'f_name' => trim((string)$r['f_name']),
                'f_waiter' => (int)$r['f_waiter'] !== 0 ? 1 : 0,
                'f_require_partner' => (int)$r['f_require_partner'] !== 0 ? 1 : 0,
                'f_show_in_cashbox' => (int)$r['f_show_in_cashbox'] !== 0 ? 1 : 0,
                'f_is_cash' => (int)$r['f_is_cash'] !== 0 || $id === PAYMENT_TYPE_CASH ? 1 : 0,
            ];
        }
        return $out;
    }

    private function saveRow(int $id, ?string $name, int $waiter, int $requirePartner, int $showInCashbox, int $isCash): void
    {
        $this->ensureColumns();
        $this->db->select(
            "INSERT INTO cash_box (f_id, f_name, f_waiter, f_require_partner, f_show_in_cashbox, f_is_cash) VALUES (?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE f_name = VALUES(f_name), f_waiter = VALUES(f_waiter),
                 f_require_partner = VALUES(f_require_partner), f_show_in_cashbox = VALUES(f_show_in_cashbox),
                 f_is_cash = VALUES(f_is_cash)",
            'isiiii',
            [$id, $name, $waiter, $requirePartner, $showInCashbox, $isCash],
            true
        );
    }

    private function assertCashFlagChange(int $id, int $isCash): void
    {
        $current = (int)($this->metaById()[$id]['f_is_cash'] ?? 0);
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
        $payment = require __DIR__ . '/../../worker/dict-payment.php';
        if (!in_array($id, array_map('intval', $payment['editable']), true)) {
            return null;
        }
        $meta = $this->metaById()[$id] ?? ['f_name' => '', 'f_waiter' => 1, 'f_require_partner' => 1, 'f_show_in_cashbox' => 0, 'f_is_cash' => $id === PAYMENT_TYPE_CASH ? 1 : 0];
        return [
            'f_id' => $id,
            'f_default_name' => Translator::t($payment['names'][$id] ?? (string)$id),
            'f_name' => $meta['f_name'],
            'f_waiter' => (int)$meta['f_waiter'],
            'f_require_partner' => (int)$meta['f_require_partner'],
            'f_show_in_cashbox' => (int)$meta['f_show_in_cashbox'],
            'f_is_cash' => (int)$meta['f_is_cash'],
            'f_can_show_in_cashbox' => cash_ops_balance_type($id) ? 1 : 0,
        ];
    }

    private function ensureColumns(): void
    {
        static $done = false;
        if ($done) {
            return;
        }
        $columns = [
            'f_waiter' => 'TINYINT NOT NULL DEFAULT 1',
            'f_require_partner' => 'TINYINT NOT NULL DEFAULT 1',
            'f_show_in_cashbox' => 'TINYINT NOT NULL DEFAULT 0',
            'f_is_cash' => 'TINYINT NOT NULL DEFAULT 0',
        ];
        foreach ($columns as $column => $definition) {
            try {
                if ($this->db->select("SHOW COLUMNS FROM cash_box LIKE '$column'")->num_rows == 0) {
                    $this->db->select("ALTER TABLE cash_box ADD COLUMN $column $definition", '', [], true);
                }
            } catch (Exception $e) {
                // Column may already exist or lack ALTER rights.
            }
        }
        $done = true;
    }
}
