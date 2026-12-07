<?php
$_SERVER['REQUEST_URI'] = '/engine/v2/qrmenu/menu/catalog';
$_SERVER['REQUEST_METHOD'] = 'POST';
$_SERVER['HTTP_AUTHORIZATION'] = 'Bearer qrmenu-dev-token-elite-2026';
$_SERVER['HTTP_ORIGIN'] = 'http://localhost:5173';

$bearerToken = 'qrmenu-dev-token-elite-2026';
$jsonParams = (object)['locale' => 'hy'];

require __DIR__ . '/../site/engine/cnf.php';
require __DIR__ . '/../site/engine/v2/worker/die-with-code.php';
require __DIR__ . '/../site/engine/v2/worker/validate.php';
require __DIR__ . '/../site/engine/v2/worker/translator.php';
Translator::$locale = 'hy';

require __DIR__ . '/../site/engine/v2/apps/qrmenu/menu.php';
$controller = new Menu();
ob_start();
$controller->Catalog($jsonParams);
$out = ob_get_clean();
$data = json_decode($out, true);
echo "status=" . ($data['status'] ?? '?') . " groups=" . count($data['groups'] ?? []) . " dishes=" . count($data['dishes'] ?? []) . "\n";
if (!empty($data['groups'][0])) {
    echo "first group: " . $data['groups'][0]['f_name'] . " layout=" . $data['groups'][0]['f_layout'] . "\n";
}
if (!empty($data['dishes'][0])) {
    echo "first dish: " . $data['dishes'][0]['f_name'] . " price=" . $data['dishes'][0]['f_price'] . "\n";
}
