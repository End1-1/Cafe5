<?php
/**
 * Import wash.r_menu (f_menu=4, f_state=1) into picassodev as menu "Elite".
 * Always assigns NEW ids (remap). Marker f_data={"elite_import":1}.
 *
 * Usage:
 *   php import_elite_from_wash.php
 *   php import_elite_from_wash.php --force
 */

declare(strict_types=1);

$force = in_array('--force', $argv ?? [], true);
$cnf = require dirname(__DIR__) . '/site/engine/cnf.php';

// cnf.php only sets variables; include it properly
require dirname(__DIR__) . '/site/engine/cnf.php';

$washName = 'wash';
$host = $dbhost;
$user = $dbuser;
$pass = $dbpass;
$target = $dbname;

function pdo_connect(string $host, string $user, string $pass, string $db): PDO
{
    $pdo = new PDO(
        "mysql:host={$host};port=3306;dbname={$db};charset=utf8mb4",
        $user,
        $pass,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
    return $pdo;
}

$wash = pdo_connect($host, $user, $pass, $washName);
$dst = pdo_connect($host, $user, $pass, $target);

$existing = $dst->query("SELECT f_id FROM c_menu_names WHERE f_name = 'Elite' LIMIT 1")->fetch();
if ($existing) {
    if (!$force) {
        fwrite(STDERR, "Elite already exists as f_id={$existing['f_id']}. Use --force to recreate.\n");
        exit(1);
    }
    $menuId = (int)$existing['f_id'];
    echo "Force: removing previous Elite import (menu_id={$menuId})...\n";
    $dst->beginTransaction();
    $dst->exec("DELETE FROM c_menu WHERE f_menu = {$menuId}");
    $dst->exec("DELETE FROM c_qrmenu WHERE f_menu = {$menuId}");
    // Remove goods/groups marked elite_import
    $goodsIds = $dst->query(
        "SELECT f_id FROM c_goods WHERE f_data LIKE '%\"elite_import\":1%' OR f_data LIKE '%\"elite_import\": 1%'"
    )->fetchAll(PDO::FETCH_COLUMN);
    if ($goodsIds) {
        $in = implode(',', array_map('intval', $goodsIds));
        $dst->exec("DELETE FROM c_goods_images WHERE f_id IN ($in)");
        $dst->exec("DELETE FROM c_goods_tr WHERE f_goods_id IN ($in)");
        $dst->exec("DELETE FROM c_goods WHERE f_id IN ($in)");
    }
    $groupIds = $dst->query(
        "SELECT f_id FROM c_groups WHERE f_data LIKE '%\"elite_import\":1%' OR f_data LIKE '%\"elite_import\": 1%'"
    )->fetchAll(PDO::FETCH_COLUMN);
    if ($groupIds) {
        $in = implode(',', array_map('intval', $groupIds));
        $dst->exec("DELETE FROM c_groups_tr WHERE f_group_id IN ($in)");
        $dst->exec("DELETE FROM c_groups WHERE f_id IN ($in)");
    }
    $dst->exec("DELETE FROM c_menu_names_tr WHERE f_menu_id = {$menuId}");
    $dst->exec("DELETE FROM c_menu_names WHERE f_id = {$menuId}");
    $dst->commit();
}

$dst->beginTransaction();

$dst->exec(
    "INSERT INTO c_menu_names (f_name, f_enabled, f_comment) VALUES ('Elite', 1, 'Imported from wash f_menu=4')"
);
$menuId = (int)$dst->lastInsertId();
echo "Created c_menu_names Elite f_id={$menuId}\n";

// Active menu rows, one per dish (latest r_menu.f_id wins)
$menuRows = $wash->query(
    "SELECT m.f_dish, m.f_price, m.f_store, m.f_print1, m.f_print2, m.f_state
     FROM r_menu m
     INNER JOIN (
       SELECT f_dish, MAX(f_id) AS max_id
       FROM r_menu
       WHERE f_menu = 4 AND f_state = 1
       GROUP BY f_dish
     ) x ON x.max_id = m.f_id"
)->fetchAll();

$dishIds = array_values(array_unique(array_map(static fn($r) => (int)$r['f_dish'], $menuRows)));
if (!$dishIds) {
    $dst->rollBack();
    fwrite(STDERR, "No active dishes in wash.r_menu f_menu=4\n");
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

$marker = '{"elite_import":1}';
$typeMap = []; // old -> new group id

$insGroup = $dst->prepare(
    "INSERT INTO c_groups (f_parent, f_name, f_order, f_class, f_color, f_data)
     VALUES (NULL, ?, ?, '1', ?, ?)"
);
$insGroupTr = $dst->prepare(
    "INSERT INTO c_groups_tr (f_group_id, f_lang, f_name) VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE f_name = VALUES(f_name)"
);

foreach ($types as $t) {
    $name = trim((string)($t['f_am'] ?: $t['f_ru'] ?: $t['f_en'] ?: ('Type ' . $t['f_id'])));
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

// Existing scancodes to avoid UNIQUE collisions
$usedScans = [];
foreach ($dst->query("SELECT f_scancode FROM c_goods WHERE f_scancode IS NOT NULL AND f_scancode <> ''")->fetchAll(PDO::FETCH_COLUMN) as $sc) {
    $usedScans[(string)$sc] = true;
}

$insGoods = $dst->prepare(
    "INSERT INTO c_goods (
        f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_scancode,
        f_description, f_storeid, f_queue, f_adg, f_emark_required, f_data
     ) VALUES (1, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
);
$insGoodsTr = $dst->prepare(
    "INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name, f_description) VALUES (?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE f_name = VALUES(f_name), f_description = VALUES(f_description)"
);
$insImg = $dst->prepare(
    "INSERT INTO c_goods_images (f_id, f_image, f_size) VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE f_image = VALUES(f_image), f_size = VALUES(f_size)"
);

$dishMap = [];
$imgCount = 0;
foreach ($dishIds as $oldDishId) {
    if (!isset($dishById[$oldDishId])) {
        continue;
    }
    $d = $dishById[$oldDishId];
    $oldType = (int)($d['f_type'] ?? 0);
    if (!isset($typeMap[$oldType])) {
        // create stub group if type missing/inactive
        $insGroup->execute(['Imported ' . $oldType, null, null, $marker]);
        $typeMap[$oldType] = (int)$dst->lastInsertId();
    }
    $name = trim((string)($d['f_am'] ?: $d['f_ru'] ?: $d['f_en'] ?: ('Dish ' . $oldDishId)));
    $scan = trim((string)($d['f_scancode'] ?: $d['f_barcode'] ?: ''));
    if ($scan !== '' && isset($usedScans[$scan])) {
        $scan = null;
    } elseif ($scan !== '') {
        $usedScans[$scan] = true;
    } else {
        $scan = null;
    }

    $insGoods->execute([
        $typeMap[$oldType],
        $d['f_unit'] !== null ? (int)$d['f_unit'] : 1,
        $name,
        $d['f_lastPrice'] !== null ? (float)$d['f_lastPrice'] : 0,
        $d['f_enabled'] !== null ? (int)$d['f_enabled'] : 1,
        $scan,
        trim((string)($d['f_text_am'] ?? '')) ?: null,
        $d['f_defstore'] !== null ? (int)$d['f_defstore'] : null,
        $d['f_queue'] !== null ? (int)$d['f_queue'] : null,
        trim((string)($d['f_adgt'] ?? '')) ?: null,
        (int)($d['f_needemarks'] ?? 0),
        $marker,
    ]);
    $newGoodsId = (int)$dst->lastInsertId();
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

    $blob = $d['f_image'] ?? null;
    if (is_string($blob) && strlen($blob) > 100) {
        $b64 = base64_encode($blob);
        $insImg->execute([$newGoodsId, $b64, strlen($blob)]);
        $imgCount++;
    }
}
echo "Goods imported: " . count($dishMap) . " (images: {$imgCount})\n";

$validStores = [];
foreach ($dst->query("SELECT f_id FROM c_storages")->fetchAll(PDO::FETCH_COLUMN) as $sid) {
    $validStores[(int)$sid] = true;
}

$insMenu = $dst->prepare(
    "INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state)
     VALUES (?, ?, ?, ?, ?, ?, 1)"
);
$menuCount = 0;
foreach ($menuRows as $row) {
    $old = (int)$row['f_dish'];
    if (!isset($dishMap[$old])) {
        continue;
    }
    $store = $row['f_store'] !== null ? (int)$row['f_store'] : null;
    if ($store !== null && !isset($validStores[$store])) {
        $store = null;
    }
    $insMenu->execute([
        $menuId,
        $dishMap[$old],
        (float)$row['f_price'],
        $store,
        $row['f_print1'] !== null ? (string)$row['f_print1'] : null,
        $row['f_print2'] !== null ? (string)$row['f_print2'] : null,
    ]);
    $menuCount++;
}
echo "c_menu rows: {$menuCount}\n";

$dst->commit();
echo "Done. Elite menu_id={$menuId}\n";
