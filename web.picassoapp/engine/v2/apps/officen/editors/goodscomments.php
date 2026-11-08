<?php
# © 2026 , Kudryashov Vasili

class GoodsComments
{
    private Auth $db;

    public function __construct(Auth $db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $sql = <<<SQL
        SELECT f_id, COALESCE(f_name, '') AS f_name
        FROM c_goods_comment
        ORDER BY f_name, f_id
        SQL;

        $raw = $this->db->select($sql)->fetch_all(MYSQLI_ASSOC);
        $rows = [];
        foreach ($raw as $r) {
            $rows[] = [
                (int)$r['f_id'],
                (string)$r['f_name'],
            ];
        }

        return [
            'rows' => $rows,
            'toolbar' => ['new' => true, 'delete' => true, 'reload' => true],
            'headers' => [
                Translator::t('Code'),
                Translator::t('Name'),
            ],
        ];
    }
}
