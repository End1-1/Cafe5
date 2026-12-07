<?php
# © 2026 , Kudryashov Vasili

/**
 * external_api_key rows edited from FrontDesk settings.
 * guest   — booklet QR: menu and guest orders (usually one key per table)
 * qrneto  — QRNeto order tracking
 * websale — online shop purchase/stock API (table, store, cashboxes per pay method)
 */
class ApiKeys
{
    public const PARTNER_WEBSALE = 'websale';

    private Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        unset($params);
        $stored = $this->db->select(
            'SELECT k.f_id, k.f_partner, k.f_table_id, k.f_store_id, k.f_token, k.f_enabled,
                    k.f_cashbox_cash_id, k.f_cashbox_card_id, k.f_cashbox_idram_id, k.f_cashbox_telcell_id,
                    t.f_name AS f_table_name, h.f_name AS f_hall_name,
                    st.f_name AS f_store_name,
                    cbc.f_name AS f_cashbox_cash_name,
                    cbd.f_name AS f_cashbox_card_name,
                    cbi.f_name AS f_cashbox_idram_name,
                    cbt.f_name AS f_cashbox_telcell_name
             FROM external_api_key k
             LEFT JOIN h_tables t ON t.f_id = k.f_table_id
             LEFT JOIN h_halls h ON h.f_id = t.f_hall
             LEFT JOIN c_storages st ON st.f_id = k.f_store_id
             LEFT JOIN cash_box cbc ON cbc.f_id = k.f_cashbox_cash_id
             LEFT JOIN cash_box cbd ON cbd.f_id = k.f_cashbox_card_id
             LEFT JOIN cash_box cbi ON cbi.f_id = k.f_cashbox_idram_id
             LEFT JOIN cash_box cbt ON cbt.f_id = k.f_cashbox_telcell_id
             ORDER BY k.f_partner, h.f_name, t.f_name, k.f_table_id, k.f_id'
        )->fetch_all(MYSQLI_ASSOC);

        $rows = [];
        foreach ($stored as $item) {
            $row = $this->present($item);
            $rows[] = [
                (int)$row['f_id'],
                $row['f_partner'],
                $row['f_title'],
                $row['f_table_label'],
                $row['f_store_label'],
                $row['f_cashbox_cash_label'],
                $row['f_cashbox_card_label'],
                $row['f_cashbox_idram_label'],
                $row['f_cashbox_telcell_label'],
                $row['f_token'],
                (int)$row['f_enabled'] === 1 ? Translator::t('Yes') : Translator::t('No'),
            ];
        }

