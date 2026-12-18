<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-01-17 13:29:36
# Last Modified: 2026-01-17 13:29:39
require_once __DIR__ . "/index.php";

class Editors extends Auth
{
    private array $allowedEditors = [
        "form_workstations" => "Workstations",
        "form_cashsessions" => "CashSessions",
        "form_store_documents" => "StoreDocuments",
        "form_store_moves" => "StoreMoves",
        "form_stock" => "Stock",
        "form_inventory_documents" => "StoreInventory",
        "form_sold_items" => "SoldItems",
        "form_consumed_goods" => "ConsumedGoods",
        "form_summary" => "Summary",
        "form_debts" => "Debts",
        "form_revenue" => "Revenue",
        "form_salary" => "Salary",
        "form_order_in_progress" => "OrderInProgress",
        "form_groups_of_goods" => "GoodsGroup",
        "form_service_values" => "ServiceValues",
        "form_tables" => "Tables",
        "form_ax_restaurants" => "AxRestaurants",
        "form_fiscal_machines" => "FiscalMachines",
        "form_cashboxes" => "CashBoxes",
        "form_payment_types" => "PaymentTypes",
        "form_api_keys" => "ApiKeys",
        "form_cash_discrepancies" => "CashDiscrepancies",
        "form_printers" => "Printers",
        "form_print_aliases" => "PrintAliases",
        "form_storages" => "Storages",
        "form_goods_comments" => "GoodsComments",
        "form_menu_names" => "MenuNames",
    ];

    private function validate($params)
    {
        if (empty($params->editor)) {
            dieWithCode("Editor not specified");
        }

        if (!array_key_exists($params->editor, $this->allowedEditors)) {
            dieWithCode("Access denied for editor");
        }

        $className = $this->allowedEditors[$params->editor];
        $fileName = __DIR__ . "/editors/" . strtolower($className) . ".php";

        if (!file_exists($fileName)) {
            dieWithCode("Editor handler not found");
        }

        require_once $fileName;
    }

    public function GetAll($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        $this->result = array_merge($class->get($params), $this->result);
        $this->echoResult();
    }

    public function GetItem($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        $this->result = array_merge($class->GetItem($params), $this->result);
        $this->echoResult();
    }

    public function Save($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'save')) {
            dieWithCode(Translator::t('Save is not supported for this editor'));
        }

        $this->result = array_merge($class->save($params), $this->result);
        $this->echoResult();
    }

    public function Remove($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'delete')) {
            dieWithCode(Translator::t('Delete is not supported for this editor'));
        }

        $this->result = array_merge($class->delete($params), $this->result);
        $this->echoResult();
    }

    public function ListSaleDocs($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'listSaleDocs')) {
            dieWithCode(Translator::t('List sale docs is not supported for this editor'));
        }

        $this->result = array_merge($class->listSaleDocs($params), $this->result);
        $this->echoResult();
    }

    public function RecalcSale($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'recalcSale')) {
            dieWithCode(Translator::t('Recalc sale is not supported for this editor'));
        }

        $this->result = array_merge($class->recalcSale($params), $this->result);
        $this->echoResult();
    }

    public function RecalcSalesBatch($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'recalcSalesBatch')) {
            dieWithCode(Translator::t('Recalc sales batch is not supported for this editor'));
        }

        $result = $class->recalcSalesBatch($params);
        if (is_array($result)) {
            $this->result = array_merge($result, $this->result);
            $this->echoResult();
        }
    }

    public function ByOrders($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'byOrders')) {
            dieWithCode(Translator::t('By orders is not supported for this editor'));
        }

        $this->result = array_merge($class->byOrders($params), $this->result);
        $this->echoResult();
    }

    public function ByCogs($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'byCogs')) {
            dieWithCode(Translator::t('By COGS is not supported for this editor'));
        }

        $this->result = array_merge($class->byCogs($params), $this->result);
        $this->echoResult();
    }

    public function Recipe($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'recipe')) {
            dieWithCode(Translator::t('Recipe is not supported for this editor'));
        }

        $this->result = array_merge($class->recipe($params), $this->result);
        $this->echoResult();
    }

    public function CorrectCogsList($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'correctCogsList')) {
            dieWithCode(Translator::t('COGS correction is not supported for this editor'));
        }

        $this->result = array_merge($class->correctCogsList($params), $this->result);
        $this->echoResult();
    }

    public function CorrectCogsItemPlan($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'correctCogsItemPlan')) {
            dieWithCode(Translator::t('COGS correction is not supported for this editor'));
        }

        $this->result = array_merge($class->correctCogsItemPlan($params), $this->result);
        $this->echoResult();
    }

    public function CorrectCogsApplyItem($params)
    {
        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'correctCogsApplyItem')) {
            dieWithCode(Translator::t('COGS correction is not supported for this editor'));
        }

        $this->result = array_merge($class->correctCogsApplyItem($params), $this->result);
        $this->echoResult();
    }

    /**
     * Mark all unfinished kitchen lines as served (order-in-progress report). Superadmin only.
     */
    public function ClearOrders($params)
    {
        if ((int)($this->user["f_group"] ?? 0) !== 1) {
            dieWithCode(Translator::t("Access denied"));
        }

        $this->validate($params);

        $className = $this->allowedEditors[$params->editor];
        $class = new $className($this);

        if (!method_exists($class, 'clearOrders')) {
            dieWithCode(Translator::t('Clear orders is not supported for this editor'));
        }

        $this->result = array_merge($class->clearOrders($params), $this->result);
        $this->echoResult();
    }
}
