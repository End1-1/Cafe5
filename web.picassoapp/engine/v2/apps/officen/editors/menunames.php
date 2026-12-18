<?php
# © 2026 , Kudryashov Vasili

class MenuNames
{
    private Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        unset($params);

        $sql = <<<SQL
        SELECT f_id,
               COALESCE(f_name, '') AS f_name,
               f_dateStart,
               f_dateEnd,
               COALESCE(f_enabled, 0) AS f_enabled,
               COALESCE(f_comment, '') AS f_comment
        FROM c_menu_names
        ORDER BY f_name, f_id
        SQL;

        $raw = $this->db->select($sql)->fetch_all(MYSQLI_ASSOC);
        $rows = [];
        foreach ($raw as $r) {
            $rows[] = [
                (int)$r['f_id'],
                (string)$r['f_name'],
                $r['f_dateStart'] ? (string)$r['f_dateStart'] : '',
                $r['f_dateEnd'] ? (string)$r['f_dateEnd'] : '',
                (int)$r['f_enabled'] === 1 ? Translator::t('Yes') : Translator::t('No'),
                (string)$r['f_comment'],
            ];
        }

        return [
            'rows' => $rows,
            'toolbar' => ['new' => true, 'delete' => true, 'reload' => true],
            'headers' => [
                Translator::t('Code'),
                Translator::t('Name'),
                Translator::t('Start date'),
                Translator::t('End date'),
                Translator::t('Enabled'),
                Translator::t('Comment'),
            ],
        ];
    }
}
