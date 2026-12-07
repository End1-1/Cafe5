<?php
# © 2026 , Kudryashov Vasili

class FiscalMachines
{
    private Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $sql = <<<SQL
        SELECT f_id,
               COALESCE(f_name, '') AS f_name,
               COALESCE(f_ip, '') AS f_ip,
               COALESCE(f_port, 0) AS f_port,
               COALESCE(f_default_dept, 1) AS f_default_dept,
               COALESCE(f_external_pos, 0) AS f_external_pos,
               COALESCE(f_idram_ext_pos, 0) AS f_idram_ext_pos,
               COALESCE(f_auto_fiscal, 0) AS f_auto_fiscal,
               COALESCE(f_simple_fiscal, 0) AS f_simple_fiscal,
               CASE
                 WHEN COALESCE(f_work_hours, 0) = 1 AND f_work_from IS NOT NULL AND f_work_to IS NOT NULL
                 THEN CONCAT(DATE_FORMAT(f_work_from, '%H:%i'), '–', DATE_FORMAT(f_work_to, '%H:%i'))
                 ELSE ''
               END AS f_work_hours_label
        FROM fiscal_machine
        ORDER BY f_name, f_id
        SQL;

        return [
            'rows' => $this->db->select($sql)->fetch_all(MYSQLI_NUM),
            'toolbar' => ['new' => true, 'delete' => true, 'reload' => true],
            'headers' => [
                Translator::t('Code'),
                Translator::t('Name'),
                Translator::t('IP'),
                Translator::t('Port'),
                Translator::t('Բաժին (dep)'),
                Translator::t('External POS'),
                Translator::t('Idram external POS'),
                Translator::t('Mandatory fiscal print'),
                Translator::t('Պարզ ՀԴՄ'),
                Translator::t('Working hours'),
            ],
        ];
    }

    public function GetItem($params)
    {
        $id = (int)($params->id ?? $params->f_id ?? 0);
        if ($id <= 0) {
            return [
                'title' => Translator::t('Fiscal machine'),
                'row' => $this->emptyRow(),
            ];
        }

        $row = $this->rowById($id);
        if ($row === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }

        return [
            'title' => Translator::t('Fiscal machine'),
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

        $ip = trim((string)($params->f_ip ?? ''));
        if (mb_strlen($ip) > 24) {
            dieWithCode(Translator::t('IP is too long'));
        }

        $password = trim((string)($params->f_password ?? ''));
        $opPin = trim((string)($params->f_op_pin ?? ''));
        $opPass = trim((string)($params->f_op_pass ?? ''));
        if (mb_strlen($password) > 16 || mb_strlen($opPin) > 16 || mb_strlen($opPass) > 16) {
            dieWithCode(Translator::t('Password is too long'));
        }

        $simpleFiscal = ((int)($params->f_simple_fiscal ?? 0)) === 1;
        $defaultDept = (int)($params->f_default_dept ?? 1);
        if ($simpleFiscal && $defaultDept <= 0) {
            dieWithCode(Translator::t('Պարզ ՀԴՄ: բաժին (dep) must be greater than zero'));
        }

        $workHours = ((int)($params->f_work_hours ?? 0)) === 1;
        $workFrom = $this->normalizeTime($params->f_work_from ?? null);
        $workTo = $this->normalizeTime($params->f_work_to ?? null);
        if ($workHours) {
            if ($workFrom === null || $workTo === null) {
                dieWithCode(Translator::t('Working hours from/to are required'));
            }
        } else {
            $workFrom = null;
            $workTo = null;
        }

        $record = [
            'f_name' => $name,
            'f_ip' => $ip,
            'f_port' => (int)($params->f_port ?? 0),
            'f_password' => $password,
            'f_op_pin' => $opPin,
            'f_op_pass' => $opPass,
            'f_external_pos' => ((int)($params->f_external_pos ?? 0)) === 1 ? 1 : 0,
            'f_idram_ext_pos' => ((int)($params->f_idram_ext_pos ?? 0)) === 1 ? 1 : 0,
            'f_auto_fiscal' => ((int)($params->f_auto_fiscal ?? 0)) === 1 ? 1 : 0,
            'f_default_dept' => $defaultDept,
            'f_simple_fiscal' => $simpleFiscal ? 1 : 0,
            'f_work_hours' => $workHours ? 1 : 0,
            'f_work_from' => $workFrom,
            'f_work_to' => $workTo,
        ];

        if ($id <= 0) {
            $id = (int)$this->db->insert('fiscal_machine', $record);
        } else {
            if ($this->rowById($id) === null) {
                dieWithCode(Translator::t('Record not found'), 404);
            }
            $this->db->update('fiscal_machine', $record, $id);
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

        $used = $this->db->select(
            "SELECT f_id, f_name FROM workstations
             WHERE CAST(JSON_VALUE(f_config, '$.f_fiscal_machine_id') AS UNSIGNED) = ?
             ORDER BY f_name, f_id",
            'i',
            [$id]
        )->fetch_all(MYSQLI_ASSOC);

        if (!empty($used)) {
            $names = array_map(static fn($row) => (string)($row['f_name'] ?? $row['f_id']), $used);
            dieWithCode(Translator::t('Fiscal machine is used by workstation') . ': ' . implode(', ', $names));
        }

        $this->db->delete('fiscal_machine', $id);

        return [
            'message' => Translator::t('Deleted'),
        ];
    }

    private function emptyRow(): array
    {
        return [
            'f_id' => 0,
            'f_name' => '',
            'f_ip' => '',
            'f_port' => 0,
            'f_password' => '',
            'f_op_pin' => '',
            'f_op_pass' => '',
            'f_external_pos' => 0,
            'f_idram_ext_pos' => 0,
            'f_auto_fiscal' => 0,
            'f_default_dept' => 1,
            'f_simple_fiscal' => 0,
            'f_work_hours' => 0,
            'f_work_from' => '09:00:00',
            'f_work_to' => '23:00:00',
        ];
    }

    private function rowById(int $id): ?array
    {
        $row = $this->db->select(
            'SELECT f_id, f_name, f_ip, f_port, f_password, f_op_pin, f_op_pass, f_external_pos, f_idram_ext_pos,
                    f_auto_fiscal, f_default_dept, f_simple_fiscal, f_work_hours, f_work_from, f_work_to
             FROM fiscal_machine WHERE f_id = ?',
            'i',
            [$id]
        )->fetch_assoc();

        if ($row === null) {
            return null;
        }

        $row['f_id'] = (int)$row['f_id'];
        $row['f_port'] = (int)$row['f_port'];
        $row['f_external_pos'] = (int)$row['f_external_pos'];
        $row['f_idram_ext_pos'] = (int)$row['f_idram_ext_pos'];
        $row['f_auto_fiscal'] = (int)($row['f_auto_fiscal'] ?? 0);
        $row['f_default_dept'] = (int)$row['f_default_dept'];
        $row['f_simple_fiscal'] = (int)($row['f_simple_fiscal'] ?? 0);
        $row['f_work_hours'] = (int)($row['f_work_hours'] ?? 0);
        $row['f_name'] = (string)($row['f_name'] ?? '');
        $row['f_ip'] = (string)($row['f_ip'] ?? '');
        $row['f_password'] = (string)($row['f_password'] ?? '');
        $row['f_op_pin'] = (string)($row['f_op_pin'] ?? '');
        $row['f_op_pass'] = (string)($row['f_op_pass'] ?? '');
        $row['f_work_from'] = $this->formatTimeForClient($row['f_work_from'] ?? null) ?? '09:00:00';
        $row['f_work_to'] = $this->formatTimeForClient($row['f_work_to'] ?? null) ?? '23:00:00';

        return $row;
    }

    private function normalizeTime($value): ?string
    {
        if ($value === null) {
            return null;
        }
        $s = trim((string)$value);
        if ($s === '') {
            return null;
        }
        if (preg_match('/^(\d{1,2}):(\d{2})(?::(\d{2}))?$/', $s, $m) !== 1) {
            dieWithCode(Translator::t('Invalid working hours time'));
        }
        $h = (int)$m[1];
        $i = (int)$m[2];
        $sec = isset($m[3]) ? (int)$m[3] : 0;
        if ($h > 23 || $i > 59 || $sec > 59) {
            dieWithCode(Translator::t('Invalid working hours time'));
        }
        return sprintf('%02d:%02d:%02d', $h, $i, $sec);
    }

    private function formatTimeForClient($value): ?string
    {
        if ($value === null || $value === '') {
            return null;
        }
        $s = trim((string)$value);
        if (preg_match('/^(\d{1,2}):(\d{2})(?::(\d{2}))?$/', $s, $m) !== 1) {
            return null;
        }
        return sprintf('%02d:%02d:%02d', (int)$m[1], (int)$m[2], isset($m[3]) ? (int)$m[3] : 0);
    }
}