        return [
            'rows' => $rows,
            'toolbar' => ['new' => true, 'delete' => true, 'reload' => true],
            'headers' => [
                Translator::t('Code'),
                Translator::t('API partner'),
                Translator::t('Name'),
                Translator::t('Table'),
                Translator::t('Store'),
                Translator::t('Cashbox cash'),
                Translator::t('Cashbox card'),
                Translator::t('Cashbox Idram'),
                Translator::t('Cashbox Telcell'),
                Translator::t('API key'),
                Translator::t('Enabled'),
            ],
        ];
    }

    public function GetItem($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            return [
                'title' => Translator::t('API key'),
                'row' => $this->emptyRow(),
                'help' => $this->dialogHelp(),
                'partners' => $this->catalogForClient(),
                'tables' => $this->tablesForClient(),
                'cashboxes' => $this->cashboxesForClient(),
                'stores' => $this->storesForClient(),
            ];
        }

        $row = $this->rowById($id);
        if ($row === null) {
            dieWithCode(Translator::t('Unknown API key'), 404);
        }

        return [
            'title' => Translator::t('API key'),
            'row' => $this->present($row),
            'help' => $this->dialogHelp(),
            'partners' => $this->catalogForClient(),
            'tables' => $this->tablesForClient(),
            'cashboxes' => $this->cashboxesForClient(),
            'stores' => $this->storesForClient(),
        ];
    }

    public function save($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        $partner = $this->normalizePartner($params->f_partner ?? $params->partner ?? '');
        $tableId = max(0, (int)($params->f_table_id ?? 0));
        $storeId = max(0, (int)($params->f_store_id ?? 0));
        $cashCash = max(0, (int)($params->f_cashbox_cash_id ?? 0));
        $cashCard = max(0, (int)($params->f_cashbox_card_id ?? 0));
        $cashIdram = max(0, (int)($params->f_cashbox_idram_id ?? 0));
        $cashTelcell = max(0, (int)($params->f_cashbox_telcell_id ?? 0));
        $token = trim((string)($params->f_token ?? ''));
        $enabled = !empty($params->f_enabled) ? 1 : 0;

        if ($partner === self::PARTNER_WEBSALE) {
            if ($tableId <= 0) {
                dieWithCode(Translator::t('Table is required for online sales'));
            }
            if ($storeId <= 0) {
                dieWithCode(Translator::t('Store is required for online sales'));
            }
            if ($cashCash <= 0) {
                dieWithCode(Translator::t('Cash cashbox is required for online sales'));
            }
            if ($cashCard <= 0) {
                dieWithCode(Translator::t('Card cashbox is required for online sales'));
            }
            if ($cashIdram <= 0) {
                dieWithCode(Translator::t('Idram cashbox is required for online sales'));
            }
            if ($cashTelcell <= 0) {
                dieWithCode(Translator::t('Telcell cashbox is required for online sales'));
            }
        } else {
            $storeId = 0;
            $cashCash = 0;
            $cashCard = 0;
            $cashIdram = 0;
            $cashTelcell = 0;
        }

        if ($tableId > 0) {
            $table = $this->db->select(
                'SELECT f_id FROM h_tables WHERE f_id = ? LIMIT 1',
                'i',
                [$tableId]
            )->fetch_assoc();
            if (!$table) {
                dieWithCode(Translator::t('Table not found'), 404);
            }
        }
        if ($storeId > 0) {
            $st = $this->db->select(
                'SELECT f_id FROM c_storages WHERE f_id = ? LIMIT 1',
                'i',
                [$storeId]
            )->fetch_assoc();
            if (!$st) {
                dieWithCode(Translator::t('Store not found'), 404);
            }
        }
        foreach ([
            $cashCash => Translator::t('Cash cashbox not found'),
            $cashCard => Translator::t('Card cashbox not found'),
            $cashIdram => Translator::t('Idram cashbox not found'),
            $cashTelcell => Translator::t('Telcell cashbox not found'),
        ] as $cbId => $err) {
            if ($cbId <= 0) {
                continue;
            }
            $cb = $this->db->select(
                'SELECT f_id FROM cash_box WHERE f_id = ? LIMIT 1',
                'i',
                [$cbId]
            )->fetch_assoc();
            if (!$cb) {
                dieWithCode($err, 404);
            }
        }

        $existing = $id > 0 ? $this->rowById($id) : null;
        if ($id > 0 && $existing === null) {
            dieWithCode(Translator::t('Unknown API key'), 404);
        }

        $dup = $this->db->select(
            'SELECT f_id FROM external_api_key
             WHERE f_partner = ? AND f_table_id = ? AND f_id <> ?
             LIMIT 1',
            'sii',
            [$partner, $tableId, $id]
        )->fetch_assoc();
        if ($dup) {
            dieWithCode(Translator::t('API key already exists'));
        }

        // Keep legacy f_cashbox_id in sync with cash (for older readers).
        $fieldsBase = [
            'f_partner' => $partner,
            'f_table_id' => $tableId,
            'f_store_id' => $storeId,
            'f_cashbox_id' => $cashCash,
            'f_cashbox_cash_id' => $cashCash,
            'f_cashbox_card_id' => $cashCard,
            'f_cashbox_idram_id' => $cashIdram,
            'f_cashbox_telcell_id' => $cashTelcell,
            'f_enabled' => $enabled,
        ];

        if ($token === '') {
            if ($existing === null || trim((string)($existing['f_token_hash'] ?? '')) === '') {
                dieWithCode(Translator::t('Key is required'));
            }
            $this->db->update('external_api_key', $fieldsBase, $id);
        } else {
            if (strlen($token) > 64) {
                dieWithCode(Translator::t('Key is too long'));
            }
            $fields = $fieldsBase;
            $fields['f_token_hash'] = hash('sha256', $token);
            $fields['f_token'] = $token;
            if ($existing) {
                $this->db->update('external_api_key', $fields, $id);
            } else {
                $id = (int)$this->db->insert('external_api_key', $fields);
            }
        }

        $row = $this->rowById($id);
        return [
            'f_id' => $id,
            'row' => $this->present($row),
        ];
    }

    public function delete($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        if ($id <= 0) {
            dieWithCode(Translator::t('Id is required'));
        }
        if ($this->rowById($id) === null) {
            dieWithCode(Translator::t('Unknown API key'), 404);
        }

        $this->db->delete('external_api_key', $id);

        return [
            'message' => Translator::t('Deleted'),
        ];
    }

    private function dialogHelp(): string
    {
        return Translator::t(
            'API partner is a service code, not a display name. guest — booklet menu and guest orders: bind a table; the API key value goes into ?key= for /ararix/menu/get. qrneto — order tracking only; booklet menu ignores it. websale — online shop sales: bind table, store and cashboxes for cash/card/Idram/Telcell; Bearer token for /site/api/stock and /site/api/purchase-create.'
        );
    }

    private function catalog(): array
    {
        return [
            'guest' => [
                'title' => Translator::t('Table booklet'),
                'hint' => Translator::t('Partner code must be exactly guest. Bind a table. The API key field is the token for /ararix/menu/get?key=... One key per table; a shared key without a table will be rejected.'),
            ],
            'qrneto' => [
                'title' => Translator::t('Order tracking'),
                'hint' => Translator::t('Partner code must be exactly qrneto. Used only for order tracking; booklet menu does not accept this key.'),
            ],
            self::PARTNER_WEBSALE => [
                'title' => Translator::t('Online sales'),
                'hint' => Translator::t('Partner code must be exactly websale. Set table, store and cashboxes for cash, card, Idram and Telcell. Each payment method posts to its own cashbox (independent from Shop). Bearer = this API key.'),
            ],
        ];
    }

    /** @return list<array{f_partner:string,f_title:string,f_hint:string}> */
    private function catalogForClient(): array
    {
        $out = [];
        foreach ($this->catalog() as $partner => $meta) {
            $out[] = [
                'f_partner' => $partner,
                'f_title' => $meta['title'],
                'f_hint' => $meta['hint'],
            ];
        }
        return $out;
    }

    /** @return list<array{f_id:int,f_name:string,f_hall_name:string,f_label:string}> */
    private function tablesForClient(): array
    {
        $rows = $this->db->select(
            'SELECT t.f_id, t.f_name, COALESCE(h.f_name, \'\') AS f_hall_name
             FROM h_tables t
             LEFT JOIN h_halls h ON h.f_id = t.f_hall
             ORDER BY h.f_name, t.f_name, t.f_id'
        )->fetch_all(MYSQLI_ASSOC);

        $out = [];
        foreach ($rows as $r) {
            $id = (int)$r['f_id'];
            $tableName = trim((string)($r['f_name'] ?? ''));
            $hallName = trim((string)($r['f_hall_name'] ?? ''));
            $label = $hallName !== ''
                ? ($hallName . ' / ' . ($tableName !== '' ? $tableName : (string)$id))
                : ($tableName !== '' ? $tableName : (string)$id);
            $out[] = [
                'f_id' => $id,
                'f_name' => $tableName,
                'f_hall_name' => $hallName,
                'f_label' => $label,
            ];
        }
        return $out;
    }

    /** @return list<array{f_id:int,f_name:string,f_label:string}> */
    private function cashboxesForClient(): array
    {
        $rows = $this->db->select(
            'SELECT f_id, f_name FROM cash_box ORDER BY f_name, f_id'
        )->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $r) {
            $id = (int)$r['f_id'];
            $name = trim((string)($r['f_name'] ?? ''));
            $out[] = [
                'f_id' => $id,
                'f_name' => $name,
                'f_label' => $name !== '' ? $name : ('#' . $id),
            ];
        }
        return $out;
    }

    /** @return list<array{f_id:int,f_name:string,f_label:string}> */
    private function storesForClient(): array
    {
        $rows = $this->db->select(
            'SELECT f_id, f_name FROM c_storages ORDER BY f_name, f_id'
        )->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $r) {
            $id = (int)$r['f_id'];
            $name = trim((string)($r['f_name'] ?? ''));
            $out[] = [
                'f_id' => $id,
                'f_name' => $name,
                'f_label' => $name !== '' ? $name : ('#' . $id),
            ];
        }
        return $out;
    }

    private function tableLabel(int $tableId, string $tableName = '', string $hallName = ''): string
    {
        if ($tableId <= 0) {
            return Translator::t('Not bound to a table');
        }
        $tableName = trim($tableName);
        $hallName = trim($hallName);
        if ($hallName !== '' && $tableName !== '') {
            return $hallName . ' / ' . $tableName;
        }
        if ($tableName !== '') {
            return $tableName;
        }
        if ($hallName !== '') {
            return $hallName . ' / #' . $tableId;
        }
        return '#' . $tableId;
    }

    private function namedOrDash(int $id, string $name, string $emptyLabel): string
    {
        if ($id <= 0) {
            return $emptyLabel;
        }
        $name = trim($name);
        return $name !== '' ? $name : ('#' . $id);
    }

    private function normalizePartner($raw): string
    {
        $partner = strtolower(trim((string)$raw));
        if ($partner === '' || !preg_match('/^[a-z0-9_-]{1,64}$/', $partner)) {
            dieWithCode(Translator::t('Unknown API key'), 400);
        }
        return $partner;
    }

    private function emptyRow(): array
    {
        $notSet = Translator::t('Not set');
        return [
            'f_id' => 0,
            'f_partner' => '',
            'f_title' => '',
            'f_hint' => '',
            'f_table_id' => 0,
            'f_table_label' => Translator::t('Not bound to a table'),
            'f_store_id' => 0,
            'f_store_label' => $notSet,
            'f_cashbox_cash_id' => 0,
            'f_cashbox_cash_label' => $notSet,
            'f_cashbox_card_id' => 0,
            'f_cashbox_card_label' => $notSet,
            'f_cashbox_idram_id' => 0,
            'f_cashbox_idram_label' => $notSet,
            'f_cashbox_telcell_id' => 0,
            'f_cashbox_telcell_label' => $notSet,
            'f_token' => '',
            'f_has_key' => 0,
            'f_enabled' => 1,
        ];
    }

    private function rowById(int $id): ?array
    {
        if ($id <= 0) {
            return null;
        }
        $row = $this->db->select(
            'SELECT k.f_id, k.f_partner, k.f_table_id, k.f_store_id,
                    k.f_cashbox_cash_id, k.f_cashbox_card_id, k.f_cashbox_idram_id, k.f_cashbox_telcell_id,
                    k.f_token_hash, k.f_token, k.f_enabled,
                    t.f_name AS f_table_name, h.f_name AS f_hall_name,
                    st.f_name AS f_store_name,
                    cbc.f_name AS f_cashbox_cash_name,
                    cbd.f_name AS f_cashbox_card_name,
                    cbi.f_name AS f_cashbox_idram_name,
                    cbt.f_name AS f_cashbox_telcell_name
             FROM external_api_key k
             LEFT JOIN h_tables t ON t.f_id = k.f_table_id
             LEFT JOIN h_halls h ON h.f_id = t.f_hall
             LEFT JOIN c_storages st ON st.f_id = k.f_store_id
             LEFT JOIN cash_box cbc ON cbc.f_id = k.f_cashbox_cash_id
             LEFT JOIN cash_box cbd ON cbd.f_id = k.f_cashbox_card_id
             LEFT JOIN cash_box cbi ON cbi.f_id = k.f_cashbox_idram_id
             LEFT JOIN cash_box cbt ON cbt.f_id = k.f_cashbox_telcell_id
             WHERE k.f_id = ?',
            'i',
            [$id]
        )->fetch_assoc();
        return $row ?: null;
    }

    private function present(?array $stored): array
    {
        if ($stored === null) {
            return $this->emptyRow();
        }
        $partner = (string)($stored['f_partner'] ?? '');
        $meta = $this->catalog()[$partner] ?? [
            'title' => $partner,
            'hint' => '',
        ];
        $token = trim((string)($stored['f_token'] ?? ''));
        $hasHash = trim((string)($stored['f_token_hash'] ?? '')) !== '';
        $tableId = (int)($stored['f_table_id'] ?? 0);
        $storeId = (int)($stored['f_store_id'] ?? 0);
        $cashCash = (int)($stored['f_cashbox_cash_id'] ?? 0);
        $cashCard = (int)($stored['f_cashbox_card_id'] ?? 0);
        $cashIdram = (int)($stored['f_cashbox_idram_id'] ?? 0);
        $cashTelcell = (int)($stored['f_cashbox_telcell_id'] ?? 0);
        $notSet = Translator::t('Not set');
        return [
            'f_id' => (int)($stored['f_id'] ?? 0),
            'f_partner' => $partner,
            'f_title' => $meta['title'],
            'f_hint' => $meta['hint'],
            'f_table_id' => $tableId,
            'f_table_label' => $this->tableLabel(
                $tableId,
                (string)($stored['f_table_name'] ?? ''),
                (string)($stored['f_hall_name'] ?? '')
            ),
            'f_store_id' => $storeId,
            'f_store_label' => $this->namedOrDash($storeId, (string)($stored['f_store_name'] ?? ''), $notSet),
            'f_cashbox_cash_id' => $cashCash,
            'f_cashbox_cash_label' => $this->namedOrDash($cashCash, (string)($stored['f_cashbox_cash_name'] ?? ''), $notSet),
            'f_cashbox_card_id' => $cashCard,
            'f_cashbox_card_label' => $this->namedOrDash($cashCard, (string)($stored['f_cashbox_card_name'] ?? ''), $notSet),
            'f_cashbox_idram_id' => $cashIdram,
            'f_cashbox_idram_label' => $this->namedOrDash($cashIdram, (string)($stored['f_cashbox_idram_name'] ?? ''), $notSet),
            'f_cashbox_telcell_id' => $cashTelcell,
            'f_cashbox_telcell_label' => $this->namedOrDash($cashTelcell, (string)($stored['f_cashbox_telcell_name'] ?? ''), $notSet),
            'f_token' => $token,
            'f_has_key' => $hasHash ? 1 : 0,
            'f_enabled' => (int)($stored['f_enabled'] ?? 1),
        ];
    }
}
