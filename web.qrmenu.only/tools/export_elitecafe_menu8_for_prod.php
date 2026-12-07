<?php
/**
 * Export elitecafe menu 8 (wash_menu1_import) as SQL dump for production.
 *
 * Usage:
 *   php export_elitecafe_menu8_for_prod.php
 *   php export_elitecafe_menu8_for_prod.php --out path/to/file.sql
 */
declare(strict_types=1);

$cnfPath = dirname(__DIR__, 2) . '/web.picassoapp/engine/cnf.php';
if (!is_file($cnfPath)) {
    fwrite(STDERR, "cnf not found: {$cnfPath}\n");
    exit(1);
}
require $cnfPath;

$host = $dbhost;
$user = $dbuser;
$pass = $dbpass;
$target = 'elitecafe';
$menuId = 8;
$markerLike1 = '%"wash_menu1_import":1%';
$markerLike2 = '%"wash_menu1_import": 1%';

$out = null;
foreach ($argv ?? [] as $i => $arg) {
    if ($arg === '--out' && isset($argv[$i + 1])) {
        $out = $argv[$i + 1];
    }
}
if ($out === null) {
    $out = __DIR__ . '/dumps/elitecafe_menu8_wash_import.sql';
}

$pdo = new PDO(
    "mysql:host={$host};port=3306;dbname={$target};charset=utf8mb4",
    $user,
    $pass,
    [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]
);

$menuName = $pdo->query("SELECT f_id, f_name, f_enabled, f_comment FROM c_menu_names WHERE f_id = {$menuId}")->fetch();
if (!$menuName) {
    fwrite(STDERR, "c_menu_names.f_id={$menuId} missing\n");
    exit(1);
}

$groups = $pdo->query(
    "SELECT * FROM c_groups
     WHERE f_data LIKE " . $pdo->quote($markerLike1) . "
        OR f_data LIKE " . $pdo->quote($markerLike2) . "
     ORDER BY f_id"
)->fetchAll();
if (!$groups) {
    fwrite(STDERR, "No wash_menu1_import groups found. Run import first.\n");
    exit(1);
}
$groupIds = array_map(static fn($r) => (int)$r['f_id'], $groups);
$inGroups = implode(',', $groupIds);

$goods = $pdo->query(
    "SELECT * FROM c_goods
     WHERE f_data LIKE " . $pdo->quote($markerLike1) . "
        OR f_data LIKE " . $pdo->quote($markerLike2) . "
     ORDER BY f_id"
)->fetchAll();
$goodsIds = array_map(static fn($r) => (int)$r['f_id'], $goods);
$inGoods = $goodsIds ? implode(',', $goodsIds) : '0';

$groupsTr = $pdo->query("SELECT * FROM c_groups_tr WHERE f_group_id IN ($inGroups) ORDER BY f_group_id, f_lang")->fetchAll();
$goodsTr = $pdo->query("SELECT * FROM c_goods_tr WHERE f_goods_id IN ($inGoods) ORDER BY f_goods_id, f_lang")->fetchAll();
$menuRows = $pdo->query("SELECT * FROM c_menu WHERE f_menu = {$menuId} ORDER BY f_id")->fetchAll();

function sql_quote($v): string
{
    if ($v === null) {
        return 'NULL';
    }
    if (is_bool($v)) {
        return $v ? '1' : '0';
    }
    if (is_int($v) || is_float($v)) {
        return (string)$v;
    }
    $s = (string)$v;
    return "'" . str_replace(["\\", "'", "\0", "\n", "\r", "\x1a"], ["\\\\", "\\'", '\\0', '\\n', '\\r', '\\Z'], $s) . "'";
}

function sql_insert(string $table, array $rows, ?array $cols = null): string
{
    if (!$rows) {
        return "-- no rows for {$table}\n";
    }
    if ($cols === null) {
        $cols = array_keys($rows[0]);
    }
    $colList = '`' . implode('`, `', $cols) . '`';
    $chunks = [];
    foreach ($rows as $row) {
        $vals = [];
        foreach ($cols as $c) {
            $vals[] = sql_quote($row[$c] ?? null);
        }
        $chunks[] = '(' . implode(',', $vals) . ')';
    }
    return "INSERT INTO `{$table}` ({$colList}) VALUES\n" . implode(",\n", $chunks) . ";\n";
}

$generated = date('Y-m-d H:i:s');
$lines = [];
$lines[] = "-- elitecafe menu {$menuId} import from wash (f_menu=1)";
$lines[] = "-- Generated: {$generated}";
$lines[] = "-- Source DB: {$target}";
$lines[] = "-- Groups: " . count($groups) . ", goods: " . count($goods) . ", menu rows: " . count($menuRows);
$lines[] = "--";
$lines[] = "-- Restore:";
$lines[] = "--   mysql --default-character-set=utf8mb4 -u... -p YOURDB < elitecafe_menu8_wash_import.sql";
$lines[] = "--";
$lines[] = "-- Notes:";
$lines[] = "--   - Uses explicit f_id from local elitecafe (check no collisions on prod).";
$lines[] = "--   - c_goods.f_storeid = f_id; c_menu.f_store = 1.";
$lines[] = "--   - Re-run safe: cleanup by marker wash_menu1_import + menu {$menuId}.";
$lines[] = "";
$lines[] = "SET NAMES utf8mb4;";
$lines[] = "SET FOREIGN_KEY_CHECKS=0;";
$lines[] = "START TRANSACTION;";
$lines[] = "";
$lines[] = "-- Ensure menu name exists";
$lines[] = "INSERT INTO `c_menu_names` (`f_id`, `f_name`, `f_enabled`, `f_comment`) VALUES ("
    . (int)$menuName['f_id'] . ", "
    . sql_quote($menuName['f_name']) . ", "
    . (int)($menuName['f_enabled'] ?? 1) . ", "
    . sql_quote($menuName['f_comment'] ?? 'Imported from wash f_menu=1')
    . ") ON DUPLICATE KEY UPDATE `f_name`=VALUES(`f_name`), `f_enabled`=VALUES(`f_enabled`);";
