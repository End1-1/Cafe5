<?php
# © 2025 , Kudryashov Vasili
# Created: 2026-01-15 09:44:39
# Last Modified: 2026-02-28 10:36:41
require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../officen/editors/workstation_config_base.php";
require_once __DIR__ . "/../officen/editors/workstation_config_common.php";
require_once __DIR__ . "/../officen/editors/workstation_config_waiter.php";
require_once __DIR__ . "/../officen/editors/workstation_config_shop.php";

class Workstation extends Auth
{
    public function GetConfig($params)
    {
        $type = (int)$params->type;
        $handler = $this->configHandlerForType($type);
        $initialConfig = $handler ? $handler->defaultConfigJson() : '{}';

        $fiscal = $this->select("select * from fiscal_machine")->fetch_all(MYSQLI_ASSOC);
        foreach ($fiscal as &$fiscalRow) {
            foreach (['f_id', 'f_port', 'f_default_dept', 'f_external_pos', 'f_idram_ext_pos', 'f_simple_fiscal', 'f_auto_fiscal', 'f_work_hours'] as $key) {
                if (array_key_exists($key, $fiscalRow)) {
                    $fiscalRow[$key] = (int)$fiscalRow[$key];
                }
            }
            foreach (['f_work_from', 'f_work_to'] as $timeKey) {
                if (!array_key_exists($timeKey, $fiscalRow) || $fiscalRow[$timeKey] === null || $fiscalRow[$timeKey] === '') {
                    $fiscalRow[$timeKey] = null;
                    continue;
                }
                $t = trim((string)$fiscalRow[$timeKey]);
                if (preg_match('/^(\d{1,2}):(\d{2})(?::(\d{2}))?$/', $t, $m) === 1) {
                    $fiscalRow[$timeKey] = sprintf('%02d:%02d:%02d', (int)$m[1], (int)$m[2], isset($m[3]) ? (int)$m[3] : 0);
                }
            }
        }
        unset($fiscalRow);

        // Shared common settings (type 5): one row for all hosts — do not create per-PC blanks
        // that would json_merge_patch-overwrite f_scale_dir / print_server with empty defaults.
        if ($type === 5) {
            $config = $this->select(
                "select f_id, f_type, f_station_account, f_name, ifnull(f_config, '{}') as f_config
                 from workstations where f_type = 5 order by f_id asc limit 1"
            )->fetch_assoc();
            if (!$config) {
                $this->select(
                    "insert into workstations (f_type, f_station_account, f_name, f_config) values (5, ?, ?, ?)",
                    "sss",
                    [(string)($params->station_account ?? ''), (string)($params->workstation ?? 'common'), $initialConfig],
                    true
                );
                $config = $this->select(
                    "select f_id, f_type, f_station_account, f_name, ifnull(f_config, '{}') as f_config
                     from workstations where f_type = 5 order by f_id asc limit 1"
                )->fetch_assoc();
            }
            if ($config) {
                $cfg = json_decode($config['f_config'] ?? '{}', true);
                if (!is_array($cfg)) {
                    $cfg = [];
                }
                $commonHandler = new WorkstationConfigCommon($this);
                $cfg = $commonHandler->withDefaults($cfg);
                $cfg = $this->enrichConfigNames($cfg);
                $config['f_config'] = json_encode($cfg, JSON_UNESCAPED_UNICODE);
                $this->result = array_merge($this->result, $config, ["fiscal" => $fiscal]);
            }
            $this->echoResult();
            return;
        }

        // 1. Проверяем, есть ли уже такая настройка
        $check = $this->select(
            "select f_id from workstations where f_name = ? and f_station_account = ? and f_type = ? limit 1",
            "ssi",
            [$params->workstation, $params->station_account, $type]
        )->fetch_assoc();

        // 2. Если не нашли — создаем запись со значениями по умолчанию для типа
        if (!$check) {
            $this->select(
                "insert ignore into workstations (f_type, f_station_account, f_name, f_config) values (?, ?, ?, ?)",
                "isss",
                [$type, $params->station_account, $params->workstation, $initialConfig],
                true
            );
        }

        // 3. Финальная выборка: shop/waiter + common (type 5), одна запись common
        $sqlconf = <<<EOD
        select
            w.f_id,
            w.f_type,
            w.f_station_account,
            w.f_name,
            ifnull(w.f_config, '{}') as f_station_config,
            json_detailed(json_merge_patch(
                ifnull(d.f_config, json_object()),
                ifnull(w.f_config, json_object())
            )) as f_config
        from workstations w
        left join (
            select f_config from workstations where f_type = 5 order by f_id asc limit 1
        ) d on 1 = 1
        where w.f_name = ?
          and w.f_station_account = ?
          and w.f_type = ?
        limit 1
    EOD;

        $config = $this->select(
            $sqlconf,
            "ssi",
            [$params->workstation, $params->station_account, $type]
        )->fetch_assoc();

        if ($config) {
            $cfg = json_decode($config['f_config'] ?? '{}', true);
            if (!is_array($cfg)) {
                $cfg = [];
            }
            // Shop/waiter configs are merged with common (type 5). Apply defaults per handler
            // separately, then merge — otherwise shop/waiter withDefaults() strips common keys
            // (print_server, scale patterns, …).
            if ($handler) {
                $commonHandler = new WorkstationConfigCommon($this);
                $commonCfg = $commonHandler->withDefaults($cfg);
                $typeCfg = $handler->withDefaults($cfg);
                $cfg = array_merge($commonCfg, $typeCfg);
            }
            if ($type === 1) {
                $stationCfg = json_decode($config['f_station_config'] ?? '{}', true);
                if (!is_array($stationCfg)) {
                    $stationCfg = [];
                }
                $cfg['newlook'] = (bool)($stationCfg['newlook'] ?? false);
            }
            unset($config['f_station_config']);
            $cfg = $this->enrichConfigNames($cfg);
            if ($type === 1) {
                $cfg = $this->sortWaiterPaymentTypes($cfg);
            }
            $config['f_config'] = json_encode($cfg, JSON_UNESCAPED_UNICODE);
            $printAliases = [];
            try {
                $printAliases = $this->select(
                    "SELECT f_alias, f_printer FROM d_print_aliases
                     WHERE LENGTH(TRIM(IFNULL(f_alias, ''))) > 0
                       AND LENGTH(TRIM(IFNULL(f_printer, ''))) > 0"
                )->fetch_all(MYSQLI_ASSOC);
            } catch (Exception $e) {
                $printAliases = [];
            }
            $this->result = array_merge($this->result, $config, [
                "fiscal" => $fiscal,
                "printaliases" => $printAliases,
            ]);
        }

        $this->echoResult();
    }

