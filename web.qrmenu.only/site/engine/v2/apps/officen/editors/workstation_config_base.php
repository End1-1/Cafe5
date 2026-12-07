<?php
# © 2026 , Kudryashov Vasili

abstract class WorkstationConfigBase
{
    protected Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    abstract public function type(): int;

    /** @return list<string> */
    abstract protected function allowedKeys(): array;

    /** @return array<string,mixed> */
    abstract protected function defaultConfig(): array;

    public function load(int $id): array
    {
        $row = $this->fetchRow($id);
        if ((int)$row['f_type'] !== $this->type()) {
            dieWithCode(Translator::t('Workstation type mismatch'));
        }

        $stored = json_decode($row['f_config'] ?? '{}', true);
        if (!is_array($stored)) {
            $stored = [];
        }

        return [
            'row' => $row,
            'config' => $this->mergeDefaults($stored),
        ];
    }

    /** @param array<string,mixed> $config */
    public function save(int $id, array $config): array
    {
        $row = $this->fetchRow($id);
        if ((int)$row['f_type'] !== $this->type()) {
            dieWithCode(Translator::t('Workstation type mismatch'));
        }

        $stored = json_decode($row['f_config'] ?? '{}', true);
        if (!is_array($stored)) {
            $stored = [];
        }
        $normalized = $this->normalizeConfig($config);
        $normalized = $this->applyPaymentMethods($normalized, $stored);
        $this->db->update(
            'workstations',
            ['f_config' => json_encode($normalized, JSON_UNESCAPED_UNICODE)],
            $id
        );

        return $this->getItemPayload($id);
    }

    public function getItemPayload(int $id): array
    {
        $loaded = $this->load($id);
        $row = $loaded['row'];

        return [
            'title' => Translator::t('Workstation') . ': ' . ($row['f_name'] ?? ''),
            'f_id' => (int)$row['f_id'],
            'f_type' => (int)$row['f_type'],
            'f_name' => $row['f_name'] ?? '',
            'f_station_account' => $row['f_station_account'] ?? '',
            'config' => $loaded['config'],
            'config_kind' => $this->configKind(),
            'fiscal_machines' => $this->fiscalMachinesList(),
            'payment_types' => $this->paymentTypeChoices(),
            'cashboxes' => $this->cashboxChoices(),
        ];
    }

    /** @return list<array{f_id:int,f_name:string,f_ip:string,f_port:int}> */
    protected function fiscalMachinesList(): array
    {
        $rows = $this->db->select(
            'SELECT f_id, COALESCE(f_name, \'\') AS f_name, COALESCE(f_ip, \'\') AS f_ip, COALESCE(f_port, 0) AS f_port
             FROM fiscal_machine
             ORDER BY f_name, f_id'
        )->fetch_all(MYSQLI_ASSOC);

        foreach ($rows as &$row) {
            $row['f_id'] = (int)$row['f_id'];
            $row['f_port'] = (int)$row['f_port'];
            $row['f_name'] = (string)$row['f_name'];
            $row['f_ip'] = (string)$row['f_ip'];
        }
        unset($row);

        return $rows;
    }

    protected function configKind(): string
    {
        return match ($this->type()) {
            1 => 'waiter',
            4 => 'shop',
            5 => 'common',
            default => 'unknown',
        };
    }

    /** Apply defaults to a raw config array (missing keys only). */
    public function withDefaults(array $stored): array
    {
        $merged = $this->mergeDefaults($stored);
        // 0 in required ids usually means "never set" (empty field / old '{}'), not a real FK.
        foreach (['f_cashbox_id', 'f_default_hall_id', 'f_default_store_id', 'f_fiscal_machine_id'] as $key) {
            $defaults = $this->defaultConfig();
            if (!array_key_exists($key, $defaults)) {
                continue;
            }
            if ((int)($merged[$key] ?? 0) <= 0 && (int)$defaults[$key] > 0) {
                $merged[$key] = (int)$defaults[$key];
            }
        }
        return $merged;
    }

    /** Default config JSON for a newly created workstation row. */
    public function defaultConfigJson(): string
    {
        return json_encode($this->defaultConfig(), JSON_UNESCAPED_UNICODE);
    }

    /** @return array<string,mixed> */
    protected function mergeDefaults(array $stored): array
    {
        $merged = array_merge($this->defaultConfig(), $stored);
        return $this->normalizeConfig($merged);
    }

    /** @param array<string,mixed> $config */
    protected function normalizeConfig(array $config): array
    {
        $allowed = array_flip($this->allowedKeys());
        $out = [];

        foreach ($config as $key => $value) {
            if (!isset($allowed[$key])) {
                continue;
            }
            $out[$key] = $this->normalizeValue($key, $value);
        }

        foreach ($this->defaultConfig() as $key => $defaultValue) {
            if (!array_key_exists($key, $out)) {
                $out[$key] = $defaultValue;
            }
        }

        return $out;
    }

