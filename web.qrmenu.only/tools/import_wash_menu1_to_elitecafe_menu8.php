<?php
/**
 * Import wash.r_menu (f_menu=1, f_state=1) into elitecafe menu 8 (Elite Wash).
 * New group/goods ids (remap). Marker f_data={"wash_menu1_import":1}.
 * c_goods.f_storeid = c_goods.f_id; c_menu.f_store = 1.
 *
 * Usage:
 *   php import_wash_menu1_to_elitecafe_menu8.php
 *   php import_wash_menu1_to_elitecafe_menu8.php --force
 */
declare(strict_types=1);

$force = in_array('--force', $argv ?? [], true);

$cnfPath = dirname(__DIR__, 2) . '/web.picassoapp/engine/cnf.php';
if (!is_file($cnfPath)) {
    fwrite(STDERR, "cnf not found: {$cnfPath}\n");
    exit(1);
}
require $cnfPath;

$washName = 'wash';
$host = $dbhost;
$user = $dbuser;
$pass = $dbpass;
$target = 'elitecafe';
$menuId = 8;
$srcMenu = 1;
$marker = '{"wash_menu1_import":1}';

function pdo_connect(string $host, string $user, string $pass, string $db): PDO
{
    return new PDO(
        "mysql:host={$host};port=3306;dbname={$db};charset=utf8mb4",
        $user,
        $pass,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
}

function pick_name(?string $am, ?string $ru, ?string $en, string $fallback): string
{
    foreach ([$am, $ru, $en] as $v) {
        $t = trim((string)$v);
        if ($t !== '') {
            return $t;
        }
    }
    return $fallback;
}

$wash = pdo_connect($host, $user, $pass, $washName);
$dst = pdo_connect($host, $user, $pass, $target);

$menuRow = $dst->query("SELECT f_id, f_name FROM c_menu_names WHERE f_id = {$menuId}")->fetch();
if (!$menuRow) {
    fwrite(STDERR, "c_menu_names.f_id={$menuId} not found in {$target}\n");
    exit(1);
}

$existingMenuRows = (int)$dst->query("SELECT COUNT(*) FROM c_menu WHERE f_menu = {$menuId}")->fetchColumn();
$existingMarked = (int)$dst->query(
    "SELECT COUNT(*) FROM c_goods WHERE f_data LIKE '%\"wash_menu1_import\":1%' OR f_data LIKE '%\"wash_menu1_import\": 1%'"
)->fetchColumn();

if (($existingMenuRows > 0 || $existingMarked > 0) && !$force) {
    fwrite(STDERR, "Menu {$menuId} already has data (c_menu={$existingMenuRows}, marked goods={$existingMarked}). Use --force.\n");
    exit(1);
}

if ($force && ($existingMenuRows > 0 || $existingMarked > 0)) {
    echo "Force: removing previous wash_menu1_import / menu {$menuId}...\n";
    $dst->beginTransaction();
    $dst->exec("DELETE FROM c_menu WHERE f_menu = {$menuId}");
    $goodsIds = $dst->query(
        "SELECT f_id FROM c_goods WHERE f_data LIKE '%\"wash_menu1_import\":1%' OR f_data LIKE '%\"wash_menu1_import\": 1%'"
    )->fetchAll(PDO::FETCH_COLUMN);
    if ($goodsIds) {
        $in = implode(',', array_map('intval', $goodsIds));
        $dst->exec("DELETE FROM c_goods_images WHERE f_id IN ($in)");
        $dst->exec("DELETE FROM c_goods_tr WHERE f_goods_id IN ($in)");
        $dst->exec("DELETE FROM c_goods WHERE f_id IN ($in)");
    }
    $groupIds = $dst->query(
        "SELECT f_id FROM c_groups WHERE f_data LIKE '%\"wash_menu1_import\":1%' OR f_data LIKE '%\"wash_menu1_import\": 1%'"
    )->fetchAll(PDO::FETCH_COLUMN);
    if ($groupIds) {
        $in = implode(',', array_map('intval', $groupIds));
        $dst->exec("DELETE FROM c_groups_tr WHERE f_group_id IN ($in)");
        $dst->exec("DELETE FROM c_groups WHERE f_id IN ($in)");
    }
    $dst->commit();
}

$dst->beginTransaction();

$menuRows = $wash->query(
    "SELECT m.f_dish, m.f_price, m.f_print1, m.f_print2
     FROM r_menu m
     INNER JOIN (
       SELECT f_dish, MAX(f_id) AS max_id
       FROM r_menu
       WHERE f_menu = {$srcMenu} AND f_state = 1
       GROUP BY f_dish
     ) x ON x.max_id = m.f_id"
)->fetchAll();

$dishIds = array_values(array_unique(array_map(static fn($r) => (int)$r['f_dish'], $menuRows)));
if (!$dishIds) {
    $dst->rollBack();
    fwrite(STDERR, "No active dishes in wash.r_menu f_menu={$srcMenu}\n");
    exit(1);
}

$inDish = implode(',', $dishIds);
$dishes = $wash->query("SELECT * FROM r_dish WHERE f_id IN ($inDish)")->fetchAll();
$dishById = [];
foreach ($dishes as $d) {
    $dishById[(int)$d['f_id']] = $d;
}

$typeIds = [];
foreach ($dishes as $d) {
    $t = (int)($d['f_type'] ?? 0);
    if ($t > 0) {
        $typeIds[$t] = true;
    }
}
$typeIds = array_keys($typeIds);
$inType = $typeIds ? implode(',', $typeIds) : '0';
$types = $wash->query("SELECT * FROM r_dish_type WHERE f_id IN ($inType) AND COALESCE(f_active,1)=1")->fetchAll();

$typeMap = [];
$insGroup = $dst->prepare(
    "INSERT INTO c_groups (f_parent, f_name, f_order, f_class, f_color, f_data)
     VALUES (NULL, ?, ?, '1', ?, ?)"
);
$insGroupTr = $dst->prepare(
    "INSERT INTO c_groups_tr (f_group_id, f_lang, f_name) VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE f_name = VALUES(f_name)"
);

foreach ($types as $t) {
    $name = pick_name($t['f_am'] ?? null, $t['f_ru'] ?? null, $t['f_en'] ?? null, 'Type ' . $t['f_id']);
    $insGroup->execute([
        $name,
        $t['f_queue'] !== null ? (int)$t['f_queue'] : null,
        $t['f_bgColor'] !== null ? (int)$t['f_bgColor'] : null,
        $marker,
    ]);
    $newId = (int)$dst->lastInsertId();
    $typeMap[(int)$t['f_id']] = $newId;
    $ru = trim((string)($t['f_ru'] ?? ''));
    $en = trim((string)($t['f_en'] ?? ''));
    if ($ru !== '') {
        $insGroupTr->execute([$newId, 'ru', $ru]);
    }
    if ($en !== '') {
        $insGroupTr->execute([$newId, 'en', $en]);
    }
}
echo "Groups imported: " . count($typeMap) . "\n";

$usedScans = [];
foreach ($dst->query("SELECT f_scancode FROM c_goods WHERE f_scancode IS NOT NULL AND f_scancode <> ''")->fetchAll(PDO::FETCH_COLUMN) as $sc) {
    $usedScans[(string)$sc] = true;
}

$insGoods = $dst->prepare(
    "INSERT INTO c_goods (
        f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_scancode,
        f_description, f_queue, f_adg, f_emark_required, f_data
     ) VALUES (1, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
);
$updStoreId = $dst->prepare("UPDATE c_goods SET f_storeid = f_id WHERE f_id = ?");
$insGoodsTr = $dst->prepare(
    "INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name, f_description) VALUES (?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE f_name = VALUES(f_name), f_description = VALUES(f_description)"
);

$dishMap = [];
$priceByOldDish = [];
foreach ($menuRows as $row) {
    $priceByOldDish[(int)$row['f_dish']] = (float)$row['f_price'];
}

foreach ($dishIds as $oldDishId) {
    if (!isset($dishById[$oldDishId])) {
        continue;
    }
    $d = $dishById[$oldDishId];
    $oldType = (int)($d['f_type'] ?? 0);
    if (!isset($typeMap[$oldType])) {
        $insGroup->execute(['Imported ' . $oldType, null, null, $marker]);
        $typeMap[$oldType] = (int)$dst->lastInsertId();
    }
    $name = pick_name($d['f_am'] ?? null, $d['f_ru'] ?? null, $d['f_en'] ?? null, 'Dish ' . $oldDishId);
    $scan = trim((string)($d['f_scancode'] ?: $d['f_barcode'] ?: ''));
    if ($scan !== '' && isset($usedScans[$scan])) {
        $scan = null;
    } elseif ($scan !== '') {
        $usedScans[$scan] = true;
    } else {
        $scan = null;
    }

    $salePrice = $priceByOldDish[$oldDishId] ?? ($d['f_lastPrice'] !== null ? (float)$d['f_lastPrice'] : 0.0);

    $insGoods->execute([
        $typeMap[$oldType],
        $d['f_unit'] !== null ? (int)$d['f_unit'] : 1,
        $name,
        $salePrice,
        $d['f_enabled'] !== null ? (int)$d['f_enabled'] : 1,
        $scan,
        trim((string)($d['f_text_am'] ?? '')) ?: null,
        $d['f_queue'] !== null ? (int)$d['f_queue'] : null,
        trim((string)($d['f_adgt'] ?? '')) ?: null,
        (int)($d['f_needemarks'] ?? 0),
        $marker,
    ]);
    $newGoodsId = (int)$dst->lastInsertId();
    $updStoreId->execute([$newGoodsId]);
    $dishMap[$oldDishId] = $newGoodsId;

    $ru = trim((string)($d['f_ru'] ?? ''));
    $en = trim((string)($d['f_en'] ?? ''));
    $ruDesc = trim((string)($d['f_text_ru'] ?? ''));
    $enDesc = trim((string)($d['f_text_en'] ?? ''));
    if ($ru !== '' || $ruDesc !== '') {
        $insGoodsTr->execute([$newGoodsId, 'ru', $ru !== '' ? $ru : $name, $ruDesc !== '' ? $ruDesc : null]);
    }
    if ($en !== '' || $enDesc !== '') {
        $insGoodsTr->execute([$newGoodsId, 'en', $en !== '' ? $en : $name, $enDesc !== '' ? $enDesc : null]);
    }
}
echo "Goods imported: " . count($dishMap) . "\n";

$insMenu = $dst->prepare(
    "INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state)
     VALUES (?, ?, ?, 1, ?, ?, 1)"
);
$menuCount = 0;
foreach ($menuRows as $row) {
    $old = (int)$row['f_dish'];
    if (!isset($dishMap[$old])) {
        continue;
    }
    $insMenu->execute([
        $menuId,
        $dishMap[$old],
        (float)$row['f_price'],
        $row['f_print1'] !== null && $row['f_print1'] !== '' ? (string)$row['f_print1'] : null,
        $row['f_print2'] !== null && $row['f_print2'] !== '' ? (string)$row['f_print2'] : null,
    ]);
    $menuCount++;
}
echo "c_menu rows: {$menuCount}\n";

$dst->commit();
echo "Done. Target={$target} menu_id={$menuId} ({$menuRow['f_name']})\n";