$lines[] = "";
$lines[] = "-- Cleanup previous wash_menu1_import / menu {$menuId}";
$lines[] = "DELETE FROM `c_menu` WHERE `f_menu` = {$menuId};";
$lines[] = "DELETE gtr FROM `c_goods_tr` gtr";
$lines[] = "  INNER JOIN `c_goods` g ON g.f_id = gtr.f_goods_id";
$lines[] = "  WHERE g.f_data LIKE '%\"wash_menu1_import\":1%' OR g.f_data LIKE '%\"wash_menu1_import\": 1%';";
$lines[] = "DELETE FROM `c_goods` WHERE f_data LIKE '%\"wash_menu1_import\":1%' OR f_data LIKE '%\"wash_menu1_import\": 1%';";
$lines[] = "DELETE gtr FROM `c_groups_tr` gtr";
$lines[] = "  INNER JOIN `c_groups` gr ON gr.f_id = gtr.f_group_id";
$lines[] = "  WHERE gr.f_data LIKE '%\"wash_menu1_import\":1%' OR gr.f_data LIKE '%\"wash_menu1_import\": 1%';";
$lines[] = "DELETE FROM `c_groups` WHERE f_data LIKE '%\"wash_menu1_import\":1%' OR f_data LIKE '%\"wash_menu1_import\": 1%';";
$lines[] = "";

$groupCols = ['f_id', 'f_parent', 'f_name', 'f_taxdept', 'f_adgcode', 'f_order', 'f_qr_layout', 'f_chargevalue', 'f_class', 'f_color', 'f_image', 'f_data'];
$lines[] = "-- c_groups";
$lines[] = sql_insert('c_groups', $groups, $groupCols);

$lines[] = "-- c_groups_tr";
$lines[] = sql_insert('c_groups_tr', $groupsTr, ['f_group_id', 'f_lang', 'f_name']);

$goodsCols = [
    'f_id', 'f_type', 'f_group', 'f_supplier', 'f_unit', 'f_name', 'f_saleprice', 'f_lastinputprice',
    'f_lowlevel', 'f_group1', 'f_group2', 'f_group3', 'f_group4', 'f_saleprice2', 'f_enabled',
    'f_scancode', 'f_service', 'f_description', 'f_storeid', 'f_wholenumber', 'f_weight',
    'f_storeinputbeforesale', 'f_complectout', 'f_iscomplect', 'f_acc', 'f_price_margin',
    'f_base_currency', 'f_adg', 'f_price_margin2', 'f_ascode', 'f_weblink', 'f_queue',
    'f_component_exit', 'f_nospecial_price', 'f_qtybox', 'f_candiscount', 'f_fiscalname',
    'f_production', 'f_autodiscount', 'f_color', 'f_emark_required', 'f_data', 'f_store_doc',
];
$lines[] = "-- c_goods";
$lines[] = sql_insert('c_goods', $goods, $goodsCols);

$lines[] = "-- c_goods_tr";
$lines[] = sql_insert('c_goods_tr', $goodsTr, ['f_goods_id', 'f_lang', 'f_name', 'f_description']);

$menuCols = ['f_menu', 'f_dish', 'f_price', 'f_store', 'f_print1', 'f_print2', 'f_state', 'f_recent'];
// omit f_id so prod gets fresh menu row ids; dish refs stay explicit
$menuForInsert = [];
foreach ($menuRows as $m) {
    $menuForInsert[] = [
        'f_menu' => (int)$m['f_menu'],
        'f_dish' => (int)$m['f_dish'],
        'f_price' => $m['f_price'],
        'f_store' => 1,
        'f_print1' => $m['f_print1'],
        'f_print2' => $m['f_print2'],
        'f_state' => (int)($m['f_state'] ?? 1),
        'f_recent' => (int)($m['f_recent'] ?? 0),
    ];
}
$lines[] = "-- c_menu (f_menu={$menuId}, f_store=1)";
$lines[] = sql_insert('c_menu', $menuForInsert, $menuCols);

$lines[] = "COMMIT;";
$lines[] = "SET FOREIGN_KEY_CHECKS=1;";
$lines[] = "";

$dir = dirname($out);
if (!is_dir($dir)) {
    mkdir($dir, 0777, true);
}
file_put_contents($out, implode("\n", $lines));
echo "Wrote {$out}\n";
echo "groups=" . count($groups) . " goods=" . count($goods) . " menu=" . count($menuRows) . "\n";
