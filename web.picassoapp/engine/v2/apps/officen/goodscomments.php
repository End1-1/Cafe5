<?php
# © 2026 , Kudryashov Vasili

require_once __DIR__ . '/index.php';

class Goodscomments extends Auth
{
    private const SAVE_RULES = [
        'f_id' => 'integer|nullable',
        'f_name' => 'string|required|max:255',
    ];

    private function rowById(int $id): ?array
    {
        $row = $this->select(
            'SELECT f_id, COALESCE(f_name, \'\') AS f_name FROM c_goods_comment WHERE f_id = ?',
            'i',
            [$id]
        )->fetch_assoc();

        return $row ?: null;
    }

    public function Get($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        if ($id <= 0) {
            $this->result['row'] = [
                'f_id' => 0,
                'f_name' => '',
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

        $record = [
            'f_name' => $name,
        ];

        $id = (int)($data->f_id ?? 0);
        if ($id <= 0) {
            $id = (int)$this->insert('c_goods_comment', $record);
        } else {
            if ($this->rowById($id) === null) {
                dieWithCode(Translator::t('Record not found'), 404);
            }
            $this->update('c_goods_comment', $record, $id);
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

        $this->delete('c_goods_comment', $id);
        $this->echoResult();
    }
}
