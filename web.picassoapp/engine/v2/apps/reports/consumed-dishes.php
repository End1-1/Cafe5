<?php
# © 2026 , Kudryashov Vasili
# QTreeView report: sold dishes → consumed goods from calc queue.

require_once __DIR__ . "/report.php";
require_once __DIR__ . "/../officen/editors/consumedgoods.php";

class ConsumedDishes extends Report
{
    private ConsumedGoods $helper;

    public function __construct()
    {
        parent::__construct();
        $this->helper = new ConsumedGoods($this);
    }

    public function get($params)
    {
        if (!isset($params->summarize) || $params->summarize === '' || $params->summarize === null) {
            $params->summarize = 1;
        }
        $payload = $this->helper->getTreeReport($params);
        echo json_encode(
            [
                "status" => 1,
                "widget" => $payload["widget"],
                "cols" => $payload["cols"],
                "childcols" => $payload["childcols"],
                "rows" => $payload["rows"],
                "handler" => $payload["handler"] ?? [],
                "sum" => $payload["sum"],
                "sumspecial" => [],
                "filter" => $payload["filter"],
                "hiddencols" => $payload["hiddencols"] ?? [],
                "rowcolors" => [],
                "presentation" => "tree",
                "debug" => empty($params->debug) ? "" : "",
            ],
            JSON_UNESCAPED_UNICODE
        );
    }

    protected function widget()
    {
        return [
            "title" => Translator::t("Consumed goods"),
            "icon" => "goods_store.png",
            "version" => 2,
        ];
    }

    protected function columns()
    {
        return [];
    }

    protected function sumColumns()
    {
        return [];
    }

    protected function filter()
    {
        return [];
    }

    protected function rows()
    {
        return [];
    }
}
