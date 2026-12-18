<?php
# © 2026 , Kudryashov Vasili

class Storages
{
    private Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $sql = <<<SQL
        SELECT s.f_id,
               COALESCE(s.f_name, '') AS f_name,
               COALESCE(st.f_name, '') AS f_state_name,
               COALESCE(s.f_inputcounter, 0) AS f_inputcounter,
               COALESCE(s.f_outcounter, 0) AS f_outcounter,
               COALESCE(s.f_movecounter, 0) AS f_movecounter,
               COALESCE(s.f_complectcounter, 0) AS f_complectcounter
        FROM c_storages s
        LEFT JOIN c_storages_state st ON st.f_id = COALESCE(s.f_state, 1)
        ORDER BY s.f_name, s.f_id
        SQL;

        $canDelete = $this->isSuperadmin();

        return [
            'rows' => $this->db->select($sql)->fetch_all(MYSQLI_NUM),
            'toolbar' => ['new' => true, 'delete' => $canDelete, 'reload' => true],
            'can_delete' => $canDelete ? 1 : 0,
            'headers' => [
                Translator::t('Code'),
                Translator::t('Name'),
                Translator::t('State'),
                Translator::t('Input counter'),
                Translator::t('Output counter'),
                Translator::t('Movement counter'),
                Translator::t('Complectation counter'),
            ],
        ];
    }

    public function GetItem($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            return [
                'title' => Translator::t('Storage'),
                'row' => $this->emptyRow(),
            ];
        }

        $row = $this->rowById($id);
        if ($row === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }

        return [
            'title' => Translator::t('Storage'),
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
        if (mb_strlen($name) > 32) {
            dieWithCode(Translator::t('Name is too long'));
        }

        $state = (int)($params->f_state ?? 1);
        if (!$this->stateExists($state)) {
            dieWithCode(Translator::t('State not found'));
        }

        $dup = $this->db->select(
            'SELECT f_id FROM c_storages WHERE f_name = ? AND f_id <> ? LIMIT 1',
            'si',
            [$name, $id]
        )->fetch_assoc();
        if ($dup) {
            dieWithCode(Translator::t('Name already exists'));
        }

        $record = [
            'f_name' => $name,
            'f_state' => $state,
            'f_inputcounter' => max(0, (int)($params->f_inputcounter ?? 0)),
            'f_outcounter' => max(0, (int)($params->f_outcounter ?? 0)),
            'f_movecounter' => max(0, (int)($params->f_movecounter ?? 0)),
            'f_complectcounter' => max(0, (int)($params->f_complectcounter ?? 0)),
        ];

        if ($id <= 0) {
            $id = (int)$this->db->insert('c_storages', $record);
        } else {
            if ($this->rowById($id) === null) {
                dieWithCode(Translator::t('Record not found'), 404);
            }
            $this->db->update('c_storages', $record, $id);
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

        if (!$this->isSuperadmin()) {
            dieWithCode(Translator::t('Only superadmin can delete storage'));
        }
        if ($this->rowById($id) === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }
        if ($id === 1) {
            dieWithCode(Translator::t('Default storage cannot be deleted'));
        }

        $this->db->beginTransaction();
        try {
            $this->purgeStorageMovements($id);
            $this->db->delete('c_storages', $id);
            $this->db->commit();
        } catch (Throwable $e) {
            $this->db->rollback();
            dieWithCode($e->getMessage());
        }

        return [
            'message' => Translator::t('Deleted'),
        ];
    }

    /**
     * Remove all stock movements / documents / leftovers for a warehouse,
     * clear FK references, then caller deletes c_storages itself.
     */
    private function purgeStorageMovements(int $id): void
    {
        $docRows = $this->db->select(
            'SELECT f_id FROM store_document WHERE f_store_in = ? OR f_store_out = ?',
            'ii',
            [$id, $id]
        )->fetch_all(MYSQLI_ASSOC);

        $docIds = [];
        foreach ($docRows as $row) {
            $docId = trim((string)($row['f_id'] ?? ''));
            if ($docId !== '') {
                $docIds[] = $docId;
            }
        }

        if ($docIds) {
            $placeholders = implode(',', array_fill(0, count($docIds), '?'));
            $types = str_repeat('s', count($docIds));

            $this->db->select(
                "DELETE FROM cash_debts WHERE f_doc_uuid IN ($placeholders)",
                $types,
                $docIds,
                true
            );
            $this->db->select(
                "DELETE FROM cash_operations WHERE f_order_id IN ($placeholders)",
                $types,
                $docIds,
                true
            );
            $this->db->select(
                "DELETE FROM store_fifo_alloc WHERE f_doc IN ($placeholders)",
                $types,
                $docIds,
                true
            );
            $this->db->select(
                "DELETE FROM store_moves WHERE f_doc IN ($placeholders) OR f_store_id = ?",
                $types . 'i',
                array_merge($docIds, [$id]),
                true
            );
            $this->db->select(
                "DELETE FROM store_stock WHERE f_doc IN ($placeholders) OR f_store_id = ?",
                $types . 'i',
                array_merge($docIds, [$id]),
                true
            );
            $this->db->select(
                "DELETE FROM store_document WHERE f_id IN ($placeholders)",
                $types,
                $docIds,
                true
            );
        } else {
            $this->db->select('DELETE FROM store_moves WHERE f_store_id = ?', 'i', [$id], true);
            $this->db->select('DELETE FROM store_stock WHERE f_store_id = ?', 'i', [$id], true);
        }

        $this->db->select('DELETE FROM store_calc_queue WHERE f_store_id = ?', 'i', [$id], true);
        $this->db->select('DELETE FROM store_inventory_document WHERE f_store = ?', 'i', [$id], true);

        foreach ([
            'a_store',
            'a_store_inventory',
            'a_store_current',
            'a_store_draft',
            'a_store_sale',
            'a_store_temp',
            'a_store_reserve',
        ] as $table) {
            $this->db->select("DELETE FROM {$table} WHERE f_store = ?", 'i', [$id], true);
        }

        $fallbackStoreId = 1;
        if ($id !== $fallbackStoreId) {
            $this->db->select(
                'UPDATE c_menu SET f_store = ? WHERE f_store = ?',
                'ii',
                [$fallbackStoreId, $id],
                true
            );
            $this->db->select(
                'UPDATE d_menu SET f_store = ? WHERE f_store = ?',
                'ii',
                [$fallbackStoreId, $id],
                true
            );
            $this->db->select(
                'UPDATE o_body SET f_store = ? WHERE f_store = ?',
                'ii',
                [$fallbackStoreId, $id],
                true
            );
            $this->db->select(
                'UPDATE external_api_key SET f_store_id = ? WHERE f_store_id = ?',
                'ii',
                [$fallbackStoreId, $id],
                true
            );
        }
    }

    private function isSuperadmin(): bool
    {
        return $this->db->currentUserId() === 1;
    }

    private function emptyRow(): array
    {
        return array_merge([
            'f_id' => 0,
            'f_name' => '',
            'f_state' => 1,
            'f_inputcounter' => 0,
            'f_outcounter' => 0,
            'f_movecounter' => 0,
            'f_complectcounter' => 0,
            'f_states' => $this->states(),
            'can_delete' => $this->isSuperadmin() ? 1 : 0,
        ], $this->purchaseDebtInfo(0));
    }

    private function rowById(int $id): ?array
    {
        $row = $this->db->select(
            'SELECT f_id,
                    COALESCE(f_name, \'\') AS f_name,
                    COALESCE(f_state, 1) AS f_state,
                    COALESCE(f_inputcounter, 0) AS f_inputcounter,
                    COALESCE(f_outcounter, 0) AS f_outcounter,
                    COALESCE(f_movecounter, 0) AS f_movecounter,
                    COALESCE(f_complectcounter, 0) AS f_complectcounter
             FROM c_storages
             WHERE f_id = ?',
            'i',
            [$id]
        )->fetch_assoc();

        if ($row === null) {
            return null;
        }

        return array_merge([
            'f_id' => (int)$row['f_id'],
            'f_name' => (string)($row['f_name'] ?? ''),
            'f_state' => (int)($row['f_state'] ?? 1),
            'f_inputcounter' => max(0, (int)($row['f_inputcounter'] ?? 0)),
            'f_outcounter' => max(0, (int)($row['f_outcounter'] ?? 0)),
            'f_movecounter' => max(0, (int)($row['f_movecounter'] ?? 0)),
            'f_complectcounter' => max(0, (int)($row['f_complectcounter'] ?? 0)),
            'f_states' => $this->states(),
            'can_delete' => $this->isSuperadmin() ? 1 : 0,
        ], $this->purchaseDebtInfo($id));
    }

    /**
     * Purchases (store input) on this warehouse that created supplier debt in cash_debts.
     *
     * @return array{has_purchase_debt:int,purchase_debt_count:int,purchase_debt_sum:float}
     */
    private function purchaseDebtInfo(int $storageId): array
    {
        if ($storageId <= 0) {
            return [
                'has_purchase_debt' => 0,
                'purchase_debt_count' => 0,
                'purchase_debt_sum' => 0.0,
            ];
        }

        $row = $this->db->select(
            'SELECT COUNT(DISTINCT sd.f_id) AS cnt,
                    COALESCE(SUM(cd.f_credit), 0) AS debt_sum
             FROM store_document sd
             INNER JOIN cash_debts cd
                 ON cd.f_doc_uuid = sd.f_id
                AND cd.f_doc_type = 1
                AND cd.f_credit > 0.00001
             WHERE sd.f_store_in = ?
               AND sd.f_doc_type = 1
               AND sd.f_status = 1',
            'i',
            [$storageId]
        )->fetch_assoc();

        $count = (int)($row['cnt'] ?? 0);
        $sum = (float)($row['debt_sum'] ?? 0);

        return [
            'has_purchase_debt' => $count > 0 ? 1 : 0,
            'purchase_debt_count' => $count,
            'purchase_debt_sum' => $sum,
        ];
    }

    /** @return list<array{f_id:int,f_name:string}> */
    private function states(): array
    {
        $rows = $this->db->select(
            'SELECT f_id, COALESCE(f_name, \'\') AS f_name FROM c_storages_state ORDER BY f_id'
        )->fetch_all(MYSQLI_ASSOC);

        $out = [];
        foreach ($rows as $row) {
            $out[] = [
                'f_id' => (int)$row['f_id'],
                'f_name' => (string)($row['f_name'] ?? ''),
            ];
        }
        return $out;
    }

    private function stateExists(int $state): bool
    {
        if ($state <= 0) {
            return false;
        }
        $row = $this->db->select(
            'SELECT f_id FROM c_storages_state WHERE f_id = ? LIMIT 1',
            'i',
            [$state]
        )->fetch_assoc();
        return $row !== null;
    }
}
