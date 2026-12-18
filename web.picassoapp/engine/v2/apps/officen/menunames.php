<?php
# © 2026 , Kudryashov Vasili

require_once __DIR__ . '/index.php';

class Menunames extends Auth
{
    private const SAVE_RULES = [
        'f_id' => 'integer|nullable',
        'f_name' => 'string|required|max:32',
        'f_dateStart' => 'nullable|string|max:16',
        'f_dateEnd' => 'nullable|string|max:16',
        'f_comment' => 'nullable|string|max:128',
        'f_enabled' => 'integer|nullable',
    ];

    private function normalizeDate($value): ?string
    {
        $raw = trim((string)($value ?? ''));
        if ($raw === '') {
            return null;
        }
        $dt = DateTime::createFromFormat('Y-m-d', $raw);
        if (!$dt || $dt->format('Y-m-d') !== $raw) {
            dieWithCode(Translator::t('Invalid date'));
        }
        return $raw;
    }

    private function rowById(int $id): ?array
    {
        $row = $this->select(
            'SELECT f_id,
                    COALESCE(f_name, \'\') AS f_name,
                    f_dateStart,
                    f_dateEnd,
                    COALESCE(f_comment, \'\') AS f_comment,
                    COALESCE(f_enabled, 0) AS f_enabled
             FROM c_menu_names
             WHERE f_id = ?',
            'i',
            [$id]
        )->fetch_assoc();

        if (!$row) {
            return null;
        }

        return [
            'f_id' => (int)$row['f_id'],
            'f_name' => (string)$row['f_name'],
            'f_dateStart' => $row['f_dateStart'] ? (string)$row['f_dateStart'] : '',
            'f_dateEnd' => $row['f_dateEnd'] ? (string)$row['f_dateEnd'] : '',
            'f_comment' => (string)$row['f_comment'],
            'f_enabled' => (int)$row['f_enabled'] === 1 ? 1 : 0,
        ];
    }

    public function Get($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        if ($id <= 0) {
            $this->result['row'] = [
                'f_id' => 0,
                'f_name' => '',
                'f_dateStart' => '',
                'f_dateEnd' => '',
                'f_comment' => '',
                'f_enabled' => 1,
            ];
            $this->echoResult();
            return;
        }

        $row = $this->rowById($id);
        if ($row === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }

        $this->result['row'] = $row;
        $this->echoResult();
    }

    public function Save($params)
    {
        $data = $this->ValidateParams($params, self::SAVE_RULES);

        $name = trim((string)$data->f_name);
        if ($name === '') {
            dieWithCode(Translator::t('Name is required'));
        }

        $dateStart = $this->normalizeDate($data->f_dateStart ?? '');
        $dateEnd = $this->normalizeDate($data->f_dateEnd ?? '');
        if ($dateStart !== null && $dateEnd !== null && $dateEnd < $dateStart) {
            dieWithCode(Translator::t('End date must be after start date'));
        }

        $id = (int)($data->f_id ?? 0);
        $dup = $this->select(
            'SELECT f_id FROM c_menu_names WHERE LOWER(f_name) = LOWER(?) AND f_id <> ? LIMIT 1',
            'si',
            [$name, $id]
        )->fetch_assoc();
        if ($dup) {
            dieWithCode(Translator::t('Duplicate name'));
        }

        $record = [
            'f_name' => $name,
            'f_dateStart' => $dateStart,
            'f_dateEnd' => $dateEnd,
            'f_comment' => trim((string)($data->f_comment ?? '')),
            'f_enabled' => !empty($data->f_enabled) ? 1 : 0,
        ];

        if ($id <= 0) {
            $id = (int)$this->insert('c_menu_names', $record);
        } else {
            if ($this->rowById($id) === null) {
                dieWithCode(Translator::t('Record not found'), 404);
            }
            $this->update('c_menu_names', $record, $id);
        }

        $this->result['row'] = $this->rowById($id);
        $this->result['f_id'] = $id;
        $this->echoResult();
    }

    public function Remove($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        if ($id <= 0) {
            dieWithCode(Translator::t('Id is required'));
        }

        if ($this->rowById($id) === null) {
            dieWithCode(Translator::t('Record not found'), 404);
        }

        $qrRows = $this->select(
            'SELECT f_id, f_image_avif, f_image_webp, f_image_jpeg, f_thumb_webp, f_thumb_jpeg
             FROM c_qrmenu
             WHERE f_menu = ?',
            'i',
            [$id]
        )->fetch_all(MYSQLI_ASSOC);

        if ($qrRows) {
            $qrIds = [];
            foreach ($qrRows as $row) {
                $qrIds[] = (int)$row['f_id'];
                $this->unlinkQrMediaRow($row);
            }
            $qrIds = array_values(array_filter($qrIds, static fn(int $v) => $v > 0));
            if ($qrIds) {
                $inList = implode(',', $qrIds);
                $this->select(
                    "DELETE tr FROM c_qrmenu_block_items_tr tr
                     INNER JOIN c_qrmenu_block_items bi ON bi.f_id = tr.f_item_id
                     WHERE bi.f_qrmenu_id IN ($inList)",
                    '',
                    [],
                    true
                );
                $this->select(
                    "DELETE FROM c_qrmenu_block_items WHERE f_qrmenu_id IN ($inList)",
                    '',
                    [],
                    true
                );
            }
            $this->select('DELETE FROM c_qrmenu WHERE f_menu = ?', 'i', [$id], true);
        }

        $this->select('DELETE FROM c_menu WHERE f_menu = ?', 'i', [$id], true);
        $this->select('DELETE FROM c_menu_names_tr WHERE f_menu_id = ?', 'i', [$id], true);
        $this->delete('c_menu_names', $id);
        $this->echoResult();
    }

    /** Best-effort remove of QR image files referenced by a c_qrmenu row. */
    private function unlinkQrMediaRow(array $row): void
    {
        $dirs = [];
        $engineRoot = realpath(__DIR__ . '/../../..');
        if ($engineRoot !== false) {
            $dirs[] = dirname($engineRoot) . DIRECTORY_SEPARATOR . 'media' . DIRECTORY_SEPARATOR . 'qrmenu';
            $repo = dirname(dirname($engineRoot));
            $dirs[] = $repo . DIRECTORY_SEPARATOR . 'web.qrmenu.only' . DIRECTORY_SEPARATOR . 'site'
                . DIRECTORY_SEPARATOR . 'media' . DIRECTORY_SEPARATOR . 'qrmenu';
        }
        $dirs[] = __DIR__ . '/../../../../media/qrmenu';

        foreach (['f_image_avif', 'f_image_webp', 'f_image_jpeg', 'f_thumb_webp', 'f_thumb_jpeg'] as $key) {
            $name = basename(str_replace('\\', '/', trim((string)($row[$key] ?? ''))));
            if ($name === '' || $name === '.' || $name === '..') {
                continue;
            }
            foreach ($dirs as $dir) {
                $path = $dir . DIRECTORY_SEPARATOR . $name;
                if (!is_file($path)) {
                    continue;
                }
                $prev = set_error_handler(static function () {
                    return true;
                });
                try {
                    unlink($path);
                } finally {
                    if ($prev !== null) {
                        set_error_handler($prev);
                    } else {
                        restore_error_handler();
                    }
                }
            }
        }
    }
}