    protected function normalizeValue(string $key, mixed $value): mixed
    {
        if ($key === 'setup_buttons') {
            return $this->normalizeSetupButtons($value);
        }

        if ($key === 'f_payment_types') {
            $ids = [];
            foreach ((array)$value as $pt) {
                $pt = (int)$pt;
                if ($pt > 0) {
                    $ids[$pt] = $pt;
                }
            }
            return array_values($ids);
        }

        if (is_bool($value)) {
            return $value;
        }

        if (in_array($key, [
            'f_cashbox_id',
            'f_default_hall_id',
            'f_default_table_id',
            'f_fiscal_machine_id',
            'f_default_store_id',
            'f_quick_debt_partner_id',
            'f_collection_cashbox_id',
            'dlgsearchmenu_hsection_size',
            'dlgsearchmenu_vsection_size',
            'print_paper_width',
            'arcus_port',
            'recent_dishes_minutes',
            'bill_round_to',
            'f_precheck_font_size',
            'f_precheck_margins',
        ], true)) {
            return (int)$value;
        }

        if (in_array($key, [
            'cost_depend_on_service_and_discount',
            'do_not_print_customer_on_receipt',
            'customer_notification',
            'allow_mix_all_payments',
            'receipt_no_table',
            'receipt_no_service_hint',
            'receipt_no_discount_hint',
            'input_cashbox_amount_before_close',
            'bistro',
            'dont_allow_negative_remains',
            'newlook',
            'create_guest_partner',
            'ask_remove_with_store_output',
            'assign_sale_to_associate',
        ], true)) {
            return (bool)$value;
        }

        return is_scalar($value) ? (string)$value : $value;
    }

    /** @return array<string,bool> */
    protected function normalizeSetupButtons(mixed $value): array
    {
        $defaults = WorkstationConfigWaiter::defaultSetupButtons();
        if (!is_array($value)) {
            return $defaults;
        }

        $out = $defaults;
        foreach ($value as $key => $flag) {
            if (!is_string($key)) {
                continue;
            }
            if (array_key_exists($key, $out)
                || str_starts_with($key, 'dlg')
                || str_starts_with($key, 'payment_button_')) {
                $out[$key] = (bool)$flag;
            }
        }

        return $out;
    }

    /**
     * Waiter: checked cashboxes are the ones the station may use.
     * One of them must be cash. That cashbox is the station drawer.
     *
     * @param array<string,mixed> $config
     * @param array<string,mixed> $stored
     * @return array<string,mixed>
     */
    protected function applyPaymentMethods(array $config, array $stored = []): array
    {
        if ($this->type() !== 1) {
            if (array_key_exists('f_payment_types', $stored)) {
                $config['f_payment_types'] = $stored['f_payment_types'];
            }
            $explicit = (int)($config['f_cashbox_id'] ?? 0);
            if ($explicit > 0 && !$this->cashboxRow($explicit)) {
                dieWithCode(Translator::t('Record not found'), 404);
            }
            return $config;
        }

        $byId = [];
        foreach ($this->cashboxChoices() as $row) {
            $byId[(int)$row['f_id']] = $row;
        }
        $wanted = [];
        foreach ((array)($config['f_payment_types'] ?? []) as $pt) {
            $pt = (int)$pt;
            if ($pt > 0 && isset($byId[$pt])) {
                $wanted[$pt] = true;
            }
        }
        $selected = [];
        foreach ($this->cashboxChoices() as $row) {
            $pt = (int)$row['f_id'];
            if (!empty($wanted[$pt])) {
                $selected[] = $pt;
            }
        }
        $cash = [];
        foreach ($selected as $pt) {
            if ((int)$byId[$pt]['f_is_cash'] !== 0) {
                $cash[] = $pt;
            }
        }
        if ($cash === []) {
            dieWithCode(Translator::t('Select a cash cashbox'));
        }
        $prev = (int)($stored['f_cashbox_id'] ?? 0);
        $config['f_cashbox_id'] = in_array($prev, $cash, true) ? $prev : $cash[0];
        $config['f_payment_types'] = array_values($selected);
        return $config;
    }

    /** @return array{f_id:int,f_name:string,f_is_cash:int}|null */
    private function cashboxRow(int $id): ?array
    {
        foreach ($this->cashboxChoices() as $row) {
            if ((int)$row['f_id'] === $id) {
                return $row;
            }
        }
        return null;
    }

    /** @return list<array{f_id:int,f_name:string,f_is_cash:int,f_cashbox_id:int}> */
    protected function paymentTypeChoices(): array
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
                'f_cashbox_id' => $pt,
            ];
        }
        return $out;
    }

    /** @return list<array{f_id:int,f_name:string}> */
    protected function cashboxChoices(): array
    {
        $rows = $this->db->select(
            "SELECT f_id, COALESCE(NULLIF(TRIM(f_name), ''), CONCAT('#', f_id)) AS f_name,
                    COALESCE(f_is_cash, 0) AS f_is_cash
             FROM cash_box
             ORDER BY IF(COALESCE(f_queue, 0) = 0, 1, 0), COALESCE(f_queue, 0), f_name, f_id"
        )->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $r) {
            $id = (int)$r['f_id'];
            $out[] = [
                'f_id' => $id,
                'f_name' => (string)$r['f_name'],
                'f_is_cash' => (int)$r['f_is_cash'] !== 0 || $id === 1 ? 1 : 0,
                'f_cashbox_id' => $id,
            ];
        }
        return $out;
    }

    /** @return array<string,mixed> */
    protected function fetchRow(int $id): array
    {
        $row = $this->db->select(
            'SELECT f_id, f_type, f_station_account, f_name, f_config FROM workstations WHERE f_id = ?',
            'i',
            [$id]
        )->fetch_assoc();

        if (!$row) {
            dieWithCode(Translator::t('Workstation not found'));
        }

        return $row;
    }
}