    private function configHandlerForType(int $type): ?WorkstationConfigBase
    {
        return match ($type) {
            1 => new WorkstationConfigWaiter($this),
            4 => new WorkstationConfigShop($this),
            5 => new WorkstationConfigCommon($this),
            default => null,
        };
    }

    /** @param array<string,mixed> $cfg */
    private function enrichConfigNames(array $cfg): array
    {
        $storeId = (int)($cfg['f_default_store_id'] ?? 0);
        if ($storeId > 0) {
            $row = $this->select(
                "select f_id, f_name from c_storages where f_id=?",
                "i",
                [$storeId]
            )->fetch_assoc();
            $cfg['f_default_store_name'] = $row['f_name'] ?? '';
        } else {
            $cfg['f_default_store_name'] = '';
        }

        $hallId = (int)($cfg['f_default_hall_id'] ?? 0);
        if ($hallId > 0) {
            $row = $this->select(
                "select f_id, f_name from h_halls where f_id=?",
                "i",
                [$hallId]
            )->fetch_assoc();
            $cfg['f_default_hall_name'] = $row['f_name'] ?? '';
        } else {
            $cfg['f_default_hall_name'] = '';
        }

        return $cfg;
    }

    /**
     * Waiter payment buttons follow cash_box.f_queue.
     * Smaller number is earlier. 0 stays after every numbered cashbox.
     *
     * @param array<string,mixed> $cfg
     * @return array<string,mixed>
     */
    private function sortWaiterPaymentTypes(array $cfg): array
    {
        try {
            $rows = $this->select(
                "SELECT f_id, COALESCE(f_queue, 0) AS f_queue FROM cash_box"
            )->fetch_all(MYSQLI_ASSOC);
        } catch (Throwable $e) {
            return $cfg;
        }

        $queue = [];
        foreach ($rows as $row) {
            $queue[(int)$row['f_id']] = max(0, (int)$row['f_queue']);
        }

        $indexed = [];
        foreach (array_values((array)($cfg['f_payment_types'] ?? [])) as $i => $id) {
            $id = (int)$id;
            if ($id > 0) {
                $indexed[] = ['id' => $id, 'i' => (int)$i];
            }
        }
        usort($indexed, static function (array $a, array $b) use ($queue): int {
            $qa = $queue[$a['id']] ?? 0;
            $qb = $queue[$b['id']] ?? 0;
            $ka = $qa > 0 ? $qa : 1000000;
            $kb = $qb > 0 ? $qb : 1000000;
            if ($ka !== $kb) {
                return $ka <=> $kb;
            }
            return $a['i'] <=> $b['i'];
        });
        $cfg['f_payment_types'] = array_map(static fn(array $row): int => $row['id'], $indexed);

        $queueOut = [];
        foreach ($queue as $id => $value) {
            $queueOut[(string)$id] = $value;
        }
        $cfg['f_payment_queue'] = (object)$queueOut;
        return $cfg;
    }
}
